// Parcours complet dans les vrais écrans, contre la vraie boutique locale.
// Il crée une commande de test : à lancer volontairement, avec
//   flutter test test/parcours_reel_test.dart --dart-define=RESEAU=oui

import 'dart:io';

import 'package:demo_iris/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const reseau = String.fromEnvironment('RESEAU') == 'oui';

void main() {
  testWidgets('produits, panier, commande', skip: !reseau, (tester) async {
    HttpOverrides.global = null; // autorise les vraies requêtes dans le test
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 1600); // un écran de téléphone, en hauteur

    Future<void> attendre(Finder cible) async {
      for (var i = 0; i < 200 && cible.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      expect(cible, findsWidgets);
      // Laisse finir l'animation de changement d'écran.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tester.pumpWidget(const BoutiqueApp());
    await attendre(find.text('Coffret découverte'));
    expect(find.text('Épuisé'), findsOneWidget);
    expect(find.text('Options'), findsOneWidget);

    await tester.tap(find.text('Ajouter').first);
    await attendre(find.text('1'));

    await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
    await attendre(find.text('Total TTC'));
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await attendre(find.text('2'));

    await tester.tap(find.text('Commander'));
    await attendre(find.text('Vos coordonnées'));
    final saisies = [
      'Camille', 'Martin', 'test@kalisso.com', '0100000000',
      '8 rue Réaumur', '75002', 'Paris',
    ];
    for (var i = 0; i < saisies.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), saisies[i]);
    }
    await tester.tap(find.textContaining('Valider et payer'));
    await attendre(find.textContaining('Commande n°'));

    // Laisse expirer les connexions réseau gardées ouvertes (15 secondes).
    await tester.pump(const Duration(seconds: 16));
  });
}
