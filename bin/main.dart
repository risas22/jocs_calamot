import 'package:jocs_calamot/model/view/cli_login.dart';
import 'package:jocs_calamot/model/view/cli_user.dart';
import 'package:jocs_calamot/model/viewmodel/app_viewmodel.dart';
import 'package:jocs_calamot/utils/cli_io.dart';

void main() {
  // Yo defino el punto de entrada.

  final vm = AppViewModel();
  // Yo creo el ViewModel con usuarios + juegos en memoria.

  final cliLogin = CliLogin();
  // Yo creo la Vista 1.

  final cliUser = CliUser();
  // Yo creo la Vista 2.

  while (true) {
    // Yo repito el flujo principal.

    try {
      final exitFromLogin = cliLogin.run(vm);
      // Yo ejecuto Vista 1.

      if (exitFromLogin) {
        // Si el usuario decide salir...

        print("\nAplicación cerrada.");
        // Yo muestro el mensaje final.

        return;
        // Yo termino el programa.
      }

      final exitFromUser = cliUser.run(vm);
      // Yo ejecuto Vista 2 (usuario autenticado).

      if (exitFromUser) {
        // Si el usuario decide salir desde Vista 2...

        print("\nAplicación cerrada.");
        // Yo muestro el mensaje final.

        return;
        // Yo termino.
      }

      // Si vuelve aquí, significa que el usuario ha hecho logout
      // y yo vuelvo al login automáticamente.
    } on ExitAppException {
      // Si cualquier punto lanza ExitAppException...

      print("\nAplicación cerrada.");
      // Yo cierro.

      return;
      // Yo termino.
    }
  }
}
