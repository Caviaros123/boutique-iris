// ÉTAPE 2 : le modèle Produit.
//
// L'API répond en JSON : du texte. En Dart, ce texte devient une
// Map<String, dynamic> (des clés et des valeurs de n'importe quel type).
// On le transforme tout de suite en objet Produit : ensuite l'éditeur
// connaît nos champs, propose l'autocomplétion et signale les fautes de frappe.

class Produit {
  // `final` : la valeur est donnée une fois, à la création, puis ne bouge plus.
  final int id;
  final String nom;
  final String description;
  final String descriptionLongue;
  final int prixCentimes;
  final String? image; // le `?` : ce champ peut être absent (null)
  final String? grandeImage;
  final bool enStock;
  final bool aDesOptions; // produit à options (taille, poids...)

  // Le constructeur. `required` oblige à donner la valeur.
  const Produit({
    required this.id,
    required this.nom,
    required this.description,
    this.descriptionLongue = '',
    required this.prixCentimes,
    required this.image,
    this.grandeImage,
    required this.enStock,
    required this.aDesOptions,
  });

  // Un constructeur « factory » : il fabrique un Produit à partir du JSON.
  // Les clés ('name', 'prices'...) sont celles que l'on voit dans Postman.
  factory Produit.fromJson(Map<String, dynamic> json) {
    final List images = json['images'] ?? [];
    final Map<String, dynamic>? premiereImage =
        images.isNotEmpty && images.first is Map<String, dynamic>
            ? images.first as Map<String, dynamic>
            : null;

    final Map<String, dynamic> prices =
        json['prices'] is Map<String, dynamic> ? json['prices'] : {};

    return Produit(
      id: json['id'] ?? 0,
      nom: texteSansHtml((json['name'] ?? '').toString()),
      description: texteSansHtml((json['short_description'] ?? '').toString()),
      descriptionLongue: texteSansHtml((json['description'] ?? '').toString()),
      // L'API donne le prix en centimes, sous forme de texte : "1690".
      prixCentimes: int.tryParse((prices['price'] ?? '0').toString()) ?? 0,
      image: premiereImage?['thumbnail']?.toString(),
      grandeImage: premiereImage?['src']?.toString(),
      enStock: json['is_in_stock'] ?? false,
      aDesOptions: json['has_options'] ?? false,
    );
  }

  // Un « getter » : une valeur calculée, qui se lit comme un champ.
  String get prix => formaterPrix(prixCentimes);
}

/// Transforme 1690 (centimes) en « 16,90 € ».
String formaterPrix(int centimes) {
  final euros = centimes ~/ 100; // ~/ : division entière
  final reste = (centimes % 100).toString().padLeft(2, '0');
  return '$euros,$reste €';
}

/// WooCommerce renvoie parfois du HTML (« <p>Trois thés</p> »).
/// On retire les balises et on remet les caractères spéciaux courants.
String texteSansHtml(String texte) {
  return texte
      .replaceAll(RegExp(r'<!--[\s\S]*?-->'), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&rsquo;', '’')
      .replaceAll('&#8217;', '’')
      .replaceAll('&times;', '×')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}