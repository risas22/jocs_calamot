import '../games/games.dart';
import '../user.dart';


class AppViewModel {
  // Yo creo el ViewModel: el “núcleo” de la app, sin prints.

  final Map<String, User> users = {};
  // Yo guardo usuarios en memoria.

  final Map<String, VideoGame> games = {};
  // Yo guardo el catálogo de juegos por código.

  User? activeUser;
  // Yo guardo el usuario autenticado.

  AppViewModel() {
    // Yo inicializo el catálogo y algunos usuarios de prueba.

    _seedGames();
    _seedUsers();
  }


  void _seedGames() {
    // Yo creo juegos de prueba.

    games["mario"] = PointsGame(
      name: "Super Mario Bross",
      code: "mario",
      style: "plataformes",
      buyPrice: 49.99,
      rentPrice: 4.99,
    );

    games["run"] = SpeedRunGame(
      name: "Speed Temple",
      code: "run",
      style: "simulacio",
      buyPrice: 19.99,
      rentPrice: 2.99,
    );

    games["arena"] = WinLoseGame(
      name: "Arena Duel",
      code: "arena",
      style: "cartes",
      buyPrice: 29.99,
      rentPrice: 3.99,
    );

    games["coop"] = CoopPointsGame(
      name: "Calamot Raiders Coop",
      code: "coop",
      style: "shooter",
      buyPrice: 59.99,
      rentPrice: 6.99,
    );
  }

  bool existsUser(String email) {
    // Yo compruebo si un usuario existe.

    return users.containsKey(email);
  }

  bool register(String email, String password, String nick) {
    // Yo registro un usuario si no existe.

    if (users.containsKey(email)) return false;
    users[email] = User(email: email, password: password, nick: nick);
    return true;
  }

  bool login(String email, String password) {
    // Yo hago login si el usuario existe y la contraseña coincide.

    final u = users[email];
    if (u == null) return false;
    if (!u.checkPassword(password)) return false;

    activeUser = u;
    return true;
  }

  void logout() {
    // Yo cierro sesión.

    activeUser = null;
  }

  List<VideoGame> listGames() {
    // Yo devuelvo todos los juegos.

    return games.values.toList();
  }

  VideoGame? getGameByCode(String code) {
    // Yo busco un juego por código.

    return games[code];
  }
}
