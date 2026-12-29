import 'package:flutter/material.dart';

import '../models/produit.dart';
import '../services/boutique_api.dart';
import '../services/favoris_service.dart';
import 'produit_screen.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  late Future<List<Produit>> _futurProduits;

  @override
  void initState() {
    super.initState();
    favoris.charger();
    _futurProduits = boutique.chargerProduits(page: 1, perPage: 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: favoris.ids,
        builder: (context, idsFavoris, _) {
          if (idsFavoris.isEmpty) {
            return const Center(
              child: Text('Aucun produit en favori pour le moment.'),
            );
          }

          return FutureBuilder<List<Produit>>(
            future: _futurProduits,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Impossible de charger les favoris.'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _futurProduits = boutique.chargerProduits(
                              page: 1,
                              perPage: 100,
                            );
                          });
                        },
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                );
              }

              final produits = (snapshot.data ?? [])
                  .where((p) => idsFavoris.contains(p.id))
                  .toList();

              if (produits.isEmpty) {
                return const Center(
                  child: Text('Aucun produit correspondant trouvé.'),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: produits.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final produit = produits[index];
                  return Card(
                    child: ListTile(
                      title: Text(produit.nom),
                      subtitle: Text(formaterPrix(produit.prixCentimes)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProduitScreen(produit: produit),
                          ),
                        );
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        tooltip: 'Retirer des favoris',
                        onPressed: () => favoris.basculer(produit.id),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}