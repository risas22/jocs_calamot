import 'dart:io';
import '../games/coop_points_game.dart';
import '../games/games.dart';
import '../user.dart';
import '../viewmodel/app_viewmodel.dart';


class CliGame {
  // Yo represento la Vista 3: menú del juego.
  //parael commit
  bool run(AppViewModel vm, User activeUser, VideoGame game) {
    // Yo devuelvo true si el usuario decide cerrar la app.
    // Yo devuelvo false si el usuario sale del juego.

    while (true) {
      print("\n=== JUEGO: ${game.name} (código: ${game.code}) ===");
      print("REPTE DEL DIA: ${game.dailyChallenge}\n");

      print("[H] Highscores");
      if (game is CoopPointsGame) {
        print("[G] Grupo (crear equipo)");
      }
      print("[P] Puntuación (añadir partida)");
      print("[E] Volver atrás");
      print("[T] Cerrar app");

      final op = stdin.readLineSync()?.trim().toUpperCase() ?? "";

      switch (op) {
        case "T":
          return true;

        case "E":
          return false;

        case "H":
          print("\n${game.showHighscores()}");
          break;

        case "P":
          _addScoreWithErrors(activeUser, game);
          break;

        case "G":
          if (game is CoopPointsGame) {
            _createTeam(vm, game);
          } else {
            print("ERROR: este juego no es cooperativo.");
          }
          break;

        default:
          print("ERROR: opción no válida.");
      }
    }
  }

  void _addScoreWithErrors(User user, VideoGame game) {
    if (game is PointsGame) {
      final points = _askInt("Introduzca puntos (entero): ");
      game.addScore(user.email, points);
      print("OK: puntuación guardada.");
      return;
    }

    if (game is CoopPointsGame) {
      final points = _askInt("Introduzca puntos (entero): ");
      game.addScore(user.email, points);
      print("OK: puntuación guardada.");
      return;
    }

    if (game is SpeedRunGame) {
      final d = _askDuration("Introduzca tiempo (hh:mm:ss): ");
      game.addTime(user.email, d);
      print("OK: tiempo guardado.");
      return;
    }

    if (game is WinLoseGame) {
      final win = _askWinLose("Introduzca resultado (V/D, 1/0, true/false): ");
      game.addResult(user.email, win);
      print("OK: resultado guardado.");
      return;
    }

    print("ERROR: tipo de juego desconocido.");
  }

  void _createTeam(AppViewModel vm, CoopPointsGame game) {
    print("Introduzca ID del equipo (ej: TEAM1):");
    final teamId = stdin.readLineSync()?.trim() ?? "";

    if (teamId.isEmpty) {
      print("ERROR: el id del equipo no puede estar vacío.");
      return;
    }

    print("Introduzca emails separados por comas:");
    final raw = stdin.readLineSync()?.trim() ?? "";

    final members = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (members.isEmpty) {
      print("ERROR: debe indicar al menos 1 miembro.");
      return;
    }

    for (final email in members) {
      if (!vm.existsUser(email)) {
        print("ERROR: no existe el usuario $email.");
        return;
      }
    }

    game.createTeam(teamId, members);
    print("OK: equipo creado ($teamId).");
  }

  int _askInt(String label) {
    while (true) {
      print(label);
      final raw = stdin.readLineSync()?.trim() ?? "";
      final n = int.tryParse(raw);

      if (n == null) {
        print("ERROR: debe introducir un número entero.");
        continue;
      }

      return n;
    }
  }

  Duration _askDuration(String label) {
    while (true) {
      print(label);
      final raw = stdin.readLineSync()?.trim() ?? "";

      final parts = raw.split(':');
      if (parts.length != 3) {
        print("ERROR: formato incorrecto. Use hh:mm:ss.");
        continue;
      }

      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final s = int.tryParse(parts[2]);

      if (h == null || m == null || s == null) {
        print("ERROR: hh:mm:ss debe ser numérico.");
        continue;
      }

      if (m < 0 || m > 59 || s < 0 || s > 59 || h < 0) {
        print("ERROR: valores fuera de rango.");
        continue;
      }

      return Duration(hours: h, minutes: m, seconds: s);
    }
  }

  bool _askWinLose(String label) {
    while (true) {
      print(label);
      final raw = stdin.readLineSync()?.trim().toUpperCase() ?? "";

      if (raw == "V" || raw == "1" || raw == "TRUE") return true;
      if (raw == "D" || raw == "0" || raw == "FALSE") return false;

      print("ERROR: valor inválido. Ejemplos: V, D, 1, 0, true, false.");
    }
  }
}
