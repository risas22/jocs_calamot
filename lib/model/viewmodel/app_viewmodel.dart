import '../enums.dart';
import '../games/games.dart';
import '../games/license_type.dart';
import '../license.dart';
import '../user.dart';

/// RESUM GENERAL
/// Sóc el **cervell** de l’aplicació (ViewModel).
/// Aquí guardo totes les dades en memòria (usuaris, jocs i llicències) i ofereixo
/// mètodes perquè les vistes CLI puguin:
/// - Registrar i autenticar usuaris (login/logout),
/// - Llistar jocs i obtenir-los pel seu codi,
/// - Gestionar amics (llistar i afegir),
/// - Crear llicències de compra / lloguer / prova (buyGame, rentGame, trialGame),
/// - Donar jocs (només llicències de compra amb transferències),
/// - Validar si un usuari pot jugar i consumir hores si és una prova.
///
/// IMPORTANT:
/// - Normalitzo codis i emails amb trim() i toUpperCase() per evitar errors.
/// - Retorno BuyGameResult perquè la CLI pugui mostrar errors exactes.
/// - Tot està pensat perquè els switch siguin **exhaustius** i no donin errors de compilació.

class AppViewModel {
  /// Guardo els usuaris per email.
  final Map<String, User> users = {};

  /// Guardo els jocs per codi (en majúscules).
  final Map<String, VideoGame> games = {};

  /// Guardo totes les llicències per ID.
  final Map<String, License> licenses = {};

  /// Guardo l’usuari autenticat actual (o null si no hi ha sessió).
  User? activeUser;

  AppViewModel() {
    // Quan neixo, carrego dades inicials per poder provar l’app sense BD.
    _seedGames();
    _seedUsers();
  }

  void _seedUsers() {
    // Creo dos usuaris de prova.
    users["a@gmail.com"] =
        User(email: "a@gmail.com", password: "1234", nick: "Aaaaa");
    users["b@gmail.com"] =
        User(email: "b@gmail.com", password: "1234", nick: "Bbbbb");
  }

  void _seedGames() {
    // Creo uns quants jocs de prova (codis únics).
    games["PLAT-MARIO"] = PointsGame(
      name: "Super Mario Bros",
      code: "PLAT-MARIO",
      style: GameStyle.plataformes,
      buyPrice: 49.99,
      rentPrice: 4.99,
    );

    games["SIM-SPEED"] = SpeedRunGame(
      name: "Speed Temple",
      code: "SIM-SPEED",
      style: GameStyle.simulacio,
      buyPrice: 19.99,
      rentPrice: 2.99,
    );

    games["CARD-ARENA"] = WinLoseGame(
      name: "Arena Duel",
      code: "CARD-ARENA",
      style: GameStyle.cartes,
      buyPrice: 29.99,
      rentPrice: 3.99,
    );

    games["SHOOT-RAIDERS"] = CoopPointsGame(
      name: "Calamot Raiders Coop",
      code: "SHOOT-RAIDERS",
      style: GameStyle.shooter,
      buyPrice: 59.99,
      rentPrice: 6.99,
    );
  }

  // =========================================================
  // AUTH
  // =========================================================

  bool existsUser(String email) {
    // Comprovo si existeix un usuari, normalitzant l’email.
    return users.containsKey(email.trim());
  }

  bool register(String email, String password, String nick) {
    // Registro un usuari nou si l’email encara no existeix.
    final e = email.trim();

    // Si ja existeix, retorno false.
    if (users.containsKey(e)) return false;

    // Si no existeix, el creo i retorno true.
    users[e] = User(email: e, password: password, nick: nick);
    return true;
  }

  bool login(String email, String password) {
    // Intento autenticar un usuari.
    final e = email.trim();

    // Busco l’usuari.
    final u = users[e];
    if (u == null) return false;

    // Comprovo la contrasenya.
    if (!u.checkPassword(password)) return false;

    // Si tot va bé, assigno la sessió.
    activeUser = u;
    return true;
  }

  void logout() {
    // Tanco la sessió actual.
    activeUser = null;
  }

