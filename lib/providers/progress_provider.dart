import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_progress.dart';

const _storageKey = 'lingua_frog_progress_v1';

class ProgressNotifier extends StateNotifier<UserProgress> {
  ProgressNotifier() : super(const UserProgress()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        state = UserProgress.decode(raw).withRegeneratedHearts(DateTime.now());
      } catch (_) {
        // 存档损坏就从零开始，不让 App 崩。
        state = const UserProgress();
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, state.encode());
  }

  /// 答错扣 1 颗红心。
  void loseHeart() {
    if (state.hearts <= 0) return;
    state = state.copyWith(
      hearts: state.hearts - 1,
      heartsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _save();
  }

  /// 补满红心（MVP 免费补，Phase 2 可改成练习恢复/等待）。
  void refillHearts() {
    state = state.copyWith(
      hearts: UserProgress.maxHearts,
      heartsUpdatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _save();
  }

  /// 完成一关：加 XP、记完成、更新 Streak。
  void completeLesson(String lessonId, int xpEarned) {
    final now = DateTime.now();
    final today = dateKey(now);
    final yesterday = dateKey(now.subtract(const Duration(days: 1)));

    var streak = state.streak;
    if (state.lastStudyDate == today) {
      // 今天已经学过，Streak 不变（至少为 1）。
      if (streak == 0) streak = 1;
    } else if (state.lastStudyDate == yesterday) {
      streak += 1;
    } else {
      streak = 1;
    }

    state = state.copyWith(
      xp: state.xp + xpEarned,
      streak: streak,
      lastStudyDate: today,
      completedLessonIds: {...state.completedLessonIds, lessonId},
    );
    _save();
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, UserProgress>(
  (ref) => ProgressNotifier(),
);
