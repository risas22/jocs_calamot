import 'package:jocs_calamot/utils/string_extensions.dart';
// Yo importo la extensión para validar emails.

import '../../utils/cli_io.dart';
// Yo importo los helpers de consola (readLineOrEmpty y readNonEmptyOrCommand).

import '../viewmodel/app_viewmodel.dart';
// Yo importo el ViewModel para registrar y hacer login.

class CliLogin {
  // Yo represento la Vista 1: login/registro.

  bool run(AppViewModel vm) {
    // Yo devuelvo true si el usuario decide cerrar la app.
    // Yo devuelvo false si el usuario hace login correctamente.

    while (true) {
      // Yo repito el menú hasta que el usuario salga o haga login.

      print("""
=== LOGIN / REGISTRO ===
[I] Log In
[R] Registrar-se
[T] Tancar App
""");
      // Yo muestro el menú de login/registro.

      final op = readLineOrEmpty("ESCOJA UNA OPCIÓN: ").toUpperCase();
      // Yo leo la opción y la normalizo.

      if (op == "T") {
        // Si el usuario elige salir...

        return true;
        // Yo indico que la app debe cerrarse.
      }

      if (op == "R") {
        // Si el usuario elige registrar...

        _registerFlow(vm);
        // Yo ejecuto el flujo de registro.

        continue;
        // Yo vuelvo al menú.
      }

      if (op == "I") {
        // Si el usuario elige login...

        final ok = _loginFlow(vm);
        // Yo intento hacer login.

        if (ok) {
          // Si el login es correcto...

          return false;
          // Yo indico que pasamos al menú de usuario.
        }

        continue;
        // Si falla, yo vuelvo al menú.
      }

      print("ERROR: opción no válida.");
      // Yo muestro error si la opción no existe.
    }
  }

  void _registerFlow(AppViewModel vm) {
    // Yo implemento el flujo de registro con volver (B) y salir (S).

    print("""
=== REGISTRAR USUARIO ===
(Escriba B para volver atrás | S para salir)
""");

    try {
      // Yo envuelvo el registro por si el usuario decide salir con S.

      final email = _askEmailForRegister(vm);
      // Yo pido el email (puede devolver null si el usuario vuelve atrás).

      if (email == null) return;
      // Si vuelve atrás, yo salgo del registro.

      final password = _askPasswordForRegister();
      // Yo pido la contraseña.

      if (password == null) return;
      // Si vuelve atrás, yo salgo del registro.

      final nick = _askNickForRegister();
      // Yo pido el nick (ESTO ES LO QUE TE ESTABA FALTANDO / MAL LLAMADO).

      if (nick == null) return;
      // Si vuelve atrás, yo salgo del registro.

      final ok = vm.register(email, password, nick);
      // Yo intento registrar al usuario en el ViewModel.

      if (!ok) {
        // Si el registro falla...

        print("ERROR: este email ya está registrado.");
        // Yo informo del error.

        return;
      }

      print("OK: usuario registrado correctamente.");
      // Yo confirmo que el registro ha terminado bien.
    } on ExitAppException {
      // Si el usuario decide salir...

      rethrow;
      // Yo propago la excepción al main para cerrar la app.
    }
  }

  bool _loginFlow(AppViewModel vm) {
    // Yo implemento el flujo de login con volver (B) y salir (S).

    print("""
=== INICIAR SESIÓN ===
(Escriba B para volver atrás | S para salir)
""");

    if (vm.users.isEmpty) {
      // Si no hay usuarios...

      print("ERROR: no hay usuarios registrados.");
      // Yo informo.

      return false;
      // Yo vuelvo al menú.
    }

    try {
      // Yo envuelvo el login por si el usuario decide salir con S.

      final email = _askEmailForLogin(vm);
      // Yo pido el email (puede devolver null si el usuario vuelve atrás).

      if (email == null) return false;
      // Si vuelve atrás, yo vuelvo al menú.

      final password = _askPasswordForLogin();
      // Yo pido la contraseña.

      if (password == null) return false;
      // Si vuelve atrás, yo vuelvo al menú.

      final ok = vm.login(email, password);
      // Yo intento autenticar al usuario.

      if (!ok) {
        // Si falla...

        print("ERROR: credenciales incorrectas.");
        // Yo informo.

        return false;
      }

      print("OK: login correcto. Bienvenido/a ${vm.activeUser!.nick}!");
      // Yo doy la bienvenida.

      return true;
      // Yo confirmo que el login ha sido correcto.
    } on ExitAppException {
      // Si el usuario decide salir...

      rethrow;
      // Yo propago la excepción al main para cerrar la app.
    }
  }

  String? _askEmailForRegister(AppViewModel vm) {
    // Yo pido un email para registro.

    while (true) {
      final email = readNonEmptyOrCommand("Email");
      // Yo leo el email o un comando.

      if (email == null) return null;
      // Si vuelve atrás, yo devuelvo null.

      if (!email.isValidEmail()) {
        // Si el formato es incorrecto...

        print("ERROR: formato de email inválido.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      if (vm.existsUser(email)) {
        // Si ya existe...

        print("ERROR: este email ya está registrado.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      return email;
      // Si llega aquí, el email es válido y no existe.
    }
  }

  String? _askEmailForLogin(AppViewModel vm) {
    // Yo pido un email para login.

    while (true) {
      final email = readNonEmptyOrCommand("Email");
      // Yo leo el email o un comando.

      if (email == null) return null;
      // Si vuelve atrás, yo devuelvo null.

      if (!email.isValidEmail()) {
        // Si el formato es incorrecto...

        print("ERROR: formato de email inválido.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      if (!vm.existsUser(email)) {
        // Si no existe...

        print("ERROR: el usuario no existe.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      return email;
      // Si llega aquí, el email existe y es válido.
    }
  }

  String? _askPasswordForRegister() {
    // Yo pido una contraseña para registro.

    while (true) {
      final pass = readNonEmptyOrCommand("Contraseña (mínimo 4)");
      // Yo leo la contraseña o un comando.

      if (pass == null) return null;
      // Si vuelve atrás, yo devuelvo null.

      if (pass.length < 4) {
        // Si es demasiado corta...

        print("ERROR: la contraseña debe tener mínimo 4 caracteres.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      return pass;
      // Si llega aquí, la contraseña es válida.
    }
  }

  String? _askPasswordForLogin() {
    // Yo pido contraseña para login.

    while (true) {
      final pass = readNonEmptyOrCommand("Contraseña");
      // Yo leo la contraseña o un comando.

      if (pass == null) return null;
      // Si vuelve atrás, yo devuelvo null.

      return pass;
      // Yo devuelvo la contraseña (para login no valido longitud).
    }
  }

  String? _askNickForRegister() {
    // Yo pido el nick para el registro.

    while (true) {
      final nick = readNonEmptyOrCommand("Nick (mínimo 5)");
      // Yo leo el nick o un comando.

      if (nick == null) return null;
      // Si vuelve atrás, yo devuelvo null.

      if (nick.length <= 4) {
        // Si es demasiado corto...

        print("ERROR: el nick debe tener más de 4 caracteres.");
        // Yo informo.

        continue;
        // Yo vuelvo a pedir.
      }

      return nick;
      // Si llega aquí, el nick es válido.
    }
  }
}
