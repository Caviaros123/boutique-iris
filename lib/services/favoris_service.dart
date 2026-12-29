import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class FavorisService {
  FavorisService._();

  static final FavorisService instance = FavorisService._();

  final ValueNotifier<Set<int>> ids = ValueNotifier<Set<int>>(<int>{});
  bool _charge = false;

  File _fichier() {
    // Sur Android/iOS, Directory.systemTemp est toujours accessible sans plugin.
    return File('${Directory.systemTemp.path}/boutique_iris_favoris.json');
  }

  Future<void> charger() async {
    if (_charge) return;
    _charge = true;
    try {
      final fichier = _fichier();
      if (!await fichier.exists()) return;
      final contenu = await fichier.readAsString();
      final List<dynamic> decoded = jsonDecode(contenu) as List<dynamic>;
      ids.value = decoded.whereType<int>().toSet();
    } catch (_) {
      ids.value = <int>{};
    }
  }

  bool estFavori(int idProduit) => ids.value.contains(idProduit);

  Future<void> basculer(int idProduit) async {
    await charger();
    final next = Set<int>.from(ids.value);
    if (!next.add(idProduit)) {
      next.remove(idProduit);
    }
    ids.value = next;
    await _sauvegarder(next);
  }

  Future<void> _sauvegarder(Set<int> valeurs) async {
    try {
      final fichier = _fichier();
      await fichier.writeAsString(jsonEncode(valeurs.toList()));
    } catch (_) {
      // Ignore les erreurs d'écriture en mode démo
    }
  }
}

final favoris = FavorisService.instance;