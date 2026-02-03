// Yo creo extensiones sobre String para reutilizar validaciones.

extension StringEmailValidation on String {
  // Yo añado el método isValidEmail() a cualquier String.

  bool isValidEmail() {
    // Yo valido si el string tiene formato de email.

    final value = trim();
    // Yo elimino espacios.

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    // Yo defino un patrón simple para email.

    return regex.hasMatch(value);
    // Yo devuelvo true si cumple el formato.
  }
}
