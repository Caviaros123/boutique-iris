# De WooCommerce à Flutter : afficher des produits et passer une commande

Cours B3.2 CMS, e-commerce et mobile. Boutique locale : `http://boutique-iris.local` (Maison Brume, 12 produits, prix en euros TTC, livraison Colissimo ou point relais, paiement par virement).

Objectif de la séance : une app Flutter écrite de zéro qui lit le catalogue WooCommerce, remplit un panier et enregistre une vraie commande dans la boutique.

## L'idée en une image

```
App Flutter                         WooCommerce (WordPress)
-----------                         -----------------------
écran  ->  BoutiqueApi  -- HTTP -->  Store API  /wp-json/wc/store/v1
écran  <-  objets Dart  <-- JSON --  produits, panier, commande
```

L'app ne touche jamais la base de données. Elle pose des questions en HTTP, la boutique répond en JSON. C'est exactement ce que fait Postman : on commence donc par Postman.

## Ce qu'il faut retenir (à écrire au tableau)

1. **Une requête** = une méthode (GET lit, POST envoie), une adresse, des en-têtes, parfois un corps JSON.
2. **Une réponse** = un statut (2xx réussi, 4xx requête refusée, 5xx panne du serveur), des en-têtes, un corps JSON.
3. **Le panier vit sur le serveur.** On le retrouve grâce au jeton `Cart-Token`, reçu dans un en-tête puis renvoyé à chaque requête.
4. **Les prix sont en centimes**, sous forme de texte : `"1690"` = 16,90 €. Le serveur calcule la TVA, la livraison et le total. L'app affiche, elle ne calcule pas.
5. **Aucune clé secrète dans une app mobile.** La Store API est publique ; l'API `wc/v3` à clés reste côté serveur.

## Partie 1 : comprendre l'API dans Postman (45 min)

Importer `postman/boutique-store-api.postman_collection.json` et lancer les requêtes dans l'ordre. Chaque requête a sa description (onglet de droite) et ses vérifications (onglet Scripts).

| Dossier | Requêtes | Ce qu'on apprend |
|---|---|---|
| 1. Découvrir l'API | 0 | où est l'API, les deux familles `wc/store/v1` et `wc/v3` |
| 2. Catalogue | 1 à 6 | GET, tableau ou objet JSON, paramètres, pagination par en-têtes |
| 3. Panier | 7 à 15 | le `Cart-Token`, POST avec corps JSON, erreurs 401 et 400 |
| 4. Commande | 16 et 17, puis 18 | le serveur revalide tout, la commande apparaît dans WooCommerce |
| 5. Sécurité | 19 | pourquoi `wc/v3` refuse sans clé |

Trois erreurs sont provoquées exprès (requêtes 8, 14 et 16) : lire `code` et `message` dans la réponse, c'est ce que l'app affichera.

Par rapport à la première version de la collection : le paiement `cod` n'est pas activé dans cette boutique (seul `bacs`, le virement, l'est). La requête de commande lit maintenant le moyen de paiement dans la réponse du panier.

## Partie 2 : Dart sans Flutter (30 min)

Avant tout écran, on refait les mêmes requêtes en Dart, dans le terminal :

```bash
dart run tool/essai_api.dart
```

```bash
dart run tool/essai_api.dart commande
```

Fichiers à lire dans cet ordre, les commentaires `ÉTAPE n` guident la lecture :

| Étape | Fichier | Notions de Dart |
|---|---|---|
| 1 | `lib/config.dart` | `const`, chaînes avec `$variable` |
| 2 | `lib/models/produit.dart` | classe, `final`, constructeur nommé, `factory fromJson`, `?` (valeur absente), getter |
| 3 | `lib/services/boutique_api.dart` | `Future`, `async` / `await`, `jsonDecode`, `try` / `catch`, champ privé `_jeton` |
| 4 | `lib/models/panier.dart` | listes et `.map()`, `??` (valeur par défaut), `toJson` |

Correspondance directe avec Postman :

