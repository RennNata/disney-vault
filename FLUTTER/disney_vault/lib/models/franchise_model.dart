import 'disney_char_model.dart';

class FranchiseModel {
  final int id;
  final int userId;
  final String name;
  final List<DisneyCharModel> disneyChars;

  FranchiseModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.disneyChars,
  });

  factory FranchiseModel.fromJson(Map<String, dynamic> json) {
    var charsJson = json['disney_chars'] as List? ?? [];
    List<DisneyCharModel> charsList = charsJson.map((i) => DisneyCharModel.fromJson(i)).toList();

    return FranchiseModel(
      id: json['id'],
      userId: json['user_id'] ?? 0,
      name: json['name'],
      disneyChars: charsList,
    );
  }
}