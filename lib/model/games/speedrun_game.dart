part of 'games.dart';

/// RESUM GENERAL
/// Represento un joc de tipus *speedrun*, on cada partida guarda un `Duration`.
/// En aquest joc, **menys temps = millor**.
/// Per calcular els highscores:
/// - Agafo la **millor marca (mínima durada)** de cada usuari,
/// - Ordeno de **menor a major**,
/// - I mostro només el **Top 10**.

final class SpeedRunGame extends VideoGame<Duration> {
  /// Constructor del joc SpeedRun.
  /// Rebo les dades del joc i les passo directament al constructor del pare.
  SpeedRunGame({
    required super.name,
    required super.code,
    required super.style,
    required super.buyPrice,
    required super.rentPrice,
  });

  /// Defineixo el repte diari per al joc de speedrun.
  /// Aquest missatge es mostra a l’usuari dins la vista del joc.
  @override
  String get dailyChallenge {
    return "Acaba el joc en menys de 2h.";
  }

  /// Genero el text dels highscores del joc.
  /// Aquí faig un rànquing on guanya qui té el **millor temps** (el més baix).
  @override
  String showHighscores() {
    // Preparo el top 10: millor marca per usuari (menys temps = millor).
    final entries = <MapEntry<String, Duration>>[];

    // Recorro totes les puntuacions guardades (email -> llista de durades).
    for (final e in scores.entries) {
      final email = e.key;
      final list = e.value;

      // Si aquest usuari no té cap partida, el salto.
      if (list.isEmpty) continue;

      // Començo assumint que la primera durada és la millor.
      var best = list.first;

      // Recorro totes les durades per trobar la mínima.
      for (final d in list) {
        if (d < best) best = d;
      }

      // Guardo l’email i la seva millor marca.
      entries.add(MapEntry(email, best));
    }

    // Ordeno de menor a major perquè menys temps és millor.
    entries.sort((a, b) => a.value.compareTo(b.value));

    // Em quedo només amb els 10 primers.
    final top = entries.take(10).toList();

    // Si no hi ha cap registre, ho indico a l’usuari.
    if (top.isEmpty) return "No hi ha temps registrats encara.";

    // Construeixo el text final amb StringBuffer.
    final buffer = StringBuffer();
    buffer.writeln("=== TOP 10 (SPEEDRUN) ===");

    // Escric cada posició del rànquing amb el temps formatat.
    for (var i = 0; i < top.length; i++) {
      buffer.writeln(
        "${i + 1}. ${top[i].key} -> ${_formatDuration(top[i].value)}",
      );
    }

    // Retorno el text final.
    return buffer.toString();
  }

  /// Formatejo un `Duration` a un text fàcil de llegir:
  /// Exemple: "1h 10m 5s"

  String _formatDuration(Duration d) {
    // Calculo hores, minuts i segons.
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;

    // Vaig construint parts del text només si tenen sentit.
    final parts = <String>[];

    // Si hi ha hores, les mostro.
    if (h > 0) parts.add("${h}h");

    // Si hi ha minuts, els mostro; i si hi ha hores, també mostro minuts encara que siguin 0.
    if (m > 0 || h > 0) parts.add("${m}m");

    // Els segons sempre els mostro.
    parts.add("${s}s");

    // Ajunto les parts amb espais.
    return parts.join(' ');
  }
}