  // =========================================================
  // GAMES
  // =========================================================

  List<VideoGame> listGames() {
    // Retorno tots els jocs.
    return games.values.toList();
  }

  VideoGame? getGameByCode(String rawCode) {
    // Retorno un joc pel seu codi, normalitzant-lo.
    final code = _normalizeGameCode(rawCode);
    return games[code];
  }

  String _normalizeGameCode(String raw) {
    // Normalitzo codis: trec espais i poso en majúscules.
    return raw.trim().toUpperCase();
  }

  // =========================================================
  // FRIENDS
  // =========================================================

  List<User> getFriendsOf(User user) {
    // Retorno els amics que existeixen realment a la llista d’usuaris.
    return user.friends
        .where((email) => users.containsKey(email))
        .map((email) => users[email]!)
        .toList();
  }

  AddFriendResult addFriend(User user, String friendEmail) {
    // Intento afegir un amic a un usuari.
    final email = friendEmail.trim();

    // Evito que l’usuari s’afegeixi a si mateix.
    if (email == user.email) return AddFriendResult.sameUser;

    // Verifico que el receptor existeix.
    if (!users.containsKey(email)) return AddFriendResult.userNotFound;

    // Evito duplicats.
    if (user.friends.contains(email)) return AddFriendResult.alreadyFriend;

    // Si tot és correcte, l’afegeixo i retorno “added”.
    user.friends.add(email);
    return AddFriendResult.added;
  }

  // =========================================================
  // LICENSE HELPERS
  // =========================================================

  String _nextLicenseId() {
    // Genero un ID incremental simple per a llicències.
    final n = licenses.length + 1;
    return "LIC-${n.toString().padLeft(6, '0')}";
  }

  License? _findUserLicenseForGame(User user, String gameCode) {
    // Busco si l’usuari té alguna llicència associada a un joc concret.
    for (final licId in user.ownedLicenses) {
      final lic = licenses[licId];
      if (lic != null && lic.gameCode == gameCode) {
        return lic;
      }
    }
    return null;
  }

  bool _hasBuyLicense(User user, String gameCode) {
    // Comprovo si l’usuari ja té una llicència de compra.
    final lic = _findUserLicenseForGame(user, gameCode);
    return lic != null && lic.type == LicenseType.buy;
  }

  bool _hasRentLicense(User user, String gameCode) {
    // Comprovo si l’usuari ja té una llicència de lloguer.
    final lic = _findUserLicenseForGame(user, gameCode);
    return lic != null && lic.type == LicenseType.rent;
  }

  bool _hasActiveTrial(User user, String gameCode) {
    // Comprovo si l’usuari té una prova activa (trial i encara amb hores).
    final lic = _findUserLicenseForGame(user, gameCode);
    return lic != null && lic.type == LicenseType.trial && lic.isActive;
  }

  // =========================================================
  // BUY / RENT / TRIAL
  // =========================================================

  BuyGameResult buyGame({
    required User user,
    required String rawGameCode,
  }) {
    // Compro un joc (creant una llicència de tipus buy).
    final code = _normalizeGameCode(rawGameCode);

    // Verifico que el joc existeix.
    final game = games[code];
    if (game == null) return BuyGameResult.gameNotFound;

    // Bloquejo si ja està comprat / llogat / provant.
    if (_hasBuyLicense(user, code)) return BuyGameResult.alreadyOwned;
    if (_hasRentLicense(user, code)) return BuyGameResult.alreadyRented;
    if (_hasActiveTrial(user, code)) return BuyGameResult.trialActive;

    // Genero un ID i creo la llicència de compra.
    final id = _nextLicenseId();
    final license = License.buy(
      id: id,
      gameCode: code,
      ownerEmail: user.email,
    );

    // Guardo la llicència i la relaciono amb l’usuari.
    licenses[id] = license;
    user.ownedLicenses.add(id);

    // Retorno èxit.
    return BuyGameResult.bought;
  }

