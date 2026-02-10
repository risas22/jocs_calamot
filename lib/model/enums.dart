// enums.dart
//
// RESUM GENERAL
// Defineixo aquí els enums (constants) que faig servir a tota l’app.
// Amb aquests enums jo evito strings “màgics” i faig que els switch siguin clars i segurs.
//
// - GameStyle: indica l’estil (gènere) d’un joc.
// - AddFriendResult: indica el resultat d’intentar afegir un amic.
// - BuyGameResult: indica el resultat d’intentar comprar / llogar / provar un joc.

/// Represento els estils (gèneres) possibles dels videojocs.
/// Això s’utilitza quan creo jocs i quan els mostro a la botiga.
enum GameStyle {
  shooter,
  plataformes,
  cartes,
  simulacio,
}

/// Represento tots els resultats possibles d’afegir un amic.
/// Això permet que la CLI mostri un missatge correcte segons el cas.
enum AddFriendResult {
  added,
  alreadyFriend,
  userNotFound,
  sameUser,
}

/// Represento tots els resultats possibles d’una operació de compra/lloguer/prova.
/// IMPORTANT:
/// - Encara que el nom sigui BuyGameResult, el reutilitzo també per rentGame i trialGame,
///   perquè les validacions són les mateixes i així simplifico la pràctica.
/// - La CLI fa un switch exhaustiu amb tots aquests casos.
enum BuyGameResult {
  bought,
  gameNotFound,
  alreadyOwned,
  alreadyRented,
  trialActive,
}
