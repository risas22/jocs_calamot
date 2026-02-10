part of 'games.dart';
// Indico que este archivo forma parte de la librería "games.dart".
// Así puedo usar la jerarquía de clases (VideoGame, etc.) definida allí sin tener que importar nada más.

/// RESUMEN (qué hago aquí)
/// Implemento un juego cooperativo de puntos:
/// - Cada jugador guarda sus puntuaciones individuales (int) en `scores` (del padre VideoGame).
/// - Además, permito crear equipos (`teams`) con una lista de emails como miembros.
/// - Cuando muestro highscores, calculo la puntuación total de cada equipo sumando
///   TODAS las puntuaciones de TODOS los miembros del equipo y ordeno el ranking de mayor a menor.
final class CoopPointsGame extends VideoGame<int> {
  // Defino una estructura para guardar equipos:
  // - La clave (String) es el ID del equipo (por ejemplo: "TEAM1").
  // - El valor (List<String>) es la lista de emails de los miembros del equipo.
  final Map<String, List<String>> teams = {};

  CoopPointsGame({
    required String name,
    required String code,
    required GameStyle style,
    required double buyPrice,
    required double rentPrice,
  }) : super(
    // Paso estos datos al constructor del padre VideoGame.
    // El padre se encarga de guardar nombre, código, estilo y precios.
    name: name,
    code: code,
    style: style,
    buyPrice: buyPrice,
    rentPrice: rentPrice,
  );

  @override
  String get dailyChallenge => "Como equipo, sumad 5000 puntos hoy.";
  // Sobrescribo el reto del día específico para este juego cooperativo.
  // Devuelvo el texto que se mostrará al usuario cuando entre al juego.

  void createTeam(String teamId, List<String> members) {
    // Creo (o reemplazo) un equipo dentro del mapa `teams`.
    // Si el teamId ya existía, aquí lo piso y dejo la nueva lista de miembros.
    teams[teamId] = members;
  }

  @override
  String showHighscores() {
    // Genero y devuelvo un ranking "TOP 10" de equipos por puntos acumulados.

    final entries = <MapEntry<String, int>>[];
    // Preparo una lista auxiliar donde guardaré:
    // - key: el id del equipo
    // - value: los puntos totales calculados de ese equipo

    for (final t in teams.entries) {
      // Recorro cada equipo del mapa.
      // t.key  -> id del equipo
      // t.value -> lista de miembros (emails)

      int total = 0;
      // Inicializo la suma total del equipo a 0.

      for (final member in t.value) {
        // Recorro todos los miembros (emails) del equipo.

        for (final p in (scores[member] ?? <int>[])) {
          // Obtengo la lista de puntuaciones del miembro desde `scores` (del padre).
          // Si el miembro aún no tiene puntuaciones, uso una lista vacía para evitar null.

          total += p;
          // Sumo cada puntuación individual al total del equipo.
        }
      }

      entries.add(MapEntry(t.key, total));
      // Guardo el total final del equipo en la lista auxiliar.
    }

    entries.sort((a, b) => b.value.compareTo(a.value));
    // Ordeno los equipos de mayor a menor puntos:
    // - b.value compareTo a.value -> ranking descendente.

    final top = entries.take(10).toList();
    // Me quedo con los 10 primeros (o menos si no hay tantos equipos).

    if (top.isEmpty) return "No hay highscores todavía.";
    // Si no hay equipos o nadie tiene puntos, devuelvo un texto simple.

    final buffer = StringBuffer();
    // Creo un StringBuffer para construir el texto final de forma eficiente.

    buffer.writeln("=== HIGHSCORES (COOP PUNTOS) ===");
    // Escribo el título del ranking.

    for (int i = 0; i < top.length; i++) {
      // Recorro el top y voy creando cada línea del ranking con su posición.

      buffer.writeln("${i + 1}. Equipo ${top[i].key} -> ${top[i].value} puntos");
      // Imprimo:
      // - posición (i+1)
      // - nombre/id del equipo
      // - puntos totales
    }

    return buffer.toString();
    // Devuelvo el texto final ya construido.
  }
}
