// ÉTAPE 3 : le service qui parle à la boutique.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/panier.dart';
import '../models/produit.dart';
import 'journal.dart';

/// Une erreur expliquée par la boutique (« plus en stock », « e-mail invalide »...).
class ErreurBoutique implements Exception {
  final String message;
  ErreurBoutique(this.message);

  @override
  String toString() => message;
}

class BoutiqueApi {
  String? _jeton;

  // ---------------------------------------------------------------- Produits

  /// GET /products : la liste des produits de la boutique (paginée).
  Future<List<Produit>> chargerProduits({int page = 1, int perPage = 10}) async {
    final uri = Uri.parse(
      '$adresseApi/products?page=$page&per_page=$perPage',
    );
    final reponse = await http.get(uri, headers: enTetesBoutique);
    if (reponse.statusCode != 200) {
      throw Exception('Erreur chargement produits (${reponse.statusCode})');
    }
    final List data = jsonDecode(reponse.body);
    return data
        .where((e) => e is Map)
        .map((e) => Produit.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // ------------------------------------------------------------------ Panier

  Future<Panier> chargerPanier() async {
    return _lirePanier(await _appeler('GET', 'cart'));
  }

  Future<Panier> ajouterAuPanier(int idProduit, {int quantite = 1}) async {
    if (_jeton == null) await chargerPanier();
    return _envoyer('cart/add-item', {'id': idProduit, 'quantity': quantite});
  }

  Future<Panier> changerQuantite(String cleLigne, int quantite) {
    return _envoyer('cart/update-item', {'key': cleLigne, 'quantity': quantite});
  }

  Future<Panier> retirerDuPanier(String cleLigne) {
    return _envoyer('cart/remove-item', {'key': cleLigne});
  }

  // ---------------------------------------------------------------- Commande

  Future<Commande> passerCommande(Client client, String moyenDePaiement) async {
    final reponse = await _appeler(
      'POST',
      'checkout',
      corps: {
        'billing_address': client.toJson(),
        'shipping_address': client.toJson(),
        'payment_method': moyenDePaiement,
      },
      corpsDansLeJournal: false,
    );

    final commande = Commande.fromJson(jsonDecode(reponse.body));
    journal.i('Commande n° ${commande.numero} enregistrée (${commande.statut})');
    return commande;
  }

  // ------------------------------------------------------------ Outils privés

  Future<http.Response> _appeler(
    String methode,
    String chemin, {
    Map<String, dynamic>? corps,
    bool corpsDansLeJournal = true,
  }) async {
    final adresse = Uri.parse('$adresseApi/$chemin');

    journal.d('--> $methode /$chemin');
    if (corps != null) {
      journal.d(
        '    corps : ${corpsDansLeJournal ? jsonEncode(corps) : '(données du client, non affichées)'}',
      );
    }

    final chrono = Stopwatch()..start();
    final http.Response reponse;
    try {
      if (methode == 'GET') {
        reponse = await http.get(adresse, headers: _enTetes());
      } else {
        reponse = await http.post(
          adresse,
          headers: _enTetes(),
          body: jsonEncode(corps),
        );
      }
    } catch (erreur) {
      journal.e('<-- $methode /$chemin : boutique injoignable ($erreur)');
      journal.e('    vérifier `adresseBoutique` dans config.dart : $adresseBoutique');
      rethrow;
    }

    journal.i(
      '<-- ${reponse.statusCode} $methode /$chemin '
      '(${chrono.elapsedMilliseconds} ms, ${reponse.bodyBytes.length} octets)',
    );

    _verifier(reponse);
    return reponse;
  }

  Map<String, String> _enTetes() {
    return {
      'Content-Type': 'application/json',
      'Cart-Token': ?_jeton,
      ...enTetesBoutique,
    };
  }

  Future<Panier> _envoyer(String chemin, Map<String, dynamic> corps) async {
    return _lirePanier(await _appeler('POST', chemin, corps: corps));
  }

  Panier _lirePanier(http.Response reponse) {
    final jetonRecu = reponse.headers['cart-token'];
    if (jetonRecu != null && jetonRecu != _jeton) {
      _jeton = jetonRecu;
      journal.d('    Cart-Token reçu : ${jetonRecu.substring(0, 12)}...');
    }

    final panier = Panier.fromJson(jsonDecode(reponse.body));
    journal.i(
      '    panier : ${panier.nombreArticles} article(s), '
      'total ${formaterPrix(panier.totalCentimes)}',
    );
    return panier;
  }

  void _verifier(http.Response reponse) {
    if (reponse.statusCode >= 200 && reponse.statusCode < 300) return;

    String message = 'Erreur ${reponse.statusCode}';
    try {
      message = texteSansHtml(jsonDecode(reponse.body)['message']);
    } catch (_) {}
    journal.w('    refusé par la boutique : $message');
    throw ErreurBoutique(message);
  }
}

/// L'unique instance utilisée par toute l'app : un seul panier, un seul jeton.
final boutique = BoutiqueApi();