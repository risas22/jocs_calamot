// Creo extensiones sobre String para reutilizar validaciones.

extension StringEmailValidation on String {
  // Añado el metodo isValidEmail() a cualquier String.

  bool isValidEmail() {
    // Valido si el string tiene formato de email.

    final value = trim();
    // Elimino espacios.

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    // Defino un patrón simple para email.

    return regex.hasMatch(value);
    // Devuelvo true si cumple el formato.
  }
}
