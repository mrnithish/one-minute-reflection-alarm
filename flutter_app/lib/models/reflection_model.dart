import 'package:hive/hive.dart';

part 'reflection_model.g.dart';

@HiveType(typeId: 0)
class ReflectionModel extends HiveObject {
  @HiveField(0)
  String localId;

  @HiveField(1)
  String? serverId;

  @HiveField(2)
  String prompt;

  @HiveField(3)
  String responseText;

  @HiveField(4)
  String? audioUrl;

  @HiveField(5)
  String? audioPath; // Local file path

  @HiveField(6)
  List<String> themes;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool synced;

  @HiveField(9)
  int wordCount;

  ReflectionModel({
    required this.localId,
    this.serverId,
    required this.prompt,
    required this.responseText,
    this.audioUrl,
    this.audioPath,
    this.themes = const [],
    required this.createdAt,
    this.synced = false,
    this.wordCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'local_id': localId,
      'prompt': prompt,
      'response_text': responseText,
      'response_audio_url': audioUrl,
      'themes': themes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ReflectionModel.fromJson(Map<String, dynamic> json) {
    return ReflectionModel(
      localId: json['local_id'] ?? json['id'] ?? '',
      serverId: json['id'],
      prompt: json['prompt'] ?? '',
      responseText: json['response_text'] ?? '',
      audioUrl: json['response_audio_url'],
      themes: List<String>.from(json['themes'] ?? []),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      synced: json['id'] != null,
      wordCount: json['word_count'] ?? 0,
    );
  }
}


