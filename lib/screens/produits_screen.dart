// ÉTAPE 6 : l'écran des produits.
//
// StatefulWidget : un widget AVEC mémoire. Ses variables vivent dans la
// classe « State ». Quand on les change dans `setState`, Flutter rappelle
// `build` et l'écran se redessine avec les nouvelles valeurs.

import 'package:flutter/material.dart';

import '../config.dart';
import '../models/produit.dart';
import '../services/boutique_api.dart';
import '../services/favoris_service.dart';
import 'favoris_screen.dart';
import 'panier_screen.dart';
import 'produit_screen.dart';

class ProduitsScreen extends StatefulWidget {
  const ProduitsScreen({super.key});

  @override
  State<ProduitsScreen> createState() => _ProduitsScreenState();
}

class _ProduitsScreenState extends State<ProduitsScreen> {
  static const int _taillePage = 5;

  // Mémoire de la liste paginée.
  final ScrollController _scrollController = ScrollController();
  final List<Produit> _produitsListe = [];
  bool _chargementInitial = true;
  String? _erreurInitiale;
  int _pageActuelle = 1;
  bool _chargementPageEnCours = false;
  bool _aPlusDeProduits = true;

  // Mémoire de l'écran.
  int _nombreArticles = 0; // le chiffre sur l'icône du panier
  int? _ajoutEnCours; // id du produit en cours d'ajout, ou null
  final TextEditingController _rechercheController = TextEditingController();
  String _recherche = '';

