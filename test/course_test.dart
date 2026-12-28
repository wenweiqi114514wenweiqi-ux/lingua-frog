import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_frog/models/course.dart';
import 'package:lingua_frog/models/user_progress.dart';

void main() {
  test('课程 JSON 解析', () {
    final course = Course.fromJson({
      'language': 'ja',
      'languageName': '日语',
      'units': [
        {
          'id': 'ja-u1',
          'title': '打招呼',
          'lessons': [
            {
              'id': 'ja-u1-l1',
              'title': '你好',
              'exercises': [
                {
                  'type': 'translate-choice',
                  'prompt': 'こんにちは',
                  'options': ['你好', '谢谢'],
                  'answer': 0,
                },
                {
                  'type': 'match-pairs',
                  'prompt': '配对',
                  'pairs': [
                    ['こんにちは', '你好'],
                  ],
                },
              ],
            },
          ],
        },
      ],
    });

    expect(course.allLessons.length, 1);
    expect(course.allLessons.first.exercises.first.type,
        ExerciseType.translateChoice);
    expect(course.allLessons.first.exercises.last.pairs.first, ['こんにちは', '你好']);
  });

  test('进度序列化往返', () {
    const progress = UserProgress(
      xp: 120,
      hearts: 3,
      streak: 4,
      lastStudyDate: '2026-12-28',
      completedLessonIds: {'ja-u1-l1'},
    );
    final restored = UserProgress.decode(progress.encode());
    expect(restored.xp, 120);
    expect(restored.hearts, 3);
    expect(restored.isLessonCompleted('ja-u1-l1'), isTrue);
  });

  test('红心按时间恢复', () {
    final start = DateTime(2026, 12, 28, 10);
    final progress = UserProgress(
      hearts: 2,
      heartsUpdatedAt: start.millisecondsSinceEpoch,
    );
    final later = start.add(const Duration(minutes: 65));
    expect(progress.withRegeneratedHearts(later).hearts, 4);
  });
}
