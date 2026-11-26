import 'package:hive/hive.dart';

/// Score record persisted locally in Hive and synced to Supabase `leaderboard_scores`.
class ScoreEntry {
  const ScoreEntry({
    required this.id,
    required this.playerName,
    required this.level,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.durationSeconds,
    required this.createdAt,
    this.syncedToCloud = false,
    this.deviceId = '',
  });

  final String id;
  final String playerName;
  final int level;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int durationSeconds;
  final DateTime createdAt;
  final bool syncedToCloud;
  final String deviceId;

  ScoreEntry copyWith({
    String? id,
    String? playerName,
    int? level,
    int? score,
    int? correctCount,
    int? totalQuestions,
    int? durationSeconds,
    DateTime? createdAt,
    bool? syncedToCloud,
    String? deviceId,
  }) {
    return ScoreEntry(
      id: id ?? this.id,
      playerName: playerName ?? this.playerName,
      level: level ?? this.level,
      score: score ?? this.score,
      correctCount: correctCount ?? this.correctCount,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      syncedToCloud: syncedToCloud ?? this.syncedToCloud,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  Map<String, dynamic> toSupabaseMap() => <String, dynamic>{
        'id': id,
        'player_name': playerName,
        'level': level,
        'score': score,
        'correct_count': correctCount,
        'total_questions': totalQuestions,
        'duration_seconds': durationSeconds,
        'device_id': deviceId,
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  factory ScoreEntry.fromSupabaseMap(Map<String, dynamic> map) {
    return ScoreEntry(
      id: (map['id'] ?? '').toString(),
      playerName: (map['player_name'] ?? 'Player').toString(),
      level: (map['level'] as num?)?.toInt() ?? 1,
      score: (map['score'] as num?)?.toInt() ?? 0,
      correctCount: (map['correct_count'] as num?)?.toInt() ?? 0,
      totalQuestions: (map['total_questions'] as num?)?.toInt() ?? 15,
      durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
      syncedToCloud: true,
      deviceId: (map['device_id'] ?? '').toString(),
    );
  }
}

/// Manual Hive TypeAdapter to avoid build_runner dependency conflicts.
class ScoreEntryAdapter extends TypeAdapter<ScoreEntry> {
  @override
  final int typeId = 1;

  @override
  ScoreEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return ScoreEntry(
      id: (fields[0] as String?) ?? '',
      playerName: (fields[1] as String?) ?? 'Player',
      level: (fields[2] as int?) ?? 1,
      score: (fields[3] as int?) ?? 0,
      correctCount: (fields[4] as int?) ?? 0,
      totalQuestions: (fields[5] as int?) ?? 15,
      durationSeconds: (fields[6] as int?) ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (fields[7] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      ),
      syncedToCloud: (fields[8] as bool?) ?? false,
      deviceId: (fields[9] as String?) ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, ScoreEntry obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.playerName)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.score)
      ..writeByte(4)
      ..write(obj.correctCount)
      ..writeByte(5)
      ..write(obj.totalQuestions)
      ..writeByte(6)
      ..write(obj.durationSeconds)
      ..writeByte(7)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(8)
      ..write(obj.syncedToCloud)
      ..writeByte(9)
      ..write(obj.deviceId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScoreEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
