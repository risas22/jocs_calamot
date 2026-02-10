part of 'games.dart';

/// RESUM GENERAL
/// Represento un joc de tipus *punts*, on cada partida genera un número enter.
/// El rànquing (highscores) es calcula agafant la **millor puntuació de cada usuari**
/// i ordenant-les de **major a menor**, mostrant només el **top 10**.

final class PointsGame extends VideoGame<int> {
  /// Constructor del joc de punts.
  /// Simplement rebo les dades del joc i les passo al constructor del pare.
  PointsGame({
    required String name,
    required String code,
    required GameStyle style,
    required double buyPrice,
    required double rentPrice,
  }) : super(
    name: name,
    code: code,
    style: style,
    buyPrice: buyPrice,
    rentPrice: rentPrice,
  );

  /// Defineixo el repte diari específic per als jocs de punts.
  /// Aquest text es mostra directament a l’usuari.
  @override
  String get dailyChallenge => "Aumenta 2000 punts avui.";

  /// Genero el text dels highscores del joc.
  /// - Agafo la millor puntuació de cada usuari
  /// - Ordeno de major a menor
  /// - Mostro només el top 10
  @override
  String showHighscores() {
    // Creo una llista on guardaré la millor puntuació de cada usuari.
    List<MapEntry<String, int>> bestByUser = <MapEntry<String, int>>[];

    // Recorro totes les puntuacions guardades (email -> llista de punts).
    for (final entry in scores.entries) {
      final email = entry.key;
      final list = entry.value;

      // Si l’usuari no té puntuacions, el salto.
      if (list.isEmpty) continue;

      // Calculo la millor puntuació (el màxim) d’aquest usuari.
      final best = _maxOf(list);

      // Guardo l’email i la seva millor puntuació.
      bestByUser.add(MapEntry<String, int>(email, best));
    }

    // Ordeno les puntuacions de major a menor.
    bestByUser.sort(_compareDesc);

    // Si hi ha més de 10 resultats, em quedo només amb el top 10.
    if (bestByUser.length > 10) {
      bestByUser = bestByUser.sublist(0, 10);
    }

    // Preparo el text de sortida utilitzant un StringBuffer.
    final buffer = StringBuffer();
    buffer.writeln("=== TOP 10 (PUNTS) ===");

    // Si no hi ha puntuacions, ho indico explícitament.
    if (bestByUser.isEmpty) {
      buffer.writeln("No hi ha puntuacions encara.");
      return buffer.toString();
    }

    // Imprimeixo el rànquing numerat.
    for (int i = 0; i < bestByUser.length; i++) {
      buffer.writeln(
        "${i + 1}. ${bestByUser[i].key} -> ${bestByUser[i].value}",
      );
    }

    // Retorno el text final.
    return buffer.toString();
  }

  /// Calculo el valor màxim d’una llista d’enters.
  /// Aquest mètode s’utilitza per obtenir la millor puntuació d’un usuari.
  int _maxOf(List<int> list) {
    var best = list[0];

    // Recorro la resta de valors comparant-los amb el millor actual.
    for (int i = 1; i < list.length; i++) {
      if (list[i] > best) best = list[i];
    }

    return best;
  }

  /// Comparo dues entrades per ordenar-les de manera descendent.
  /// Retorno positiu si b té més punts que a.
  int _compareDesc(MapEntry<String, int> a, MapEntry<String, int> b) {
    return b.value.compareTo(a.value);
  }
}