| Postman | Dart |
|---|---|
| 1. Liste des produits | `chargerProduits()` |
| 7 et 10. Panier | `chargerPanier()` |
| 9. Ajouter au panier | `ajouterAuPanier(id)` |
| 11. Changer la quantité | `changerQuantite(cle, quantite)` |
| 13. Retirer une ligne | `retirerDuPanier(cle)` |
| 17. Commande | `passerCommande(client, paiement)` |
| script qui mémorise `cartToken` | `_lirePanier()` range l'en-tête dans `_jeton` |

## Partie 3 : les écrans Flutter (1 h 30)

```bash
flutter run -d macos
```

| Étape | Fichier | Notions de Flutter |
|---|---|---|
| 5 | `lib/main.dart` | `runApp`, `MaterialApp`, thème, `StatelessWidget` |
| 6 | `lib/screens/produits_screen.dart` | `StatefulWidget`, `setState`, `FutureBuilder` (attente, erreur, données), `ListView`, `Row` / `Column` / `Expanded`, `Navigator.push` |
| 7 | `lib/screens/panier_screen.dart` | état géré à la main, fonction passée en paramètre, `for` dans une liste de widgets |
| 8 | `lib/screens/commande_screen.dart` | `Form`, `TextFormField`, contrôleurs, validateurs, `dispose` |

Démonstration à faire devant la classe :

1. Lancer l'app, montrer la liste. Changer `seedColor` dans `main.dart`, enregistrer : rechargement à chaud, l'état est conservé.
2. Ajouter « Mug en grès » : le chiffre du panier passe à 1. Toucher « Boule à thé » : bouton « Épuisé » désactivé (`is_in_stock` à faux).
3. Ouvrir le panier, passer à 2 exemplaires : le total change, calculé par WooCommerce.
4. Commander avec Camille Martin, 8 rue Réaumur, 75002 Paris. Essayer d'abord sans e-mail : le validateur bloque.
5. Ouvrir WooCommerce > Commandes dans le navigateur : la commande est là, en attente du virement.
6. Couper l'adresse dans `config.dart` (une faute de frappe) puis redémarrer : l'écran « Impossible de joindre la boutique » et son bouton Réessayer.

## Réglages par plateforme (déjà faits dans le projet)

La boutique locale est en `http`, pas en `https`. Par défaut les systèmes le refusent :

- macOS : `com.apple.security.network.client` dans `macos/Runner/*.entitlements` ;
- iOS et macOS : `NSAllowsLocalNetworking` dans `Info.plist` (autorise les adresses `.local`) ;
- iPhone : `NSLocalNetworkUsageDescription` dans `ios/Runner/Info.plist` (au premier lancement, accepter « Réseau local ») ;
- Android : permission `INTERNET` et `usesCleartextTraffic` dans `AndroidManifest.xml`.

## Lancer l'app sur un téléphone ou un émulateur

Local n'ouvre le port du site (10013) qu'à l'ordinateur lui-même : `http://<IP>:10013` ne répond jamais depuis un autre appareil. Il faut passer par le port 80, où Local choisit le site d'après l'en-tête `Host`. L'app s'en occupe : il suffit de régler `adresseBoutique` dans `config.dart`.

