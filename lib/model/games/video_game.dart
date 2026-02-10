part of 'games.dart';

/// RESUM GENERAL
/// Represento la **classe base de tots els jocs** del sistema.
/// Aquesta classe és `sealed`, així que:
/// - Només pot ser estesa pels jocs definits dins del mateix library (`games.dart`).
/// - Serveix com a contracte comú per a tots els tipus de joc (punts, speedrun, coop, etc.).
///
/// M’encarrego de:
/// - Guardar les dades bàsiques del joc (nom, codi, estil, preus),
/// - Gestionar les puntuacions genèriques mitjançant un tipus genèric `<T>`,
/// - Definir què **tots els jocs han d’implementar**:
///   - un repte diari (`dailyChallenge`)
///   - i un sistema de highscores (`showHighscores`).

sealed class VideoGame<T> {
  /// Nom visible del joc.
  final String name;

  /// Codi únic del joc (identificador).
  final String code;

  /// Estil del joc (shooter, plataformes, cartes, etc.).
  final GameStyle style;

  /// Preu de compra del joc.
  final double buyPrice;

  /// Preu de lloguer del joc.
  final double rentPrice;

  /// Mapa de puntuacions:
  /// - clau: email de l’usuari
  /// - valor: llista de puntuacions del tipus T
  ///
  /// El tipus T pot ser:
  /// - int (punts),
  /// - Duration (temps),
  /// - bool (victòria / derrota),
  /// segons el joc.
  final Map<String, List<T>> scores = {};

  /// Constructor base del joc.
  /// Inicialitzo totes les dades comunes a qualsevol tipus de joc.
  VideoGame({
    required this.name,
    required this.code,
    required this.style,
    required this.buyPrice,
    required this.rentPrice,
  });

  /// Afegeixo una nova puntuació per a un usuari.
  ///
  /// Funcionament:
  /// - Si l’usuari no té encara cap entrada al mapa, li creo una llista buida.
  /// - Afegeixo la nova puntuació al final de la seva llista.
  void addScore(String email, T score) {
    // Si l’email no existeix al mapa, creo una llista buida.
    scores.putIfAbsent(email, () => <T>[]);

    // Afegeixo la puntuació a la llista de l’usuari.
    scores[email]!.add(score);
  }

  /// Repte diari del joc.
  ///
  /// Cada classe filla **ha d’implementar** aquest getter
  /// i retornar un text en català per mostrar a l’usuari.
  String get dailyChallenge;

  /// Mostra el rànquing del joc.
  ///
  /// Cada tipus de joc implementa la seva pròpia lògica:
  /// - punts: màxima puntuació,
  /// - speedrun: menor temps,
  /// - coop: suma d’equip,
  /// - victòries: percentatge.
  ///
  /// Sempre retorna un `String` ja format per imprimir.
  String showHighscores();
}
