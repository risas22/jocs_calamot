part of 'games.dart';
// Yo importo la base.

class SpeedRunGame extends VideoGame<Duration> {
  // Yo implemento un juego donde la puntuación es un tiempo.

  SpeedRunGame({
    required super.name,
    required super.code,
    required super.style,
    required super.buyPrice,
    required super.rentPrice,
  });

  @override
  String get dailyChallenge {
    // Yo defino el reto diario para speedrun.

    return "Acaba en menos de 2h.";
    // Yo devuelvo un reto acorde.
  }

  @override
  String showHighscores() {
    // Yo genero el top 10 por “mejor tiempo” de cada usuario.

    final entries = <MapEntry<String, Duration>>[];
    // Yo preparo (email -> mejorTiempo).

    for (final e in scores.entries) {
      final email = e.key;
      final list = e.value;

      if (list.isEmpty) continue;

      var best = list.first;
      // Yo asumo inicialmente que el primero es el mejor (menor).

      for (final d in list) {
        // Yo recorro tiempos.

        if (d < best) best = d;
        // Yo me quedo con el menor, porque menos tiempo = mejor.
      }

      entries.add(MapEntry(email, best));
    }

    entries.sort((a, b) => a.value.compareTo(b.value));
    // Yo ordeno de menor a mayor (mejor tiempo arriba).

    final top = entries.take(10).toList();

    if (top.isEmpty) return "No hay highscores todavía.";

    final buffer = StringBuffer();
    buffer.writeln("=== HIGHSCORES (SPEEDRUN) ===");

    for (var i = 0; i < top.length; i++) {
      buffer.writeln("${i + 1}. ${top[i].key} -> ${_format(top[i].value)}");
      // Yo imprimo el tiempo formateado.
    }

    return buffer.toString();
  }

  String _format(Duration d) {
    // Yo formateo Duration a hh:mm:ss.

    String two(int n) => n.toString().padLeft(2, '0');
    // Yo creo una función auxiliar para poner 2 dígitos.

    final h = two(d.inHours);
    // Yo calculo horas.

    final m = two(d.inMinutes.remainder(60));
    // Yo calculo minutos restantes.

    final s = two(d.inSeconds.remainder(60));
    // Yo calculo segundos restantes.

    return "$h:$m:$s";
    // Yo devuelvo el formato final.
  }
}