| Où tourne l'app | `adresseBoutique` |
|---|---|
| macOS, Windows, simulateur iOS | `http://boutique-iris.local` |
| Émulateur Android | `http://10.0.2.2` |
| Vrai téléphone (même Wi-Fi que l'ordinateur) | `http://<IP de l'ordinateur>`, sans port |

L'IP de l'ordinateur : `ipconfig getifaddr en0` sur Mac (Wi-Fi), `ipconfig` sur Windows. Elle change d'un réseau à l'autre : à vérifier à chaque séance.

Ce que fait l'app quand l'adresse n'est pas le nom de la boutique (`config.dart`) :

- `enTetesBoutique` ajoute `Host: boutique-iris.local` à chaque requête de l'API et à chaque image ;
- `adresseJoignable()` réécrit les adresses d'images renvoyées par WooCommerce (`http://boutique-iris.local/wp-content/...`) avec l'adresse de `config.dart`.

Pour vérifier depuis le terminal, avant de lancer l'app :

```bash
curl -H "Host: boutique-iris.local" http://<IP de l'ordinateur>/wp-json/wc/store/v1/products
```

Ne jamais changer l'« Adresse web de WordPress » (Réglages > Général) pour y mettre une IP : l'administration redirige alors vers cette adresse, devient inaccessible dès que l'IP change, et l'adresse s'inscrit dans les contenus. Si c'est déjà fait, la remettre depuis le « Site shell » de Local :

```bash
wp search-replace 'http://<ancienne IP>:10013' 'http://boutique-iris.local' --all-tables-with-prefix
```

Limites à connaître :

- la cible web (Chrome) est bloquée par le navigateur : la boutique n'envoie pas l'en-tête CORS `Access-Control-Allow-Origin`. Bon sujet de discussion, pas un bug de l'app ;
- en production, la boutique est en `https` et ces exceptions disparaissent.

## Exercices

Du plus simple au plus complet. Chacun commence par la requête Postman, puis le service, puis l'écran.

1. **Titre et couleur.** Remplacer « Maison Brume » par le nom de sa boutique et changer la couleur du thème.
   Corrigé : `title` et `seedColor` dans `main.dart`, texte de l'`AppBar` dans `produits_screen.dart`.

2. **Produits triés par prix.** Afficher les produits du moins cher au plus cher.
   Corrigé : dans `chargerProduits()`, adresse `'$adresseApi/products?per_page=50&orderby=price&order=asc'`.

3. **Recherche.** Ajouter un champ de recherche au-dessus de la liste (requête 3).
   Corrigé : paramètre `{String recherche = ''}` dans `chargerProduits`, ajouté à l'adresse avec `&search=${Uri.encodeQueryComponent(recherche)}` ; un `TextField` dont `onSubmitted` fait `setState(() => _produits = boutique.chargerProduits(recherche: texte))`.

4. **Livraison en point relais.** Laisser choisir entre Colissimo à domicile et point relais (requête 15).
   Corrigé : lire `shipping_rates[0]['shipping_rates']` dans `Panier.fromJson` (classe `ModeLivraison` avec `id`, `nom`, `prixCentimes`, `choisi`) ; méthode `choisirLivraison(String id)` qui appelle `_envoyer('cart/select-shipping-rate', {'package_id': 0, 'rate_id': id})` ; deux lignes à toucher dans l'écran panier, passées à `_executer`.

5. **Écran de détail.** Toucher une carte ouvre la fiche du produit avec la description complète (requête 6).
   Corrigé : champ `descriptionLongue` lu dans `json['description']`, nouvel écran `ProduitScreen(produit: produit)` ouvert par `Navigator.push` depuis un `InkWell` autour de la carte.

## Critères d'évaluation du rendu

| Critère | Points |
|---|---|
| La collection Postman passe en entier sur la boutique de l'étudiant | 4 |
| L'app affiche les produits de sa propre boutique (nom, prix, image) | 4 |
| Ajout au panier et total affiché depuis la réponse du serveur | 4 |
| Commande visible dans WooCommerce > Commandes | 4 |
| Erreurs gérées (rupture de stock, boutique injoignable) | 2 |
| Au moins un exercice réalisé et expliqué à l'oral | 2 |

## Points de vigilance

- Barre oblique en trop à la fin de `adresseBoutique` : toutes les requêtes répondent 404.
- Oublier `Content-Type: application/json` sur un POST : la boutique ne lit pas le corps.
- `int.parse` sur un prix absent : toujours prévoir `?? '0'`.
- Appeler `setState` après avoir quitté l'écran : vérifier `mounted` après chaque `await`.
- Chaque essai de commande crée une vraie commande et décompte le stock : nettoyer dans WooCommerce > Commandes en fin de séance.

## Vérifier que tout marche

```bash
flutter analyze
```

```bash
flutter test
```

Parcours complet dans les vrais écrans, contre la boutique (crée une commande de test) :

```bash
flutter test test/parcours_reel_test.dart --dart-define=RESEAU=oui
```
