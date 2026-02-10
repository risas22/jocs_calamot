import '../games/games.dart';
import '../user.dart';
import '../viewmodel/app_viewmodel.dart';
import '../../utils/cli_io.dart';

/// RESUM GENERAL
/// Represento la vista CLI del **menú d’un joc**.
/// Des d’aquí permeto a l’usuari:
/// - Veure el repte del dia del joc,
/// - Consultar els highscores,
/// - Afegir una nova partida (puntuació/temps/victòria-derrota),
/// - Crear equips si el joc és cooperatiu (CoopPointsGame),
/// - Tornar enrere al menú d’usuari,
/// - Fer logout o tancar l’aplicació.
///

class CliGame {
  /// Represento la vista del Joc (CLI).

  bool run(AppViewModel vm, User activeUser, VideoGame game) {
    // Mantinc el menú del joc actiu fins que l’usuari torni enrere, faci logout o tanqui l’app.
    while (true) {
      try {
        // Imprimeixo la capçalera bonica amb el nom/codi del joc i el repte del dia.
        _printHeader(game);

        // Imprimeixo les opcions del menú del joc.
        _printMenuOptions(game);

        // Defineixo les opcions vàlides del menú.
        // Nota: B/E/T també són “comandes globals” gestionades per readOption.
        final validOptions = <String>["H", "P", "B", "E", "T"];

        // Si el joc és cooperatiu, afegeixo l’opció G (crear equip).
        if (game is CoopPointsGame) {
          validOptions.insert(2, "G"); // Col·loco G de manera “bonica” després d’H i P.
        }

        // Llegeixo l’opció del menú (i també gestiono B/E/T com comandes globals).
        final op = readOption(
          label: "Opció",
          validOptions: validOptions,
          allowBack: true,   // B
          allowLogout: true, // E
          allowExit: true,   // T
        );

        // Actuo segons l’opció escollida.
        switch (op) {
          case "T":
          // Provoco el tancament de l’aplicació amb l’excepció global.
            throw ExitAppException();

          case "E":
          // Provoco el logout amb l’excepció global.
            throw LogoutException();

          case "B":
          // Quan l’usuari surt del joc (torna enrere), consumeixo 1 hora si era una prova.
            vm.consumeOneHourIfTrial(activeUser, game.code);
            // I retorno false perquè el caller interpreti “tornar al menú d’usuari”.
            return false;

          case "H":
          // Mostro la pantalla de highscores.
            _showHighscores(game);
            // Espero ENTER/B/E/T per tornar.
            waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
            break;

          case "P":
          // Inicio el flux per afegir una nova puntuació/partida.
            _addScoreFlow(activeUser, game);
            // Espero ENTER/B/E/T per tornar.
            waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
            break;

          case "G":
          // Aquesta opció només és possible si el joc és CoopPointsGame (ja està validat).
            _createTeamFlow(vm, game as CoopPointsGame);
            // Espero ENTER/B/E/T per tornar.
            waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
            break;
        }
      } on LogoutException {
        // Si l’usuari fa logout des d’aquí, desautentico la sessió.
        vm.logout();
        // I ho comunico.
        print("OK: has tancat la sessió.");
        // I retorno true perquè el caller interpreti “tornar al login”.
        return true;
      } on ExitAppException {
        // Si l’usuari tanca l’app, rellanço per a que el main ho gestioni.
        rethrow;
      }
    }
  }

  // =========================================================
  // UI (PRINTS)
  // =========================================================

  void _printHeader(VideoGame game) {
    // Imprimeixo una capçalera decorada i la info del joc.
    print("""
╔══════════════════════════════════════════════╗
║                  MENÚ DEL JOC                ║
╚══════════════════════════════════════════════╝
Joc: ${game.name}   (codi: ${game.code})
-----------------------------------------------
REPTA DEL DIA: ${game.dailyChallenge}
""");
  }

  void _printMenuOptions(VideoGame game) {
    // Imprimeixo les opcions disponibles per al joc.
    print("[H] Highscores");
    print("[P] Puntuació (afegir partida)");

    // Si és cooperatiu, també mostro l’opció de crear equip.
    if (game is CoopPointsGame) {
      print("[G] Grup (crear equip)");
    }

    // Opcions globals.
    print("[B] Enrere (tornar al menú d’usuari)");
    print("[E] Logout (tancar sessió)");
    print("[T] Tancar l’app");
  }

  void _showHighscores(VideoGame game) {
    // Mostro el títol i el text retornat pel joc.
    print("\n--- HIGHSCORES ---");
    print(game.showHighscores());
  }

  // =========================================================
  // SCORE FLOW
  // =========================================================

