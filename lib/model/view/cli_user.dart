import 'package:jocs_calamot/utils/string_extensions.dart';

import '../../utils/cli_io.dart';
import '../enums.dart';
import '../games/games.dart';
import '../user.dart';
import '../viewmodel/app_viewmodel.dart';
import 'cli_game.dart';

/// RESUM GENERAL
/// Represento la vista CLI del **menú d’usuari**.
/// Des d’aquí permeto a l’usuari autenticat:
/// - Jugar a un joc (si té llicència activa),
/// - Llistar els jocs de la botiga,
/// - Comprar, llogar o provar un joc (creant llicències),
/// - Donar un joc a un amic (si la llicència ho permet),
/// - Gestionar amics (llistar i afegir),
/// - Tancar sessió (E) o tancar l’aplicació (T).
///
/// IMPORTANT:
/// - Els textos visibles per l’usuari són en català.
/// - Els comentaris són en primera persona.
/// - Faig servir readOption / readNonEmptyOrCommand perquè B/E/T funcionin com a comandes globals.
/// - En els switch de BuyGameResult cobreixo **tots** els casos (bought, gameNotFound, alreadyOwned, alreadyRented, trialActive).

class CliUser {
  /// Represento la pantalla del menú d’usuari (CLI).

  final CliGame _cliGame = CliGame();
  // Creo la vista de joc que reutilitzo quan l’usuari decideix jugar.

  bool run(AppViewModel app) {
    // Retorno:
    // - true si l’usuari vol tancar l’app
    // - false si l’usuari fa logout i torna al login
    while (true) {
      // Assumeixo que aquí sempre hi ha un usuari actiu.
      final activeUser = app.activeUser!;

      try {
        // Imprimeixo el menú principal de l’usuari.
        _printMenu(activeUser);

        // Llegeixo una opció del menú:
        // - B aquí NO és “back”: és una opció real (llistar jocs).
        // - E i T són comandes globals.
        final op = readOption(
          label: "Opció",
          validOptions: const ["J", "B", "C", "L", "P", "D", "A", "F"],
          allowBack: false,
          allowLogout: true,
          allowExit: true,
        );

        // Decideixo què fer segons l’opció.
        switch (op) {
          case "J":
          // Envio l’usuari a jugar.
            final exitApp = _playGame(app, activeUser);
            if (exitApp) return true;
            break;

          case "B":
          // Mostro els jocs disponibles a la botiga.
            _listGames(app);
            break;

          case "C":
          // Inicio el flux de compra.
            _buyGame(app, activeUser);
            break;

          case "L":
          // Inicio el flux de lloguer.
            _rentGame(app, activeUser);
            break;

          case "P":
          // Inicio el flux de prova.
            _trialGame(app, activeUser);
            break;

          case "D":
          // Inicio el flux de donar joc.
            _giveGame(app, activeUser);
            break;

          case "A":
          // Llisto amics.
            _listFriends(app, activeUser);
            break;

          case "F":
          // Afegeixo un amic.
            _addFriend(app, activeUser);
            break;
        }
      } on LogoutException {
        // Si l’usuari prem E en qualsevol punt d’aquesta vista, tanco sessió.
        app.logout();
        print("OK: sessió tancada.");
        return false;
      } on ExitAppException {
        // Si l’usuari prem T en qualsevol punt d’aquesta vista, indico que es tanqui l’app.
        return true;
      }
    }
  }

  // =========================================================
  // UI (PRINTS)
  // =========================================================

  void _printMenu(User activeUser) {
    // Imprimeixo el menú d’usuari amb format “caixa”.
    print("""
╔══════════════════════════════════════════════╗
║                 MENÚ USUARI                  ║
╚══════════════════════════════════════════════╝
Usuari: ${activeUser.nick}
-----------------------------------------------
[J] Jugar
[B] Llistar jocs de la botiga
[C] Comprar un joc
[L] Llogar un joc
[P] Provar un joc
[D] Donar un joc
[A] Llistar amics
[F] Afegir amic
[E] Logout (tancar sessió)
[T] Tancar aplicació
""");
  }

  // =========================================================
  // FRIENDS
  // =========================================================

  void _listFriends(AppViewModel app, User user) {
    // Recupero la llista d’amics de l’usuari.
    final friends = app.getFriendsOf(user);

    // Imprimeixo títol.
    print("\n--- LLISTA D’AMICS ---");

    // Mostro el resultat segons si hi ha amics o no.
    if (friends.isEmpty) {
      print("No tens cap amic afegit.");
    } else {
      for (final f in friends) {
        print("- ${f.nick} (${f.email})");
      }
    }

    // Espero que l’usuari torni enrere o surti.
    waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
  }

