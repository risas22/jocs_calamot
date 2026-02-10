// license.dart
//
// RESUM GENERAL
// Defineixo aquí la classe License, que representa una llicència d’un joc.
// Aquesta llicència indica:
// - quin joc és (gameCode),
// - quin tipus de llicència té (compra, lloguer o prova),
// - qui n’és el propietari,
// - quantes transferències permet (donacions),
// - i quantes hores resten si és una prova.
//
// He implementat constructors factory per forçar regles clares segons el tipus
// de llicència.

import 'games/license_type.dart';

class License {
  final String id;
  final String gameCode;
  LicenseType type;
  String ownerEmail;
  // Nombre de transferències disponibles:
  // - 3 si és compra
  // - 0 si és lloguer o prova
  int transfersLeft;
  // Hores restants:
  // - 3 si és prova
  // - -1 si és infinit (compra o lloguer)
  int hoursLeft;
  // Constructor privat base.
  // El faig privat per obligar a crear llicències només
  // mitjançant els factories (buy, rent, trial).
  License._({
    required this.id,
    required this.gameCode,
    required this.type,
    required this.ownerEmail,
    required this.transfersLeft,
    required this.hoursLeft,
  });

  // =========================================================
  // FACTORY: BUY
  // =========================================================

  // Creo una llicència de compra.
  // - 3 transferències disponibles
  // - hores infinites (-1)
  factory License.buy({
    required String id,
    required String gameCode,
    required String ownerEmail,
  }) {
    return License._(
      id: id,
      gameCode: gameCode,
      type: LicenseType.buy,
      ownerEmail: ownerEmail,
      transfersLeft: 3,
      hoursLeft: -1,
    );
  }

  // =========================================================
  // FACTORY: RENT
  // =========================================================

  // Creo una llicència de lloguer.
  // - no es pot transferir
  // - hores infinites (-1)
  factory License.rent({
    required String id,
    required String gameCode,
    required String ownerEmail,
  }) {
    return License._(
      id: id,
      gameCode: gameCode,
      type: LicenseType.rent,
      ownerEmail: ownerEmail,
      transfersLeft: 0,
      hoursLeft: -1,
    );
  }

  // =========================================================
  // FACTORY: TRIAL
  // =========================================================

  // Creo una llicència de prova.
  // - no es pot transferir
  // - 3 hores disponibles
  factory License.trial({
    required String id,
    required String gameCode,
    required String ownerEmail,
  }) {
    return License._(
      id: id,
      gameCode: gameCode,
      type: LicenseType.trial,
      ownerEmail: ownerEmail,
      transfersLeft: 0,
      hoursLeft: 3,
    );
  }

  // =========================================================
  // ESTAT DE LA LLICÈNCIA
  // =========================================================

  // Comprovo si la llicència està activa.
  // - Si hoursLeft == -1 → és infinita
  // - Si hoursLeft > 0 → encara queden hores
  bool get isActive => hoursLeft == -1 || hoursLeft > 0;

  // Comprovo si aquesta llicència es pot regalar.
  // Només les de compra amb transferències disponibles.
  bool get canGift => transfersLeft > 0;

  // =========================================================
  // DONACIÓ
  // =========================================================

  // Aplico una donació:
  // resto una transferència si encara en queden.
  void applyGift() {
    if (transfersLeft > 0) {
      transfersLeft--;
    }
  }

  // =========================================================
  // CONSUM D’HORES (PROVA)
  // =========================================================

  // Resto una hora quan es tanca el joc.
  // - Si és infinita (-1), no faig res.
  // - Si és prova, decremento fins a 0.
  void closeGameAndConsumeOneHour() {
    if (hoursLeft == -1) return;
    if (hoursLeft > 0) {
      hoursLeft--;
    }
  }
}
