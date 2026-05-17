import 'dart:convert';

class ScriptModel {
  final String id;
  final String title;
  final String content;
  final String createdAt;
  final int estimatedDurationSeconds;
  final int targetWpm;

  ScriptModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.estimatedDurationSeconds = 120,
    this.targetWpm = 150,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt,
      'estimatedDurationSeconds': estimatedDurationSeconds,
      'targetWpm': targetWpm,
    };
  }

  factory ScriptModel.fromMap(Map<String, dynamic> map) {
    return ScriptModel(
      id: map['id'] ?? '',
      title: map['title'] ?? 'Untitled Script',
      content: map['content'] ?? '',
      createdAt: map['createdAt'] ?? '',
      estimatedDurationSeconds: map['estimatedDurationSeconds'] ?? 0,
      targetWpm: map['targetWpm'] ?? 150,
    );
  }

  String toJson() => json.encode(toMap());

  factory ScriptModel.fromJson(String source) =>
      ScriptModel.fromMap(json.decode(source));
}
