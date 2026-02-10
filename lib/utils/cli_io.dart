// cli_io.dart
//
// RESUM GENERAL
// Centralitzo aquí tota l’entrada/sortida per consola (CLI) de l’aplicació.
// La meva idea és que totes les pantalles reutilitzin aquestes funcions, així:
// - l’usuari sempre veu els mateixos comandos globals (B/E/T),
// - valido opcions de menú d’una manera uniforme,
// - puc llegir textos i números sense repetir codi,
// - i controlo el flux del programa amb excepcions (logout i tancar app).

import 'dart:io';

// Defineixo una excepció pròpia per indicar que l’usuari vol tancar l’app.
class ExitAppException implements Exception {}

// Defineixo una excepció pròpia per indicar que l’usuari vol fer logout/cancel·lar.
class LogoutException implements Exception {}

// Llegeixo una línia per consola i retorno un string (pot ser buit).
// Ho faig útil per a inputs opcionals.
String readLineOrEmpty(String label) {
  // Escric el missatge/prompt sense salt de línia.
  stdout.write(label);

  // Llegeixo l’entrada de l’usuari.
  final input = stdin.readLineSync();

  // Retorno el text net (trim), i si és null retorno string buit.
  return (input ?? '').trim();
}

/// Llegeixo una opció de menú (normalment una lletra) o comandos globals.
/// - Retorno sempre l’opció en MAJÚSCULES.
/// - Si allowBack i l’usuari prem B -> retorno "B".
/// - Si allowLogout i l’usuari prem E -> llenço LogoutException.
/// - Si allowExit i l’usuari prem T -> Llenço ExitAppException.
String readMenuOption({
  required String label,
  bool allowBack = true,
  bool allowLogout = true,
  bool allowExit = true,
}) {
  // Repeteixo fins que l’usuari escrigui una opció vàlida (o un comandament global).
  while (true) {
    // Preparo la llista de comandos visibles segons el context.
    final cmds = <String>[];

    // Si es permet tornar enrere, afegeixo B.
    if (allowBack) cmds.add("B=tornar");

    // Si es permet logout/cancel·lar, afegeixo E.
    if (allowLogout) cmds.add("E=logout");

    // Si es permet tancar app, afegeixo T.
    if (allowExit) cmds.add("T=tancar");

    // Construeixo el sufix del prompt (ex: " (B=tornar | E=logout | T=tancar)").
    final suffix = cmds.isEmpty ? "" : " (${cmds.join(' | ')})";

    // Mostro el prompt complet.
    stdout.write("$label$suffix: ");

    // Llegeixo l’entrada.
    final raw = stdin.readLineSync();

    // Faig trim per eliminar espais.
    final value = (raw ?? "").trim();

    // Si l’usuari no escriu res, considero que és error (aquí no accepto buit).
    if (value.isEmpty) {
      print("ERROR: l’opció no pot estar buida.\n");
      continue;
    }

    // Normalitzo a majúscules per comparar.
    final up = value.toUpperCase();

    // Si l’usuari vol tancar app, llenço l’excepció corresponent.
    if (allowExit && up == "T") throw ExitAppException();

    // Si l’usuari vol logout/cancel·lar, llenço LogoutException.
    if (allowLogout && up == "E") throw LogoutException();

    // Si l’usuari vol tornar enrere, retorno "B".
    if (allowBack && up == "B") return "B";

    // Si no és cap comandament global, retorno el valor normalitzat.
    return up;
  }
}

