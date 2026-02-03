part of 'games.dart';
// Yo indico que este archivo pertenece a la library "games", así puedo extender sealed sin error.

final class PointsGame extends VideoGame<int> {
  // Yo represento un juego donde la puntuación es un int y gana quien tenga más.

  PointsGame({
    required String name,
    required String code,
    required GameStyle style,
    required double buyPrice,
    required double rentPrice,
  }) : super(
    name: name,
    code: code,
    style: style,
    buyPrice: buyPrice,
    rentPrice: rentPrice,
  );
  // Yo llamo al constructor del padre con parámetros con nombre.

  @override
  String get dailyChallenge {
    return "Aumenta 2000 puntos hoy.";
  }
  // Yo defino el reto del día para este tipo de juego.

  @override
  String showHighscores() {
    // Yo ordeno todos los puntos por usuario de mayor a menor.

    final entries = <MapEntry<String, int>>[];
    // Yo preparo una lista de (email -> mejor puntuación).

    for (final e in scores.entries) {
      // Yo recorro todos los usuarios que tienen puntuaciones.

      if (e.value.isEmpty) continue;
      // Yo ignoro si no hay puntuaciones.

      final best = e.value.reduce((a, b) => a > b ? a : b);
      // Yo saco la mejor puntuación del usuario.

      entries.add(MapEntry(e.key, best));
      // Yo guardo el resultado.
    }

    entries.sort((a, b) => b.value.compareTo(a.value));
    // Yo ordeno de mayor a menor (más puntos = mejor).

    final top = entries.take(10).toList();
    // Yo me quedo con el top 10.

    if (top.isEmpty) return "No hay highscores todavía.";
    // Si no hay datos, devuelvo mensaje.

    final buffer = StringBuffer();
    // Yo uso un buffer para construir el texto.

    buffer.writeln("=== HIGHSCORES (PUNTOS) ===");
    // Yo escribo el título.

    for (int i = 0; i < top.length; i++) {
      buffer.writeln("${i + 1}. ${top[i].key} -> ${top[i].value} puntos");
      // Yo escribo cada posición del ranking.
    }

    return buffer.toString();
    // Yo devuelvo el texto final.
  }
}
