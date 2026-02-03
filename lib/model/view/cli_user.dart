import '../../utils/cli_io.dart';
import '../user.dart';
import '../viewmodel/app_viewmodel.dart';
import 'cli_game.dart';

class CliUser {
  // Yo represento la Vista 2.

  final CliGame _cliGame = CliGame();
  // Yo creo la vista de juego.

  bool run(AppViewModel vm) {
    // Yo devuelvo true si el usuario decide cerrar app.
    // Yo devuelvo false si hace logout.

    final activeUser = vm.activeUser!;
    // Yo asumo que hay usuario activo.

    while (true) {
      print("""
=== MENU USUARIO (${activeUser.nick}) ===
[J] Jugar
[B] Listar juegos de la tienda
[C] Comprar un juego
[L] Alquilar un juego
[P] Probar un juego
[D] Dar un juego
[A] Listar amigos
[F] Hacer nuevo amigo
[E] Volver atrás (Logout)
[T] Cerrar app
ESCOJA UNA OPCIÓN:
""");

      final op = readLineOrEmpty("Opción: ").toUpperCase();

      switch (op) {
        case "T":
          return true;

        case "E":
          vm.logout();
          print("OK: has cerrado sesión.");
          return false;

        case "A":
          _showFriends(activeUser);
          break;

        case "F":
          _addFriend(vm, activeUser);
          break;

        case "B":
          _listGames(vm);
          break;

        case "J":
          final exitApp = _playGame(vm, activeUser);
          if (exitApp) return true;
          break;

        case "C":
          print("Opción COMPRAR (pendiente: licencias).");
          break;

        case "L":
          print("Opción ALQUILAR (pendiente: licencias).");
          break;

        case "P":
          print("Opción PROBAR (pendiente: licencias).");
          break;

        case "D":
          print("Opción DAR JUEGO (pendiente: licencias).");
          break;

        default:
          print("ERROR: opción no válida.");
      }
    }
  }

  void _showFriends(User user) {
    final friends = user.friends.toList()..sort();

    if (friends.isEmpty) {
      print("No tienes amigos añadidos.");
      return;
    }

    print("\n--- AMIGOS ---");
    for (final f in friends) {
      print("- $f");
    }
  }

  void _addFriend(AppViewModel vm, User user) {
    final email = readLineOrEmpty("Email del nuevo amigo: ").trim();

    if (email.isEmpty) {
      print("OK: no se ha añadido ningún amigo.");
      return;
    }

    if (email == user.email) {
      print("OK: no puedes añadirte a ti mismo.");
      return;
    }

    if (!vm.existsUser(email)) {
      print("OK: si el usuario existía, se ha añadido como amigo.");
      return;
    }

    user.friends.add(email);
    print("OK: amigo añadido correctamente.");
  }

  void _listGames(AppViewModel vm) {
    print("\n--- JUEGOS DISPONIBLES ---");
    for (final g in vm.listGames()) {
      print("${g.name} | código=${g.code} | estilo=${g.style} | compra=${g.buyPrice}€ | alquiler=${g.rentPrice}€");
    }
  }

  bool _playGame(AppViewModel vm, User user) {
    print("\n--- JUEGOS DISPONIBLES ---");
    for (final g in vm.listGames()) {
      print("- ${g.name} (código: ${g.code})");
    }

    final code = readLineOrEmpty("Introduzca el código del juego: ").trim();
    if (code.isEmpty) {
      print("ERROR: el código no puede estar vacío.");
      return false;
    }

    final game = vm.getGameByCode(code);
    if (game == null) {
      print("ERROR: el código no existe.");
      return false;
    }

    final exitApp = _cliGame.run(vm, user, game);
    return exitApp;
  }
}
