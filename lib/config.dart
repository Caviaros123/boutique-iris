// ÉTAPE 1 : la configuration.
//
// Une seule chose à régler : l'adresse de la boutique WooCommerce.
// `const` veut dire que la valeur est connue dès la compilation
// et ne changera jamais pendant que l'app tourne.

/// Adresse de la boutique (sans barre oblique à la fin).
const String adresseBoutique = 'http://boutique-iris.local';

/// Racine de la Store API de WooCommerce.
/// C'est l'API publique de la boutique : aucune clé secrète n'est nécessaire,
/// donc on peut l'appeler depuis une app mobile sans danger.
const String adresseApi = '$adresseBoutique/wp-json/wc/store/v1';
