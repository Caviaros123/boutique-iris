import 'package:flutter/material.dart';

import '../models/produit.dart';
import '../services/favoris_service.dart';
import 'produits_screen.dart';

class ProduitScreen extends StatelessWidget {
  final Produit produit;

  const ProduitScreen({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    final texteTheme = Theme.of(context).textTheme;
    final imageAffichee = produit.grandeImage ?? produit.image;
    final prixAffiche =
        produit.aDesOptions ? 'À partir de ${produit.prix}' : produit.prix;
    final disponibilite = produit.enStock ? 'En stock' : 'Épuisé';
    final descriptionAffichee = produit.descriptionLongue.isNotEmpty
        ? produit.descriptionLongue
        : (produit.description.isNotEmpty
            ? produit.description
            : 'Aucune description disponible pour ce produit.');

    return Scaffold(
      appBar: AppBar(
        title: Text(produit.nom),
        actions: [
          ValueListenableBuilder<Set<int>>(
            valueListenable: favoris.ids,
            builder: (context, idsFavoris, _) {
              final estFav = idsFavoris.contains(produit.id);
              return IconButton(
                tooltip: estFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                onPressed: () => favoris.basculer(produit.id),
                icon: Icon(
                  estFav ? Icons.favorite : Icons.favorite_border,
                  color: estFav ? Colors.red : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ImageProduit(adresse: imageAffichee, taille: 300),
          ),
          const SizedBox(height: 20),
          Text(produit.nom, style: texteTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            prixAffiche,
            style: texteTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                produit.enStock
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                size: 18,
                color: produit.enStock ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 6),
              Text(
                disponibilite,
                style: texteTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            'Description',
            style: texteTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(descriptionAffichee, style: texteTheme.bodyMedium),
        ],
      ),
    );
  }
}