  void _addScoreFlow(User user, VideoGame game) {
    // Afegeixo una puntuació segons el tipus de joc.

    if (game is PointsGame) {
      // Si és un joc de punts, demano un enter.
      final points = _askInt("Introdueix punts (enter)");
      // Guardo la puntuació al joc.
      game.addScore(user.email, points);
      // Confirmo a l’usuari.
      print("OK: puntuació guardada.");
      return;
    }

    if (game is CoopPointsGame) {
      // Si és cooperatiu (també punts), demano un enter.
      final points = _askInt("Introdueix punts (enter)");
      // Guardo la puntuació per l’usuari.
      game.addScore(user.email, points);
      // Confirmo a l’usuari.
      print("OK: puntuació guardada.");
      return;
    }

    if (game is SpeedRunGame) {
      // Si és speedrun, demano un temps en format hh:mm:ss.
      final d = _askDuration("Introdueix temps (hh:mm:ss)");
      // Guardo el temps al joc.
      game.addScore(user.email, d);
      // Confirmo a l’usuari.
      print("OK: temps guardat.");
      return;
    }

    if (game is WinLoseGame) {
      // Si és victòria/derrota, Demano un booleà interpretat per l’usuari.
      final win = _askWinLose("Introdueix resultat (V/D, 1/0, true/false)");
      // Guardo el resultat.
      game.addScore(user.email, win);
      // Confirmo a l’usuari.
      print("OK: resultat guardat.");
      return;
    }

    // Si no coincideix amb cap tipus esperat, aviso.
    print("ERROR: tipus de joc desconegut.");
  }

  // =========================================================
  // TEAM FLOW (COOP)
  // =========================================================

  void _createTeamFlow(AppViewModel vm, CoopPointsGame game) {
    // Creo un equip (només per jocs cooperatius).

    // Demano l’ID de l’equip (amb suport de B/E/T).
    final teamId = readNonEmptyOrCommand(
      label: "ID de l’equip",
      allowBack: true,
      allowLogout: true,
      allowExit: true,
    );

    // Si l’usuari ha triat tornar enrere, surto del flux.
    if (teamId == null) return;

    // Demano els membres (emails separats per comes).
    final rawMembers = readNonEmptyOrCommand(
      label: "Emails separats per comes",
      allowBack: true,
      allowLogout: true,
      allowExit: true,
    );

    // Si l’usuari ha triat tornar enrere, surto del flux.
    if (rawMembers == null) return;

    // Converteixo el text a una llista d’emails:
    // - separo per comes
    // - faig trim
    // - elimino buits
    final members = rawMembers
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Si no hi ha membres, mostro error.
    if (members.isEmpty) {
      print("ERROR: has d’indicar com a mínim 1 membre.");
      return;
    }

    // Valido que tots els emails existeixen com a usuaris del sistema.
    for (final email in members) {
      if (!vm.existsUser(email)) {
        print("ERROR: no existeix l’usuari $email.");
        return;
      }
    }

    // Creo l’equip al joc.
    game.createTeam(teamId.trim(), members);

    // Confirmo a l’usuari.
    print("OK: equip creat ($teamId).");
  }

  // =========================================================
  // INPUT HELPERS
  // =========================================================

  int _askInt(String label) {
    // Demano un enter fins que sigui vàlid (o fins que l’usuari faci logout/tanqui l’app).
    while (true) {
      // Llegeixo un text no buit o una comanda global.
      final raw = readNonEmptyOrCommand(
        label: label,
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari ha fet B, continuo demanant dins d’aquest flux.
      if (raw == null) continue;

      // Intento convertir a int.
      final n = int.tryParse(raw.trim());

      // Si no és un número, aviso i repeteixo.
      if (n == null) {
        print("ERROR: has d’introduir un número enter.");
        continue;
      }

      // Si és correcte, retorno el valor.
      return n;
    }
  }

  Duration _askDuration(String label) {
    // Demano una durada en format hh:mm:ss fins que sigui vàlida.
    while (true) {
      // Llegeixo un text no buit o una comanda global.
      final raw = readNonEmptyOrCommand(
        label: label,
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari ha fet B, torno a demanar.
      if (raw == null) continue;

      // Separo la cadena per ":".
      final parts = raw.trim().split(':');

      // Si no hi ha exactament 3 parts, el format és incorrecte.
      if (parts.length != 3) {
        print("ERROR: format incorrecte. Usa hh:mm:ss.");
        continue;
      }

      // Intento parsejar cada part.
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final s = int.tryParse(parts[2]);

      // Si alguna part no és numèrica, aviso.
      if (h == null || m == null || s == null) {
        print("ERROR: hh:mm:ss ha de ser numèric.");
        continue;
      }

      // Valido rangs típics: minuts i segons 0..59 i hores >= 0.
      if (h < 0 || m < 0 || m > 59 || s < 0 || s > 59) {
        print("ERROR: valors fora de rang.");
        continue;
      }

      // Si tot és correcte, retorno el Duration.
      return Duration(hours: h, minutes: m, seconds: s);
    }
  }

  bool _askWinLose(String label) {
    // Demano una victòria/derrota fins que sigui vàlida.
    while (true) {
      // Llegeixo un text no buit o una comanda global.
      final raw = readNonEmptyOrCommand(
        label: label,
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari ha fet B, torno a demanar.
      if (raw == null) continue;

      // Normalitzo a majúscules per acceptar variants.
      final up = raw.trim().toUpperCase();

      // Interpreto diferents valors per “victòria”.
      if (up == "V" || up == "1" || up == "TRUE") return true;

      // Interpreto diferents valors per “derrota”.
      if (up == "D" || up == "0" || up == "FALSE") return false;

      // Si no és cap valor vàlid, aviso i repeteixo.
      print("ERROR: valor invàlid. Exemples: V, D, 1, 0, true, false.");
    }
  }
}
