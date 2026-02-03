part of 'games.dart';

final class CoopPointsGame extends VideoGame<int> {
  final Map<String, List<String>> teams = {};

  CoopPointsGame({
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

  @override
  String get dailyChallenge => "Como equipo, sumad 5000 puntos hoy.";

  void createTeam(String teamId, List<String> members) {
    teams[teamId] = members;
  }

  @override
  String showHighscores() {
    final entries = <MapEntry<String, int>>[];

    for (final t in teams.entries) {
      int total = 0;

      for (final member in t.value) {
        for (final p in (scores[member] ?? <int>[])) {
          total += p;
        }
      }

      entries.add(MapEntry(t.key, total));
    }

    entries.sort((a, b) => b.value.compareTo(a.value));

    final top = entries.take(10).toList();
    if (top.isEmpty) return "No hay highscores todavía.";

    final buffer = StringBuffer();
    buffer.writeln("=== HIGHSCORES (COOP PUNTOS) ===");

    for (int i = 0; i < top.length; i++) {
      buffer.writeln("${i + 1}. Equipo ${top[i].key} -> ${top[i].value} puntos");
    }

    return buffer.toString();
  }
}
