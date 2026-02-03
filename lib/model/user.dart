// Yo creo el modelo User, que representa un usuario de la app.

class User {
  // Yo defino los campos del usuario.

  final String email;
  // Yo guardo el email como identificador único.

  final String nick;
  // Yo guardo el nick visible.

  final String _password;
  // Yo guardo la contraseña en un campo privado (simple, en memoria).

  final Set<String> friends = {};
  // Yo guardo la lista de amigos como emails (sin duplicados).

  User({
    required this.email,
    required String password,
    required this.nick,
  }) : _password = password;
  // Yo construyo el usuario y guardo la contraseña en _password.

  bool checkPassword(String input) {
    // Yo comparo la contraseña introducida con la guardada.

    return _password == input;
    // Yo devuelvo true si coincide.
  }
}
