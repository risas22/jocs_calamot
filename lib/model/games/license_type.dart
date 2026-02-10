// games/license_type.dart
// defino un enum para representar el tipus de llicència d’un joc, sense fer servir strings “solts”.

/// RESUMEN (què faig aquí)
/// Creo `LicenseType` per identificar de manera clara i segura quin tipus de llicència té un usuari:
/// - buy   -> compra (normalment hores infinites i possibilitat de donar segons regles)
/// - rent  -> lloguer (normalment hores infinites però sense donacions)
/// - trial -> prova (normalment amb hores limitades i sense donacions)
///
/// Això m’evita errors típics de comparar textos i em facilita els `switch` exhaustius.
enum LicenseType {
  buy,
  rent,
  trial,
}
