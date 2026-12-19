import 'package:flutter_app/models/notebook_entry.dart';
import 'package:material_ui/material_ui.dart';

extension RatingColors on WordRating {
  Color get color => switch (this) {
    WordRating.confident => const Color(0xFF58D68D),
    WordRating.unsure => const Color(0xFFFFD84D),
    WordRating.incorrect => const Color(0xFFFF7777),
  };

  Color get tint => Color.lerp(Colors.white, color, 0.24)!;

  Color textColor(Brightness brightness) {
    if (brightness == Brightness.dark) return color;
    return switch (this) {
      WordRating.confident => const Color(0xFF168044),
      WordRating.unsure => const Color(0xFF896700),
      WordRating.incorrect => const Color(0xFFC62828),
    };
  }
}
