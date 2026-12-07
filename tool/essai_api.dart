// Essai de l'API dans le terminal, sans Flutter ni écran :
//
//   dart run tool/essai_api.dart            (produits + panier)
//   dart run tool/essai_api.dart commande   (va jusqu'à la commande)
//
// C'est la même suite de requêtes que dans Postman, écrite en Dart.

// ignore_for_file: avoid_print

import 'package:demo_iris/models/panier.dart';
import 'package:demo_iris/models/produit.dart';
import 'package:demo_iris/services/boutique_api.dart';

Future<void> main(List<String> arguments) async {
  final api = BoutiqueApi();

  // 1. Les produits
  final produits = await api.chargerProduits();
  print('${produits.length} produits :');
  for (final produit in produits) {
    print('  ${produit.id}  ${produit.nom}  ${produit.prix}');
  }

  // 2. Ajout au panier du premier produit simple et disponible
  final choix = produits.firstWhere((p) => p.enStock && !p.aDesOptions);
  final panier = await api.ajouterAuPanier(choix.id, quantite: 2);
  print('\nPanier : ${panier.nombreArticles} articles');
  for (final ligne in panier.lignes) {
    print('  ${ligne.quantite} x ${ligne.nom} = ${formaterPrix(ligne.totalCentimes)}');
  }
  print('  Livraison : ${formaterPrix(panier.livraisonCentimes)}');
  print('  Total TTC : ${formaterPrix(panier.totalCentimes)}');
  print('  Paiement possible : ${panier.moyensDePaiement}');

  // 3. Une erreur attendue : un produit en rupture
  final rupture = produits.where((p) => !p.enStock);
  if (rupture.isNotEmpty) {
    try {
      await api.ajouterAuPanier(rupture.first.id);
    } on ErreurBoutique catch (erreur) {
      print('\nErreur attendue : $erreur');
    }
  }

  // 4. La commande, seulement si on la demande
  if (!arguments.contains('commande')) return;

  const client = Client(
    prenom: 'Camille',
    nom: 'Martin',
    email: 'test@kalisso.com',
    telephone: '0100000000',
    adresse: '8 rue Réaumur',
    codePostal: '75002',
    ville: 'Paris',
  );
  final commande =
      await api.passerCommande(client, panier.moyensDePaiement.first);
  print('\nCommande n° ${commande.numero} (${commande.statut})');
}
