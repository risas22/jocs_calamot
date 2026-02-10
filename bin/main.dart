import 'package:jocs_calamot/model/view/cli_login.dart';
import 'package:jocs_calamot/model/view/cli_user.dart';
import 'package:jocs_calamot/model/viewmodel/app_viewmodel.dart';
import 'package:jocs_calamot/utils/cli_io.dart';

void main() {
  final vm = AppViewModel();

  final cliLogin = CliLogin();
  final cliUser = CliUser();

  while (true) {
    try {
      // ==========================
      // VISTA 1: LOGIN / REGISTRO
      // ==========================
      final exitFromLogin = cliLogin.run(vm);

      if (exitFromLogin) {
        print("\nAplicación cerrada.");
        return;
      }

      // ==========================
      // VISTA 2: USUARIO AUTENTICADO
      // ==========================
      final exitFromUser = cliUser.run(vm);

      if (exitFromUser) {
        print("\nAplicación cerrada.");
        return;
      }

      // Si llega aquí, el usuario hizo logout y volvemos al login automáticamente.
    } on LogoutException {
      // Logout global: garantizo limpiar sesión y vuelvo al login.
      vm.logout();
      print("\nOK: logout.");
      continue;
    } on ExitAppException {
      print("\nAplicación cerrada.");
      return;
    }
  }
}
