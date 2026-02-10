import 'package:jocs_calamot/utils/string_extensions.dart';

import '../../utils/cli_io.dart';
import '../viewmodel/app_viewmodel.dart';

/// RESUM GENERAL
/// Represento la vista CLI del **Login / Registre**.
/// Des d’aquí jo permeto:
/// - Iniciar sessió amb email + contrasenya,
/// - Registrar un usuari nou (email + contrasenya + nick),
/// - Cancel·lar l’operació (E) en qualsevol moment,
/// - Tornar enrere (B) quan estic demanant dades,
/// - Tancar l’aplicació (T).
///
/// IMPORTANT:
/// - Aquí **encara no hi ha sessió real** fins que el login és correcte.
/// - Si l’usuari fa “E” després d’haver fet login correcte (a la pausa),
///   faig logout manualment per no deixar la sessió oberta.


class CliLogin {
  /// Represento la vista CLI del Login/Registre.

  bool run(AppViewModel app) {
    // Mantinc el menú actiu fins que l’usuari entri correctament o tanqui l’app.
    while (true) {
      try {
        // Mostro el menú principal de login/registre.
        _printMenu();

        // Llegeixo una opció del menú:
        // - Només accepto I o R com a opcions reals.
        // - E i T són comandes globals (LogoutException / ExitAppException).
        final op = readOption(
          label: "Opció",
          validOptions: const ["I", "R"],
          allowBack: false,
          allowLogout: true, // E -> LogoutException (aquí ho interpreto com “cancel·lar”)
          allowExit: true,   // T -> ExitAppException
        );

        // Executo l’acció segons l’opció escollida.
        switch (op) {
          case "R":
          // Inicio el flux de registre.
            _registerFlow(app);
            break;

          case "I":
          // Inicio el flux de login.
            final ok = _loginFlow(app);

            // Si ok és true, el caller ha d’anar al menú d’usuari (per això retorno false).
            if (ok) return false;
            break;
        }
      } on LogoutException {
        // Aquí E significa “cancel·lar” perquè no hi ha una sessió real a tancar.
        print("OK: operació cancel·lada.");
      } on ExitAppException {
        // Si l’usuari prem T, indico al caller que tanqui l’aplicació.
        return true;
      }
    }
  }

  void _printMenu() {
    // Imprimeixo el menú principal de login/registre.
    print("""
╔══════════════════════════════════════════════╗
║               MENÚ LOGIN / REGISTRE          ║
╚══════════════════════════════════════════════╝
[I] Iniciar sessió
[R] Registrar-se
[E] Cancel·lar (logout)
[T] Tancar aplicació
""");
  }

  void _registerFlow(AppViewModel app) {
    // Gestiono el registre d’un usuari nou.

    print("\n--- REGISTRAR USUARI ---");
    print("(B per tornar | E per cancel·lar | T per tancar l’app)");

    // Repeteixo fins que registri correctament o l’usuari cancel·li.
    while (true) {
      try {
        // Demano l’email.
        final email = _askRegisterEmail(app);
        // Si l’usuari fa B, surto del registre.
        if (email == null) return;

        // Demano la contrasenya.
        final password = _askRegisterPassword();
        // Si l’usuari fa B, surto del registre.
        if (password == null) return;

        // Demano el nick.
        final nick = _askRegisterNick();
        // Si l’usuari fa B, surto del registre.
        if (nick == null) return;

        // Intento registrar l’usuari al ViewModel.
        final ok = app.register(email, password, nick);

        // Si no és ok és perquè l’email ja existia.
        if (!ok) {
          print("ERROR: aquest email ja està registrat.");
          continue;
        }

        // Si tot va bé, confirmo el registre.
        print("OK: usuari registrat correctament.");

        // Faig una pausa per deixar que l’usuari llegeixi el missatge.
        _pauseInLogin(app, label: "Prem ENTER o B per tornar");
        return;
      } on LogoutException {
        // Si prem E en mig del registre, ho interpreto com cancel·lació.
        print("OK: registre cancel·lat.");
        return;
      } on ExitAppException {
        // Si prem T, rellanço perquè el caller tanqui l’app.
        rethrow;
      }
    }
  }

