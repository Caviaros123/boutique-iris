// Le journal de l'app (les « logs »).
//
// Un logger écrit dans le terminal ce que fait l'app pendant qu'elle tourne :
// c'est l'équivalent de la console de Postman. On garde le terminal de
// `flutter run` ouvert à côté de l'app et on suit chaque requête.
//
// Pourquoi pas `print` ? Un logger ajoute l'heure et surtout un NIVEAU :
//   journal.d(...)  debug    : le détail, utile pendant le développement
//   journal.i(...)  info     : une étape normale s'est bien passée
//   journal.w(...)  warning  : quelque chose d'anormal, mais l'app continue
//   journal.e(...)  error    : une erreur
//
// Dans le terminal, chaque ligne commence par son niveau : [D] [I] [W] [E].

import 'package:logger/logger.dart';

final journal = Logger(
  // Niveau minimum affiché. `Level.debug` montre tout ; mettre
  // `Level.warning` pour ne garder que les problèmes.
  level: Level.debug,
  // Par défaut le paquet se tait hors mode debug : ce filtre affiche
  // toujours les messages à partir du niveau choisi ci-dessus.
  filter: ProductionFilter(),
  // La mise en forme de chaque ligne : voir la classe ci-dessous.
  printer: LigneSimple(),
);

/// Met en forme un message : `16:34:08 [I] le texte`.
/// Sans couleurs : elles s'affichent mal dans certaines consoles
/// (Xcode, Android Studio).
class LigneSimple extends LogPrinter {
  static const _lettres = {
    Level.debug: 'D',
    Level.info: 'I',
    Level.warning: 'W',
    Level.error: 'E',
  };

  @override
  List<String> log(LogEvent event) {
    // "2026-12-07T16:34:08.197" : on ne garde que l'heure, de la position 11 à 19.
    final heure = event.time.toIso8601String().substring(11, 19);
    final lettre = _lettres[event.level] ?? '?';
    return ['$heure [$lettre] ${event.message}'];
  }
}
