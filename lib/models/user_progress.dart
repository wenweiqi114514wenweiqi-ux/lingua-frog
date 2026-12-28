import 'dart:convert';

/// 用户进度：XP / 红心 / Streak / 已完成关卡。
/// MVP 存本地（shared_preferences），Phase 2 同步到后端。
class UserProgress {
  const UserProgress({
    this.xp = 0,
    this.hearts = maxHearts,
    this.streak = 0,
    this.lastStudyDate,
    this.completedLessonIds = const {},
    this.heartsUpdatedAt,
  });

  static const int maxHearts = 5;

  /// 红心恢复间隔：每 30 分钟恢复 1 颗。
  static const Duration heartRefillInterval = Duration(minutes: 30);

  final int xp;
  final int hearts;
  final int streak;

  /// 最近一次学习日期，格式 yyyy-MM-dd。
  final String? lastStudyDate;

  final Set<String> completedLessonIds;

  /// 红心上次变动时间（毫秒时间戳），用于计算自然恢复。
  final int? heartsUpdatedAt;

  bool isLessonCompleted(String lessonId) =>
      completedLessonIds.contains(lessonId);

  UserProgress copyWith({
    int? xp,
    int? hearts,
    int? streak,
    String? lastStudyDate,
    Set<String>? completedLessonIds,
    int? heartsUpdatedAt,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      hearts: hearts ?? this.hearts,
      streak: streak ?? this.streak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      heartsUpdatedAt: heartsUpdatedAt ?? this.heartsUpdatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'hearts': hearts,
        'streak': streak,
        'lastStudyDate': lastStudyDate,
        'completedLessonIds': completedLessonIds.toList(),
        'heartsUpdatedAt': heartsUpdatedAt,
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      hearts: (json['hearts'] as num?)?.toInt() ?? maxHearts,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      lastStudyDate: json['lastStudyDate'] as String?,
      completedLessonIds:
          (json['completedLessonIds'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toSet(),
      heartsUpdatedAt: (json['heartsUpdatedAt'] as num?)?.toInt(),
    );
  }

  String encode() => jsonEncode(toJson());

  static UserProgress decode(String raw) =>
      UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  /// 按时间自然恢复红心，返回恢复后的进度（无变化时返回自身）。
  UserProgress withRegeneratedHearts(DateTime now) {
    if (hearts >= maxHearts || heartsUpdatedAt == null) return this;
    final elapsed =
        now.millisecondsSinceEpoch - heartsUpdatedAt!;
    final recovered = elapsed ~/ heartRefillInterval.inMilliseconds;
    if (recovered <= 0) return this;
    final sum = hearts + recovered;
    final newHearts = sum > maxHearts ? maxHearts : sum;
    return copyWith(
      hearts: newHearts,
      heartsUpdatedAt: newHearts >= maxHearts
          ? now.millisecondsSinceEpoch
          : heartsUpdatedAt! +
              recovered * heartRefillInterval.inMilliseconds,
    );
  }
}

/// yyyy-MM-dd 格式的日期字符串。
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
