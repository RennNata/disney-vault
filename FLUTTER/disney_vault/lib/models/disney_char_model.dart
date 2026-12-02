class DisneyCharModel {
  final int id;
  final int userId;
  final int franchiseId;
  final String name;
  final String? imageUrl;
  final String originFilm;
  final String? notes;

  DisneyCharModel({
    required this.id,
    required this.userId,
    required this.franchiseId,
    required this.name,
    this.imageUrl,
    required this.originFilm,
    this.notes,
  });

  factory DisneyCharModel.fromJson(Map<String, dynamic> json) {
    return DisneyCharModel(
      id: json['id'],
      userId: json['user_id'] ?? 0,
      franchiseId: json['franchise_id'],
      name: json['name'],
      imageUrl: json['image'] ?? json['image_url'], // Menyesuaikan response path
      originFilm: json['origin_film'] ?? '',
      notes: json['notes'],
    );
  }
}