// user.dart
//
// RESUM GENERAL
// Defineixo aquí la classe User, que representa un usuari del sistema.
// Aquest usuari és el nucli de l’aplicació, ja que:
// - s’identifica amb un email únic,
// - té un nick visible,
// - disposa d’una contrasenya privada,
// - pot tenir amics,
// - i pot posseir llicències de jocs.
//
// Aquesta classe és deliberadament senzilla: només guarda estat
// i ofereix una funció bàsica de validació de contrasenya.

class User {
  // =========================================================
  // ATRIBUTS PRINCIPALS
  // =========================================================

  // Guardo l’email de l’usuari com a identificador únic.
  // No es pot modificar un cop creat.
  final String email;

  // Guardo el nick visible de l’usuari.
  // Aquest camp és editable.
  String nick;

  // Guardo la contrasenya en un camp privat.
  // Només aquesta classe pot accedir-hi directament.
  final String _password;

  // Guardo la data de creació de l’usuari.
  // Si no s’indica, s’inicialitza amb la data actual.
  final DateTime createdAt;

  // =========================================================
  // RELACIONS
  // =========================================================

  // Guardo els emails dels amics de l’usuari.
  // Faig servir un Set per evitar duplicats.
  final Set<String> friends;

  // Guardo els IDs de les llicències que posseeix l’usuari.
  // També faig servir un Set per evitar duplicats.
  final Set<String> ownedLicenses;

  // =========================================================
  // CONSTRUCTOR
  // =========================================================

  User({
    required this.email,
    required String password,
    required this.nick,
    DateTime? createdAt,
    Set<String>? friends,
    Set<String>? ownedLicenses,
  })  :
  // Assigno la contrasenya al camp privat.
        _password = password,

  // Si no s’indica data de creació, uso DateTime.now().
        createdAt = createdAt ?? DateTime.now(),

  // Si no es passen amics, inicialitzo un Set buit.
        friends = friends ?? <String>{},

  // Si no es passen llicències, inicialitzo un Set buit.
        ownedLicenses = ownedLicenses ?? <String>{};

  // =========================================================
  // SEGURETAT
  // =========================================================

  /// Comprovo si la contrasenya introduïda coincideix
  /// amb la contrasenya guardada.
  ///
  /// Retorno true si és correcta, false en cas contrari.
  bool checkPassword(String input) {
    return _password == input;
  }
}
