import 'dart:typed_data';

class Aesthetic {
  final String id;
  final String name;
  final String vibe;
  final int color;

  const Aesthetic(this.id, this.name, this.vibe, this.color);
}

const aesthetics = <Aesthetic>[
  Aesthetic('grunge', 'Grunge', 'Flannel, ripped denim, combat boots', 0xFF8D7B5A),
  Aesthetic('indie', 'Indie', 'Thrifted layers, cardigans, tote bags', 0xFFD9A441),
  Aesthetic('rock_punk', 'Rock Punk', 'Leather, studs, band tees, chains', 0xFFE0383E),
  Aesthetic('soft_boy', 'Soft Boy', 'Pastels, knitwear, pearls, loose fits', 0xFFB8A1E3),
  Aesthetic('y2k', 'Y2K', 'Baggy jeans, tiny tops, shiny accessories', 0xFF4FC3F7),
  Aesthetic('dark_academia', 'Dark Academia', 'Tweed, turtlenecks, loafers', 0xFF7B5E3B),
  Aesthetic('streetwear', 'Streetwear', 'Hoodies, sneakers, cargo pants', 0xFF66BB6A),
];

Aesthetic? aestheticById(String? id) {
  for (final aesthetic in aesthetics) {
    if (aesthetic.id == id) return aesthetic;
  }
  return null;
}

class User {
  final int id;
  final String email;
  final String? aesthetic;

  User(this.id, this.email, this.aesthetic);
}

class Outfit {
  final int id;
  final int userId;
  final String category;
  final String title;
  final String notes;
  final Uint8List image;
  final String createdAt;

  Outfit({
    required this.id,
    required this.userId,
    required this.category,
    required this.title,
    required this.notes,
    required this.image,
    required this.createdAt,
  });
}

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}