  bool _loginFlow(AppViewModel app) {
    // Gestiono l’inici de sessió.

    print("\n--- INICIAR SESSIÓ ---");
    print("(B per tornar | E per cancel·lar | T per tancar l’app)");

    // Si no hi ha usuaris, aviso i retorno false.
    if (app.users.isEmpty) {
      print("ERROR: encara no hi ha usuaris registrats.");
      _pauseInLogin(app, label: "Prem ENTER o B per tornar");
      return false;
    }

    // Repeteixo fins que el login sigui correcte o l’usuari cancel·li.
    while (true) {
      try {
        // Demano email vàlid existent.
        final email = _askLoginEmail(app);
        if (email == null) return false;

        // Demano la contrasenya.
        final password = _askLoginPassword();
        if (password == null) return false;

        // Intento fer login.
        final ok = app.login(email, password);

        // Si falla, aviso i torno a demanar.
        if (!ok) {
          print("ERROR: credencials incorrectes.");
          continue;
        }

        // Si va bé, mostro benvinguda.
        print("OK: sessió iniciada. Benvingut/da ${app.activeUser!.nick}!");

        // Ara faig una pausa “segura”.
        // Si aquí l’usuari prem E, faig logout per no deixar la sessió oberta.
        try {
          _pauseInLogin(app, label: "Prem ENTER o B per continuar");
        } on LogoutException {
          app.logout();
          print("OK: sessió tancada.");
          return false;
        }

        // Si no ha cancel·lat, retorno true (caller anirà al menú d’usuari).
        return true;
      } on LogoutException {
        // Si prem E dins del flux de login, ho considero cancel·lació.
        print("OK: inici de sessió cancel·lat.");
        return false;
      } on ExitAppException {
        // Si prem T, rellanço perquè el caller tanqui l’app.
        rethrow;
      }
    }
  }

  // =========================================================
  // INPUTS
  // =========================================================

  String? _askRegisterEmail(AppViewModel app) {
    // Demano un email vàlid que no estigui registrat.
    while (true) {
      final email = readNonEmptyOrCommand(
        label: "Email",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari fa B, retorno null.
      if (email == null) return null;

      // Valido el format d’email.
      if (!email.isValidEmail()) {
        print("ERROR: format d’email no vàlid.");
        continue;
      }

      // Comprovo que no existeixi.
      if (app.existsUser(email)) {
        print("ERROR: aquest email ja està registrat.");
        continue;
      }

      // Si tot ok, retorno l’email net.
      return email.trim();
    }
  }

  String? _askLoginEmail(AppViewModel app) {
    // Demano un email vàlid que existeixi al sistema.
    while (true) {
      final email = readNonEmptyOrCommand(
        label: "Email",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari fa B, retorno null.
      if (email == null) return null;

      // Valido el format d’email.
      if (!email.isValidEmail()) {
        print("ERROR: format d’email no vàlid.");
        continue;
      }

      // Comprovo que l’usuari existeixi.
      if (!app.existsUser(email)) {
        print("ERROR: aquest usuari no existeix.");
        continue;
      }

      // Si tot ok, retorno l’email net.
      return email.trim();
    }
  }

  String? _askRegisterPassword() {
    // Demano una contrasenya amb mínim 4 caràcters.
    while (true) {
      final pass = readNonEmptyOrCommand(
        label: "Contrasenya (mínim 4)",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari fa B, retorno null.
      if (pass == null) return null;

      // Valido longitud mínima.
      if (pass.trim().length < 4) {
        print("ERROR: la contrasenya ha de tenir mínim 4 caràcters.");
        continue;
      }

      // Si tot ok, retorno la contrasenya neta.
      return pass.trim();
    }
  }

  String? _askLoginPassword() {
    // Demano la contrasenya (sense validació extra).
    final pass = readNonEmptyOrCommand(
      label: "Contrasenya",
      allowBack: true,
      allowLogout: true,
      allowExit: true,
    );

    // Si l’usuari fa B, retorno null.
    if (pass == null) return null;

    // Retorno la contrasenya neta.
    return pass.trim();
  }

  String? _askRegisterNick() {
    // Demano un nick amb mínim 5 caràcters.
    while (true) {
      final nick = readNonEmptyOrCommand(
        label: "Nick (mínim 5)",
        allowBack: true,
        allowLogout: true,
        allowExit: true,
      );

      // Si l’usuari fa B, retorno null.
      if (nick == null) return null;

      // Valido longitud mínima.
      if (nick.trim().length < 5) {
        print("ERROR: el nick ha de tenir mínim 5 caràcters.");
        continue;
      }

      // Si tot ok, retorno el nick net.
      return nick.trim();
    }
  }

  // =========================================================
  // PAUSE
  // =========================================================

  void _pauseInLogin(AppViewModel app, {required String label}) {
    // Faig una pausa com waitForBackLogoutExit, però local a la pantalla de login.
    // Així puc controlar el comportament (per exemple, fer logout després de login si cal).
    readNonEmptyOrCommand(
      label: label,
      allowBack: true,
      allowLogout: true,
      allowExit: true,
      allowEmptyAsBack: true, // ENTER buit també compta com “tornar”
    );
  }
}
