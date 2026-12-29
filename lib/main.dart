// ÉTAPE 5 : le point de départ de l'app.
//
// En Flutter, tout est un widget : un texte, un bouton, un écran, l'app
// elle-même. On les emboîte les uns dans les autres, comme des balises HTML.

import 'package:flutter/material.dart';
import 'services/favoris_service.dart';
import 'screens/produits_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await favoris.charger();
  runApp(const BoutiqueApp());
}

// StatelessWidget : un widget sans mémoire. Il décrit seulement ce qu'il
// affiche, dans sa méthode `build`.
class BoutiqueApp extends StatelessWidget {
  const BoutiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KABAKOUROU',
      debugShowCheckedModeBanner: false,
      // Le thème : une couleur de départ, et Flutter en déduit toute la palette.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F5D50)),
      ),
      // Le premier écran affiché.
      home: const ProduitsScreen(),
    );
  }
}