/// Llegeixo un text (normalment NO buit) o comandos globals.
/// Retorno:
/// - String amb el text (trim) si és vàlid,
/// - null si l’usuari decideix tornar enrere (B),
///   o si prem ENTER buit i allowEmptyAsBack=true.
///
/// Comandos:
/// - B (si allowBack) -> retorno null
/// - E (si allowLogout) -> llenço LogoutException
/// - T (si allowExit) -> llenço ExitAppException
///
/// Extra:
/// - allowEmptyAsBack: si true i allowBack=true, ENTER buit compta com tornar enrere.
String? readNonEmptyOrCommand({
  required String label,
  bool allowBack = true,
  bool allowLogout = false,
  bool allowExit = false,
  bool allowEmptyAsBack = false,
}) {
  // Repeteixo fins a obtenir un valor acceptable.
  while (true) {
    // Preparo els comandos visibles.
    final cmds = <String>[];

    // Afegeixo B si es permet tornar.
    if (allowBack) cmds.add("B=tornar");

    // Afegeixo E si es permet logout.
    if (allowLogout) cmds.add("E=logout");

    // Afegeixo T si es permet tancar.
    if (allowExit) cmds.add("T=tancar");

    // Construeixo el sufix informatiu.
    final suffix = cmds.isEmpty ? "" : " (${cmds.join(' | ')})";

    // Mostro el prompt.
    stdout.write("$label$suffix: ");

    // Llegeixo la línia.
    final raw = stdin.readLineSync();

    // Faig trim del valor.
    final value = (raw ?? "").trim();

    // Preparo també la versió en majúscules per detectar comandos.
    final up = value.toUpperCase();

    // Si l’usuari prem T i es permet, tanco l’app amb excepció.
    if (allowExit && up == "T") throw ExitAppException();

    // Si l’usuari prem E i es permet, faig logout/cancel·lar amb excepció.
    if (allowLogout && up == "E") throw LogoutException();

    // Si l’usuari prem B i es permet, retorno null (tornar enrere).
    if (allowBack && up == "B") return null;

    // Si l’usuari prem ENTER buit i volem que això sigui "tornar", retorno null.
    if (value.isEmpty && allowBack && allowEmptyAsBack) {
      return null;
    }

    // Si el valor és buit i NO és un cas de tornar, mostro error.
    if (value.isEmpty) {
      print("ERROR: el valor no pot estar buit.\n");
      continue;
    }

    // Si arriba aquí, és un text vàlid i el retorno.
    return value;
  }
}

/// Demano una opció i la valido contra una llista (com el pedirOpcion del teu company).
/// - Retorno sempre en MAJÚSCULES.
/// - Respecto comandos globals B/E/T.
/// - Només accepto opcions dins de validOptions.
String readOption({
  required String label,
  required List<String> validOptions,
  bool allowBack = true,
  bool allowLogout = true,
  bool allowExit = true,
}) {
  // Normalitzo les opcions permeses a majúscules.
  final allowed = validOptions.map((e) => e.toUpperCase()).toList();

  // Repeteixo fins a obtenir una opció dins de la llista.
  while (true) {
    // Llegeixo una opció (incloent comandos globals) reutilitzant readMenuOption.
    final op = readMenuOption(
      label: label,
      allowBack: allowBack,
      allowLogout: allowLogout,
      allowExit: allowExit,
    );

    // Si allowBack i op és B, retorno directament.
    if (allowBack && op == "B") return "B";

    // Si l’opció està dins de les permeses, la retorno.
    if (allowed.contains(op)) return op;

    // Si no, aviso i torno a demanar.
    print("ERROR: opció no vàlida.\n");
  }
}

/// Demano un enter dins d’un rang (com el pedirInt del teu company).
/// - Respecto comandos globals B/E/T.
/// - Si allowBack=true i l’usuari torna, retorno null.
int? readIntInRange({
  required String label,
  required int min,
  required int max,
  bool allowBack = true,
  bool allowLogout = true,
  bool allowExit = true,
}) {
  // Repeteixo fins a obtenir un enter vàlid dins del rang.
  while (true) {
    // Llegeixo un text que no pot ser buit (o comando).
    final raw = readNonEmptyOrCommand(
      label: "$label ($min..$max)",
      allowBack: allowBack,
      allowLogout: allowLogout,
      allowExit: allowExit,
    );

    // Si raw és null, vol dir que l’usuari ha tornat enrere.
    if (raw == null) return null;

    // Intento convertir a int.
    final n = int.tryParse(raw.trim());

    // Si no és un enter, aviso i repeteixo.
    if (n == null) {
      print("ERROR: introdueix un número enter.\n");
      continue;
    }

    // Si és fora del rang, aviso i repeteixo.
    if (n < min || n > max) {
      print("ERROR: ha d’estar entre $min i $max.\n");
      continue;
    }

    // Si tot és correcte, retorno el número.
    return n;
  }
}

/// Faig una pausa “universal” per pantalles informatives.
/// - Permeto que l’usuari torni amb B o amb ENTER buit.
/// - Permeto logout amb E.
/// - Permeto tancar l’app amb T.
void waitForBackLogoutExit({String label = "Prem ENTER per tornar"}) {
  // Reutilitzo readNonEmptyOrCommand i activo allowEmptyAsBack perquè ENTER buit sigui tornar.
  readNonEmptyOrCommand(
    label: label,
    allowBack: true,
    allowLogout: true,
    allowExit: true,
    allowEmptyAsBack: true,
  );
}
