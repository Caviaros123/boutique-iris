// Tests sans réseau : on vérifie la transformation du JSON en objets Dart.
// Lancer avec : flutter test

import 'package:demo_iris/models/panier.dart';
import 'package:demo_iris/models/produit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formaterPrix affiche des euros', () {
    expect(formaterPrix(1690), '16,90 €');
    expect(formaterPrix(3400), '34,00 €');
    expect(formaterPrix(5), '0,05 €');
  });

  test('Produit.fromJson lit la réponse de la Store API', () {
    final produit = Produit.fromJson({
      'id': 51,
      'name': 'Mug en grès',
      'short_description': '<p>Un mug fait main.</p>',
      'prices': {'price': '1690'},
      'images': [],
      'is_in_stock': true,
      'has_options': false,
    });

    expect(produit.nom, 'Mug en grès');
    expect(produit.description, 'Un mug fait main.');
    expect(produit.prix, '16,90 €');
    expect(produit.image, isNull);
  });

  test('Panier.fromJson accepte un panier vide', () {
    final panier = Panier.fromJson({
      'items': [],
      'items_count': 0,
      'totals': {'total_price': '0'},
      'payment_methods': ['bacs'],
    });

    expect(panier.estVide, isTrue);
    expect(panier.livraisonCentimes, 0);
  });
}
