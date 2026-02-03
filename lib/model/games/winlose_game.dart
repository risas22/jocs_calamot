part of 'games.dart';
// Yo importo la base.


class WinLoseGame extends VideoGame<bool> {
  // Yo implemento un juego donde cada partida es victoria(true) o derrota(false).

  WinLoseGame({
    required super.name,
    required super.code,
    required super.style,
    required super.buyPrice,
    required super.rentPrice,
  });

  @override
  String get dailyChallenge {
    // Yo defino el reto diario para victorias/derrotas.

    return "Gana 3 partidas seguidas.";
  }

  @override
  String showHighscores() {
    // Yo calculo ranking por % de victorias.
    // Si hay empate, gana quien tenga más victorias.

    final entries = <_WinLoseEntry>[];
    // Yo creo una lista con estadísticas ya calculadas.

    for (final e in scores.entries) {
      final email = e.key;
      final list = e.value;

      if (list.isEmpty) continue;

      var wins = 0;
      // Yo cuento victorias.

      for (final r in list) {
        if (r) wins++;
        // Si r es true, yo sumo una victoria.
      }

      final total = list.length;
      // Yo guardo el total de partidas.

      final percent = wins / total;
      // Yo calculo el porcentaje (0..1).

      entries.add(_WinLoseEntry(email, wins, total, percent));
      // Yo guardo la entrada.
    }

    entries.sort((a, b) {
      // Yo ordeno por:
      // 1) % victorias desc
      // 2) victorias desc

      final byPercent = b.percent.compareTo(a.percent);
      if (byPercent != 0) return byPercent;

      return b.wins.compareTo(a.wins);
    });

    final top = entries.take(10).toList();

    if (top.isEmpty) return "No hay highscores todavía.";

    final buffer = StringBuffer();
    buffer.writeln("=== HIGHSCORES (VICTORIAS/DERROTAS) ===");

    for (var i = 0; i < top.length; i++) {
      final e = top[i];
      buffer.writeln(
        "${i + 1}. ${e.email} -> ${(e.percent * 100).toStringAsFixed(1)}% "
            "(V=${e.wins}, T=${e.total})",
      );
    }

    return buffer.toString();
  }
}

class _WinLoseEntry {
  // Yo creo una clase interna para ordenar fácil.

  final String email;
  // Yo guardo el email.

  final int wins;
  // Yo guardo el número de victorias.

  final int total;
  // Yo guardo el número total de partidas.

  final double percent;
  // Yo guardo el porcentaje de victorias.

  _WinLoseEntry(this.email, this.wins, this.total, this.percent);
// Yo construyo la entrada.
}