  void _addFriend(AppViewModel app, User user) {
    // Repeteixo fins que l’usuari afegeixi un amic o cancel·li.
    while (true) {
      // Demano l’email del nou amic.
      final input = readNonEmptyOrCommand(
        label: "Email del nou amic",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si fa B, surto.
      if (input == null) return;

      // Normalitzo l’email.
      final email = input.trim();

      // Valido format.
      if (!email.isValidEmail()) {
        print("ERROR: format d’email no vàlid.");
        continue;
      }

      // Intento afegir l’amic des del ViewModel.
      final result = app.addFriend(user, email);

      // Tracto el resultat.
      switch (result) {
        case AddFriendResult.added:
          print("OK: amic afegit correctament.");
          return;

        case AddFriendResult.alreadyFriend:
          print("ERROR: aquest usuari ja és amic teu.");
          break;

        case AddFriendResult.userNotFound:
          print("ERROR: aquest usuari no existeix.");
          break;

        case AddFriendResult.sameUser:
          print("ERROR: no et pots afegir a tu mateix.");
          break;
      }
    }
  }

  // =========================================================
  // GAMES LIST
  // =========================================================

  void _listGames(AppViewModel app) {
    // Demano al ViewModel la llista de jocs.
    final list = app.listGames();

    // Si no n’hi ha, ho dic i surto.
    if (list.isEmpty) {
      print("No hi ha jocs disponibles.");
      return;
    }

    // Imprimeixo la taula i faig pausa.
    print(_formatGamesTable(list));
    waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
  }

  // =========================================================
  // BUY GAME
  // =========================================================

  void _buyGame(AppViewModel app, User user) {
    // Carrego la botiga.
    final list = app.listGames();

    // Si no hi ha jocs, aviso i surto.
    if (list.isEmpty) {
      print("No hi ha jocs disponibles.");
      return;
    }

    // Imprimeixo taula.
    print(_formatGamesTable(list));

    // Repeteixo fins comprar o cancel·lar.
    while (true) {
      // Demano el codi del joc.
      final input = readNonEmptyOrCommand(
        label: "Codi del joc a comprar",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si fa B, surto.
      if (input == null) return;

      // Compro el joc via ViewModel.
      final code = input.trim();
      final result = app.buyGame(user: user, rawGameCode: code);

      // Tracto tots els casos de l’enum.
      switch (result) {
        case BuyGameResult.bought:
          final game = app.getGameByCode(code);
          if (game != null) {
            print("OK: has comprat '${game.name}' (codi: ${game.code}).");
          } else {
            print("OK: compra completada.");
          }
          waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
          return;

        case BuyGameResult.gameNotFound:
          print("ERROR: el codi no existeix.");
          break;

        case BuyGameResult.alreadyOwned:
          print("ERROR: ja tens aquest joc comprat.");
          break;

        case BuyGameResult.alreadyRented:
          print("ERROR: ja tens aquest joc llogat. No el pots comprar ara.");
          break;

        case BuyGameResult.trialActive:
          print("ERROR: tens una prova activa d’aquest joc. No el pots comprar ara.");
          break;
      }
    }
  }

  // =========================================================
  // RENT GAME
  // =========================================================

  void _rentGame(AppViewModel app, User user) {
    // Imprimeixo la botiga en format taula.
    print(_formatGamesTable(app.listGames()));

    // Repeteixo fins que llogui o cancel·li.
    while (true) {
      // Demano el codi del joc a llogar.
      final input = readNonEmptyOrCommand(
        label: "Codi del joc a llogar",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si fa B, surto.
      if (input == null) return;

      // Intento llogar via ViewModel.
      final result = app.rentGame(user: user, rawGameCode: input.trim());

      // Tracto tots els casos possibles.
      switch (result) {
        case BuyGameResult.bought:
        // Aquí “bought” significa “operació completada” (rent creada).
          print("OK: joc llogat correctament.");
          waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
          return;

        case BuyGameResult.gameNotFound:
          print("ERROR: el codi no existeix.");
          break;

        case BuyGameResult.alreadyOwned:
          print("ERROR: ja tens aquest joc comprat.");
          break;

        case BuyGameResult.alreadyRented:
          print("ERROR: ja tens aquest joc llogat.");
          break;

        case BuyGameResult.trialActive:
          print("ERROR: tens una prova activa.");
          break;
      }
    }
  }

  // =========================================================
  // TRIAL GAME
  // =========================================================

  void _trialGame(AppViewModel app, User user) {
    // Imprimeixo la botiga en format taula.
    print(_formatGamesTable(app.listGames()));

    // Repeteixo fins activar prova o cancel·lar.
    while (true) {
      // Demano el codi del joc a provar.
      final input = readNonEmptyOrCommand(
        label: "Codi del joc a provar",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si fa B, surto.
      if (input == null) return;

      // Intento activar prova via ViewModel.
      final result = app.trialGame(user: user, rawGameCode: input.trim());

      // Tracto tots els casos.
      switch (result) {
        case BuyGameResult.bought:
        // Aquí “bought” significa “operació completada” (trial creada).
          print("OK: prova activada (3 hores).");
          waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
          return;

        case BuyGameResult.gameNotFound:
          print("ERROR: el codi no existeix.");
          break;

        case BuyGameResult.alreadyOwned:
          print("ERROR: ja tens aquest joc.");
          break;

        case BuyGameResult.alreadyRented:
          print("ERROR: ja tens aquest joc llogat.");
          break;

        case BuyGameResult.trialActive:
          print("ERROR: ja tens una prova activa.");
          break;
      }
    }
  }

  // =========================================================
  // GIVE GAME
  // =========================================================

  void _giveGame(AppViewModel app, User user) {
    // Si l’usuari no té llicències, no puc donar res.
    if (user.ownedLicenses.isEmpty) {
      print("No tens jocs per donar.");
      waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
      return;
    }

    // Mostro els jocs que té l’usuari.
    print("\n--- JOCS QUE POTS DONAR ---");

    for (final id in user.ownedLicenses) {
      final lic = app.licenses[id];
      final game = lic == null ? null : app.getGameByCode(lic.gameCode);
      if (game != null) {
        print("- ${game.name} (${game.code})");
      }
    }

    // Repeteixo fins donar correctament o cancel·lar.
    while (true) {
      // Demano el codi del joc.
      final gameCode = readNonEmptyOrCommand(
        label: "Codi del joc",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );
      if (gameCode == null) return;

      // Demano l’email del receptor.
      final friend = readNonEmptyOrCommand(
        label: "Email de l’amic",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );
      if (friend == null) return;

      // Intento donar el joc via ViewModel.
      final ok = app.giveGame(
        fromUser: user,
        toEmail: friend.trim(),
        gameCode: gameCode.trim(),
      );

      // Si falla, aviso i torno a demanar.
      if (!ok) {
        print("ERROR: no s’ha pogut donar el joc (revisa amic/codi/permís).");
        continue;
      }

      // Si va bé, confirmo.
      print("OK: joc donat correctament.");
      waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
      return;
    }
  }

  // =========================================================
  // PLAY GAME
  // =========================================================

  bool _playGame(AppViewModel app, User user) {
    // Carrego jocs.
    final list = app.listGames();

    // Si no hi ha jocs, aviso i surto.
    if (list.isEmpty) {
      print("ERROR: no hi ha jocs disponibles.");
      waitForBackLogoutExit(label: "Prem ENTER o B per tornar");
      return false;
    }

    // Imprimeixo la taula de jocs.
    print(_formatGamesTable(list));

    // Repeteixo fins que l’usuari posi un codi vàlid o cancel·li.
    while (true) {
      final input = readNonEmptyOrCommand(
        label: "Codi del joc",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si fa B, torno al menú d’usuari.
      if (input == null) return false;

      // Busco el joc.
      final game = app.getGameByCode(input.trim());

      // Si no existeix, aviso i torno a demanar.
      if (game == null) {
        print("ERROR: codi incorrecte.");
        continue;
      }

      // Entro al menú del joc.
      return _cliGame.run(app, user, game);
    }
  }

  // =========================================================
  // TABLE FORMAT
  // =========================================================

  String _formatGamesTable(List<VideoGame> games) {
    // Calculo amplades per fer una taula alineada.
    final nameW = _maxLen(games.map((g) => g.name), min: 12, max: 28);
    final codeW = _maxLen(games.map((g) => g.code), min: 8, max: 14);

    // Construeixo la taula.
    final buffer = StringBuffer()
      ..writeln("\n--- JOCS DISPONIBLES ---")
      ..writeln("NOM".padRight(nameW) + " | CODI".padRight(codeW))
      ..writeln("-" * (nameW + codeW + 3));

    // Afegeixo cada fila del joc.
    for (final g in games) {
      buffer.writeln(
        g.name.padRight(nameW) + " | " + g.code.padRight(codeW),
      );
    }

    // Retorno el text final de la taula.
    return buffer.toString();
  }

  int _maxLen(Iterable<String> values, {required int min, required int max}) {
    // Calculo la llargada màxima (amb límits min i max) per alinear columnes.
    var m = min;
    for (final v in values) {
      if (v.length > m) m = v.length;
    }
    return m > max ? max : m;
  }
}
