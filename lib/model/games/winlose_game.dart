part of 'games.dart';

/// RESUM GENERAL
/// Represento un joc de **Victòries / Derrotes**.
/// En aquest joc, cada partida es guarda com:
/// - `true`  => victòria
/// - `false` => derrota
///
/// M’encarrego de:
/// - Definir el repte diari d’aquest tipus de joc,
/// - Calcular el rànquing (Top 10) basant-me en el **percentatge de victòries**,
/// - Fer un desempat per **nombre de victòries** si dos usuaris tenen el mateix %.

final class WinLoseGame extends VideoGame<bool> {
  /// Constructor del joc.
  /// Reutilitzo el constructor del pare (`VideoGame`) amb `super.*`
  /// perquè els camps són exactament els mateixos (nom, codi, estil i preus).
  WinLoseGame({
    required super.name,
    required super.code,
    required super.style,
    required super.buyPrice,
    required super.rentPrice,
  });

  /// Repte diari que mostraré a l’usuari quan entra al joc.
  @override
  String get dailyChallenge => "Guanya 3 partides seguides.";

  /// Genero el text del TOP 10 del joc.
  /// Regles:
  /// - Primer calculo, per cada usuari, victòries, total i percentatge.
  /// - Després ordeno per percentatge descendent.
  /// - Si hi ha empat, ordeno per victòries descendent.
  /// - Finalment retorno un text format llest per imprimir.
  @override
  String showHighscores() {
    // Creo una llista de resums (1 resum per usuari) per poder ordenar fàcilment.
    List<_WinLoseSummary> ranking = <_WinLoseSummary>[];

    // Recorro totes les entrades del mapa `scores`:
    // - clau: email
    // - valor: llista de bool (true/false)
    for (final entry in scores.entries) {
      // Guardo l’email del jugador.
      final email = entry.key;

      // Guardo la llista de partides (victòries/derrotes).
      final plays = entry.value;

      // Si no té partides, no el poso al rànquing.
      if (plays.isEmpty) continue;

      // Compto quantes victòries té l’usuari.
      int wins = 0;

      // Recorro totes les partides i sumo 1 quan és una victòria (true).
      for (int i = 0; i < plays.length; i++) {
        if (plays[i] == true) {
          wins++;
        }
      }

      // Calculo el total de partides jugades.
      final total = plays.length;

      // Calculo el percentatge de victòries en format 0..100.
      final percent = (wins / total) * 100;

      // Afegeixo el resum ja calculat a la llista per ordenar després.
      ranking.add(
        _WinLoseSummary(
          email: email,
          wins: wins,
          total: total,
          percent: percent,
        ),
      );
    }

    // Ordeno el rànquing:
    // 1) percentatge descendent
    // 2) victòries descendent (desempat)
    ranking.sort(_compareRanking);

    // Si hi ha més de 10 entrades, em quedo només amb les primeres 10.
    if (ranking.length > 10) {
      ranking = ranking.sublist(0, 10);
    }

    // Construeixo el text de sortida amb un StringBuffer (més eficient que concatenar).
    final buffer = StringBuffer();

    // Títol del rànquing.
    buffer.writeln("=== TOP 10 (VICTÒRIES / DERROTES) ===");

    // Imprimo cada línia del top.
    for (int i = 0; i < ranking.length; i++) {
      final r = ranking[i];

      // Exemple:
      // 1. user@mail.com -> 66.7% (2/3)
      buffer.writeln(
        "${i + 1}. ${r.email} -> ${r.percent.toStringAsFixed(1)}% "
            "(${r.wins}/${r.total})",
      );
    }

    // Si no hi havia ningú al rànquing, ho indico clarament.
    if (ranking.isEmpty) {
      buffer.writeln("Encara no hi ha partides.");
    }

    // Retorno el text final ja format.
    return buffer.toString();
  }

  /// Funció d’ordenació del rànquing.
  /// Comparo dues entrades (a i b) segons les regles:
  /// - Primer, percentatge (descendent)
  /// - Si empaten, victòries (descendent)
  int _compareRanking(_WinLoseSummary a, _WinLoseSummary b) {
    // Primer criteri: percentatge més alt va abans.
    final order = b.percent.compareTo(a.percent);
    if (order != 0) return order;

    // Segon criteri (desempat): més victòries va abans.
    return b.wins.compareTo(a.wins);
  }
}

/// Classe auxiliar interna per guardar estadístiques per usuari.
/// NO sóc un joc, només una estructura per ordenar i imprimir resultats.
/// La declaro `final class` perquè ningú l’hereti i perquè sigui simple i segura.
final class _WinLoseSummary {
  /// Email del jugador.
  final String email;

  /// Nombre de victòries.
  final int wins;

  /// Total de partides.
  final int total;

  /// Percentatge de victòries (0..100).
  final double percent;

  /// Constructor del resum.
  /// Obligo a passar tots els camps perquè el resum sempre sigui complet.
  _WinLoseSummary({
    required this.email,
    required this.wins,
    required this.total,
    required this.percent,
  });
}
