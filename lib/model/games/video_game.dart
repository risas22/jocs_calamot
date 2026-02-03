part of 'games.dart';

sealed class VideoGame<T> {
  final String name;
  final String code;
  final GameStyle style;
  final double buyPrice;
  final double rentPrice;

  final Map<String, List<T>> scores = {};

  VideoGame({
    required this.name,
    required this.code,
    required this.style,
    required this.buyPrice,
    required this.rentPrice,
  });

  void addScore(String email, T score) {
    scores.putIfAbsent(email, () => <T>[]);
    scores[email]!.add(score);
  }

  String get dailyChallenge;

  String showHighscores();
}
