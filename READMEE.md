# Boutique IRIS — Application Mobile Flutter (WooCommerce)

Application mobile e-commerce faite avec **Flutter** pour le cours **B3.2 CMS / E-Commerce** (rendu : lundi 4 janvier 2027 à 14h).  
L'appli se branche sur une boutique **WooCommerce** qui tourne en local avec Docker grâce à la **Store API v1**.

---

## Aperçu & Fonctionnalités

### Partie A — Fiche produit (fini ✅)
- Modèle `Produit` avec `descriptionLongue` et `grandeImage` (clé JSON `src` avec une sécurité si `images` est vide).
- Fonction `texteSansHtml` pour enlever les balises HTML et caractères bizarres envoyés par WooCommerce.
- Nouvel écran `ProduitScreen` (`ListView`) qui montre : grande image (`ImageProduit`), nom, prix (avec « À partir de » s'il y a des options), stock (« En stock » / « Épuisé ») et description longue.
- On peut cliquer sur l'image ou le texte dans `ProduitsScreen` pour ouvrir la fiche, et le bouton **Ajouter** reste à part.

### Partie B — Évolutions choisies (objectif : 9 ★)
> *(À cocher au fur et à mesure des commits — 1 fonctionnalité = 1 commit)*

- [x] **Tirer la liste vers le bas pour la recharger (★)**  
  Un `RefreshIndicator` autour de la liste dans `ProduitsScreen` pour recharger les produits de WooCommerce en tirant vers le bas.

- [x] **Rechercher un produit par son nom (★★)**  
  Une barre de recherche pour filtrer les produits par mot-clé, avec un bouton pour tout effacer vite fait.

- [x] **Charger les produits page par page pendant le défilement (★★★)**  
  Pagination avec `page` et `per_page` + `ScrollController` pour charger la suite quand on arrive en bas, avec un rond de chargement et la fin de liste.

- [x] **Mettre des produits en favoris avec écran « Mes favoris » (★★★)**  
  Un bouton cœur pour garder ses produits préférés en local, plus un écran **Mes favoris** pour les revoir, ouvrir leur fiche ou les enlever.

---

## Comparatif avec un site e-commerce français : Kusmi Tea (B1)

En regardant **Kusmi Tea**, on voit deux types de différences : des trucs pour parcourir la boutique (Partie B) et des trucs pour payer.

| Ce qu'on voit sur Kusmi Tea | Dans l'appli du début | Ce qu'on fait / Remarque |
| :--- | :--- | :--- |
| **Fiche produit détaillée** | Pas là | **Fait (Partie A)** — écran `ProduitScreen` avec grande image, stock et description longue. |
| **Actualisation du catalogue** | Pas là | **Fait (Partie B - ★)** — tirer vers le bas (`RefreshIndicator`). |
| **Barre de recherche** | Pas là | **Fait (Partie B - ★★)** — chercher un produit par son nom. |
| **Chargement progressif (pagination)** | Pas là | **Fait (Partie B - ★★★)** — charger page par page en descendant. |
| **Liste de favoris (wishlist)** | Pas là | **Fait (Partie B - ★★★)** — favoris et écran « Mes favoris ». |
| **Zone de saisie de carte bancaire** | Pas là | **Fausse (démo)** — vérifie juste la forme du numéro côté client (rien n'est envoyé ni gardé ; en vrai il faut un service comme Stripe). |
| **Paiement express** (Apple Pay, Google Pay, PayPal Express) | Pas là | Pas fait dans la démo Docker locale (il faut un vrai paiement et des certificats). |
| **Choix du moyen de paiement** | Pas là | Pas branché sur la boutique de test WooCommerce. |
| **Code de réduction / carte cadeau** | Pas là | Peut-être plus tard avec les coupons de la Store API. |

### B4 — Fiches de conception

#### Fonctionnalité 1 — Recherche de produits
- **Le besoin :** Le client peut taper un nom pour retrouver un produit tout de suite sans tout faire défiler.
- **L'API :** `GET /wp-json/wc/store/v1/products` (rien dans le corps) ; dans le JSON on garde `id`, `name`, `prices`, `images` et `stock_status` pour trier la liste.
- **Le code :** `lib/screens/produits_screen.dart` (champ de recherche et filtre sur les produits déjà chargés).
- **Une difficulté :** La recherche effaçait mal ou gênait la liste, on a réglé ça avec un `TextEditingController` relié à `_recherche`.

#### Fonctionnalité 2 — Pagination au défilement
- **Le besoin :** Le client n'attend pas que tous les produits chargent d'un coup, la suite arrive quand il descend.
- **L'API :** `GET /wp-json/wc/store/v1/products?page=<n>&per_page=<taille>` (rien dans le corps) ; la réponse donne la page demandée pour savoir s'il reste des articles.
- **Le code :** `lib/services/boutique_api.dart`, `lib/screens/produits_screen.dart`.
- **Une difficulté :** Ça appelait la page en boucle ou mettait des doublons, on a mis `_chargementPageEnCours`, un seuil sur le `ScrollController` et un tri par `id`.

#### Fonctionnalité 3 — Favoris locaux et écran « Mes favoris »
- **Le besoin :** Le client peut mettre un produit en favori sur sa fiche et le retrouver dans « Mes favoris ».
- **L'API :** `GET /wp-json/wc/store/v1/products?page=1&per_page=100` pour retrouver les produits des IDs gardés ; les IDs sont enregistrés en local dans un JSON (`Directory.systemTemp`).
- **Le code :** `lib/services/favoris_service.dart`, `lib/screens/favoris_screen.dart`, `lib/screens/produit_screen.dart`, `lib/screens/produits_screen.dart`, `lib/main.dart`.
- **Une difficulté :** Les cœurs et le badge ne se mettaient pas bien à jour et il y avait des imports en double, on a utilisé `ValueNotifier<Set<int>>` et nettoyé les imports et boutons de l'`AppBar`.