  // initState est appelé une seule fois, à l'arrivée sur l'écran.
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_surDefilement);
    _chargerPremierePage();
    _chargerCompteurPanier();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _rechercheController.dispose();
    super.dispose();
  }

  Future<void> _chargerCompteurPanier() async {
    try {
      final panier = await boutique.chargerPanier();
      if (!mounted) return;
      setState(() => _nombreArticles = panier.nombreArticles);
    } catch (_) {
      // On garde 0 si le panier n'est pas encore accessible.
    }
  }

  void _surDefilement() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _chargerPageSuivante();
    }
  }

  Future<void> _chargerPremierePage() async {
    setState(() {
      _chargementInitial = true;
      _erreurInitiale = null;
      _pageActuelle = 1;
      _aPlusDeProduits = true;
    });

    try {
      final page1 = await boutique.chargerProduits(
        page: 1,
        perPage: _taillePage,
      );
      if (!mounted) return;
      setState(() {
        _produitsListe
          ..clear()
          ..addAll(page1);
        _aPlusDeProduits = page1.length >= _taillePage;
        _chargementInitial = false;
      });
    } catch (erreur) {
      if (!mounted) return;
      setState(() {
        _erreurInitiale = '$erreur';
        _chargementInitial = false;
      });
    }
  }

  Future<void> _chargerPageSuivante() async {
    if (_chargementInitial || _chargementPageEnCours || !_aPlusDeProduits) {
      return;
    }
    if (_recherche.isNotEmpty) return;

    setState(() => _chargementPageEnCours = true);

    try {
      final pageSuivante = _pageActuelle + 1;
      final nouveaux = await boutique.chargerProduits(
        page: pageSuivante,
        perPage: _taillePage,
      );
      if (!mounted) return;

      final idsExistants = _produitsListe.map((p) => p.id).toSet();
      final ajoutsUniques = nouveaux.where((p) => !idsExistants.contains(p.id));

      setState(() {
        _pageActuelle = pageSuivante;
        _produitsListe.addAll(ajoutsUniques);
        _aPlusDeProduits = nouveaux.length >= _taillePage;
        _chargementPageEnCours = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _chargementPageEnCours = false);
    }
  }

  // Recharge la liste des produits et le compteur du panier.
  Future<void> _recharger() async {
    await Future.wait([
      _chargerPremierePage(),
      _chargerCompteurPanier(),
    ]);
  }

  // Le bouton « Ajouter » d'un produit.
  Future<void> _ajouter(Produit produit) async {
    setState(() => _ajoutEnCours = produit.id);

    try {
      final panier = await boutique.ajouterAuPanier(produit.id);
      if (!mounted) return;
      setState(() => _nombreArticles = panier.nombreArticles);
      _message('${produit.nom} ajouté au panier');
    } catch (erreur) {
      // La boutique a refusé (rupture de stock...) ou le réseau est coupé.
      _message('$erreur');
    }

    if (mounted) {
      setState(() => _ajoutEnCours = null);
    }
  }

  // Ouvre la fiche produit.
  Future<void> _ouvrirProduit(Produit produit) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProduitScreen(produit: produit),
      ),
    );
  }

  // Ouvre l'écran du panier, puis met le compteur à jour au retour.
  Future<void> _ouvrirPanier() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PanierScreen()),
    );
    await _chargerCompteurPanier();
  }

  // Un message qui passe en bas de l'écran.
  void _message(String texte) {
    // `mounted` : l'écran est-il toujours affiché ?
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold : le squelette d'un écran (barre du haut, contenu...).
    return Scaffold(
      appBar: AppBar(
        title: const Text('KABAKOUROU'),
        actions: [
          ValueListenableBuilder<Set<int>>(
            valueListenable: favoris.ids,
            builder: (context, idsFavoris, _) {
              return IconButton(
                tooltip: 'Voir les favoris',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavorisScreen()),
                  );
                },
                icon: Badge(
                  label: Text('${idsFavoris.length}'),
                  isLabelVisible: idsFavoris.isNotEmpty,
                  child: const Icon(Icons.favorite_border),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Voir le panier',
            onPressed: _ouvrirPanier,
            icon: Badge(
              label: Text('$_nombreArticles'),
              isLabelVisible: _nombreArticles > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _rechercheController,
              decoration: InputDecoration(
                hintText: 'Rechercher un produit...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _recherche.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _rechercheController.clear();
                          setState(() => _recherche = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (valeur) {
                setState(() => _recherche = valeur.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: _construireContenuListe(),
          ),
        ],
      ),
    );
  }

  Widget _construireContenuListe() {
    // 1. Chargement initial.
    if (_chargementInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Erreur réseau / API.
    if (_erreurInitiale != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Impossible de joindre la boutique.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _chargerPremierePage,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    // 3. Filtrage par recherche.
    final produits = _recherche.isEmpty
        ? _produitsListe
        : _produitsListe
            .where((p) => p.nom.toLowerCase().contains(_recherche))
            .toList();

    if (produits.isEmpty) {
      return const Center(
        child: Text('Aucun produit ne correspond à ta recherche.'),
      );
    }

    final afficherPied = _recherche.isEmpty &&
        (_chargementPageEnCours || _aPlusDeProduits);

    return RefreshIndicator(
      onRefresh: _recharger,
      child: ListView.separated(
        controller: _scrollController,
        // Permet de tirer même si la liste est trop courte pour scroller.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: produits.length + (afficherPied ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == produits.length) {
            if (_chargementPageEnCours) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: OutlinedButton(
                  onPressed: _chargerPageSuivante,
                  child: const Text('Charger plus'),
                ),
              ),
            );
          }
          return _carteProduit(produits[index]);
        },
      ),
    );
  }

  // La carte d'un produit : zone cliquable à gauche/centre, bouton à droite.
  Widget _carteProduit(Produit produit) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _ouvrirProduit(produit),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ImageProduit(adresse: produit.image, taille: 84),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produit.nom,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              produit.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              produit.aDesOptions
                                  ? 'À partir de ${produit.prix}'
                                  : produit.prix,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _boutonAjouter(produit),
          ],
        ),
      ),
    );
  }

  // Le bouton garde toujours la même taille, quel que soit son contenu :
  // rien ne bouge autour quand il passe en chargement.
  Widget _boutonAjouter(Produit produit) {
    String libelle = 'Ajouter';
    if (!produit.enStock) libelle = 'Épuisé';
    if (produit.aDesOptions) libelle = 'Options';

    final disponible = produit.enStock && !produit.aDesOptions;
    final enCours = _ajoutEnCours == produit.id;

    return SizedBox(
      width: 104,
      height: 40,
      child: FilledButton(
        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
        // `onPressed: null` désactive le bouton.
        onPressed: disponible && _ajoutEnCours == null
            ? () => _ajouter(produit)
            : null,
        child: enCours
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(libelle),
      ),
    );
  }
}

/// L'image d'un produit, chargée depuis la boutique.
/// Widget public : l'écran du panier le réutilise.
class ImageProduit extends StatelessWidget {
  final String? adresse;
  final double taille;

  const ImageProduit({super.key, required this.adresse, required this.taille});

  @override
  Widget build(BuildContext context) {
    final fond = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: taille,
        height: taille,
        color: fond,
        child: adresse == null
            ? const Icon(Icons.image_outlined)
            : Image.network(
                // Même chemin que l'API : bonne adresse et bon en-tête Host
                // (voir config.dart), sinon l'image ne charge pas sur téléphone.
                adresseJoignable(adresse!),
                headers: enTetesBoutique,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const Icon(Icons.image_not_supported_outlined),
              ),
      ),
    );
  }
}