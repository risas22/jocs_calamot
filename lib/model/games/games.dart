library games;
// Yo declaro la library de juegos, para que todas las clases queden dentro del mismo “paquete” interno.

import '../enums.dart';
// Yo importo GameStyle aquí (y solo aquí), porque en los archivos part NO puedo importar nada.

part 'video_game.dart';
// Yo incluyo la clase base genérica VideoGame<T>.

part 'points_game.dart';
// Yo incluyo el juego de puntos individuales.

part 'coop_points_game.dart';
// Yo incluyo el juego cooperativo de puntos.

part 'speedrun_game.dart';
// Yo incluyo el juego tipo speedrun (tiempo).

part 'winlose_game.dart';
// Yo incluyo el juego de victorias/derrotas.