  BuyGameResult rentGame({
    required User user,
    required String rawGameCode,
  }) {
    // Llogo un joc (creant una llicència de tipus rent).
    final code = _normalizeGameCode(rawGameCode);

    // Verifico que el joc existeix.
    final game = games[code];
    if (game == null) return BuyGameResult.gameNotFound;

    // Bloquejo si ja està comprat / llogat / provant.
    if (_hasBuyLicense(user, code)) return BuyGameResult.alreadyOwned;
    if (_hasRentLicense(user, code)) return BuyGameResult.alreadyRented;
    if (_hasActiveTrial(user, code)) return BuyGameResult.trialActive;

    // Genero un ID i creo la llicència de lloguer.
    final id = _nextLicenseId();
    final license = License.rent(
      id: id,
      gameCode: code,
      ownerEmail: user.email,
    );

    // Guardo la llicència i la relaciono amb l’usuari.
    licenses[id] = license;
    user.ownedLicenses.add(id);

    // Retorno èxit (reutilitzo bought com “operació OK”).
    return BuyGameResult.bought;
  }

  BuyGameResult trialGame({
    required User user,
    required String rawGameCode,
  }) {
    // Activo una prova (creant una llicència de tipus trial amb 3 hores).
    final code = _normalizeGameCode(rawGameCode);

    // Verifico que el joc existeix.
    final game = games[code];
    if (game == null) return BuyGameResult.gameNotFound;

    // Bloquejo si ja està comprat / llogat / provant.
    if (_hasBuyLicense(user, code)) return BuyGameResult.alreadyOwned;
    if (_hasRentLicense(user, code)) return BuyGameResult.alreadyRented;
    if (_hasActiveTrial(user, code)) return BuyGameResult.trialActive;

    // Genero un ID i creo la llicència de prova.
    final id = _nextLicenseId();
    final license = License.trial(
      id: id,
      gameCode: code,
      ownerEmail: user.email,
    );

    // Guardo la llicència i la relaciono amb l’usuari.
    licenses[id] = license;
    user.ownedLicenses.add(id);

    // Retorno èxit (reutilitzo bought com “operació OK”).
    return BuyGameResult.bought;
  }

  // =========================================================
  // GIVE GAME  (only if canGift)
  // =========================================================

  bool giveGame({
    required User fromUser,
    required String toEmail,
    required String gameCode,
  }) {
    // Intento transferir una llicència de compra a un amic.
    final to = toEmail.trim();
    final code = _normalizeGameCode(gameCode);

    // Exigeixo que el receptor existeixi.
    if (!users.containsKey(to)) return false;

    // Exigeixo que el receptor sigui amic.
    if (!fromUser.friends.contains(to)) return false;

    // Busco una llicència de compra amb transferències disponibles.
    License? license;

    for (final licId in fromUser.ownedLicenses) {
      final lic = licenses[licId];
      if (lic == null) continue;

      if (lic.gameCode == code &&
          lic.type == LicenseType.buy &&
          lic.canGift) {
        license = lic;
        break;
      }
    }

    // Si no en trobo, fallo.
    if (license == null) return false;

    // Aplico la donació (resto transferències) i canvio propietari.
    license.applyGift();
    license.ownerEmail = to;

    // Moc l’ID de la llicència d’un usuari a l’altre.
    fromUser.ownedLicenses.remove(license.id);
    users[to]!.ownedLicenses.add(license.id);

    return true;
  }

  // =========================================================
  // PLAY HELPERS
  // =========================================================

  bool canPlay(User user, String rawGameCode) {
    // Comprovo si l’usuari pot jugar: necessita llicència i ha d’estar activa.
    final code = _normalizeGameCode(rawGameCode);
    final lic = _findUserLicenseForGame(user, code);
    if (lic == null) return false;
    return lic.isActive;
  }

  void consumeOneHourIfTrial(User user, String rawGameCode) {
    // Consumeixo 1 hora quan l’usuari surt del joc.
    // Si és buy o rent no passa res (hores infinites).
    final code = _normalizeGameCode(rawGameCode);
    final lic = _findUserLicenseForGame(user, code);
    if (lic == null) return;
    lic.closeGameAndConsumeOneHour();
  }
}
