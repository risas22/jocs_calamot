library games;
// Declaro la library de juegos, para que todas las clases queden dentro del mismo “paquete” interno.

import '../enums.dart';
// Importo GameStyle aquí (y solo aquí), porque en los archivos part NO puedo importar nada.

part 'video_game.dart';
// Incluyo la clase base genérica VideoGame<T>.

part 'points_game.dart';
// Incluyo el juego de puntos individuales.

part 'coop_points_game.dart';
// Incluyo el juego cooperativo de puntos.

part 'speedrun_game.dart';
// Incluyo el juego tipo speedrun (tiempo).

part 'winlose_game.dart';
// Incluyo el juego de victorias/derrotas.
