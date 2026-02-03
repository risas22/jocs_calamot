import 'dart:io';
// Yo importo dart:io porque necesito stdin y stdout para leer/escribir en consola.

class ExitAppException implements Exception {
  // Yo creo una excepción pública para poder cerrar la app desde cualquier menú.
}

String readLineOrEmpty(String prompt) {
  // Yo leo una línea desde consola y devuelvo "" si viene null.

  stdout.write(prompt);
  // Yo imprimo el prompt SIN salto de línea para que el usuario escriba al lado.

  return stdin.readLineSync()?.trim() ?? "";
  // Yo leo la línea, hago trim y si es null devuelvo "".
}

String? readNonEmptyOrCommand(String label) {
  // Yo leo un texto no vacío o un comando especial.
  // - Devuelvo null si el usuario quiere volver atrás (B).
  // - Lanzo ExitAppException si el usuario quiere salir (S).

  while (true) {
    // Yo repito hasta que el usuario introduzca un valor válido.

    stdout.write("$label (B=volver, S=salir): ");
    // Yo muestro el prompt sin salto de línea para que siempre sea visible.

    final input = stdin.readLineSync();
    // Yo leo lo que escribe el usuario.

    final value = (input ?? "").trim();
    // Yo convierto null en "" y limpio espacios.

    final upper = value.toUpperCase();
    // Yo paso a mayúsculas para detectar comandos.

    if (upper == "S") {
      // Si el usuario escribe S...

      throw ExitAppException();
      // Yo lanzo excepción para cerrar la app.
    }

    if (upper == "B") {
      // Si el usuario escribe B...

      return null;
      // Yo vuelvo atrás devolviendo null.
    }

    if (value.isEmpty) {
      // Si el usuario no escribe nada...

      print("ERROR: el valor no puede estar vacío.");
      // Yo muestro el error.

      continue;
      // Yo vuelvo a pedir.
    }

    return value;
    // Si llega aquí, el valor es válido.
  }
}
