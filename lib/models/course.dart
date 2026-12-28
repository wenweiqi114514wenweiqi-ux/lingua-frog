/// 课程数据模型：Course → Unit → Lesson → Exercise
/// 与 assets/courses/<lang>.json 的格式一一对应，社区可直接 PR 课程包。
library;

enum ExerciseType { translateChoice, listenChoice, matchPairs }

ExerciseType exerciseTypeFromString(String value) {
  switch (value) {
    case 'listen-choice':
      return ExerciseType.listenChoice;
    case 'match-pairs':
      return ExerciseType.matchPairs;
    case 'translate-choice':
    default:
      return ExerciseType.translateChoice;
  }
}

class Exercise {
  const Exercise({
    required this.type,
    required this.prompt,
    this.options = const [],
    this.answer = 0,
    this.explanation = '',
    this.audioText,
    this.pairs = const [],
  });

  final ExerciseType type;

  /// 题面文字。听力题为提示语，真正要听的内容在 [audioText]。
  final String prompt;

  /// 选择题选项（translate-choice / listen-choice）。
  final List<String> options;

  /// 正确答案在 [options] 中的下标。
  final int answer;

  /// 答错时展示的讲解。
  final String explanation;

  /// 听力题要朗读的文本（listen-choice）。
  final String? audioText;

  /// 配对题的词对：每项为 [外语, 中文]（match-pairs）。
  final List<List<String>> pairs;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      type: exerciseTypeFromString(json['type'] as String? ?? ''),
      prompt: json['prompt'] as String? ?? '',
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      answer: (json['answer'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      audioText: json['audioText'] as String?,
      pairs: (json['pairs'] as List<dynamic>? ?? [])
          .map((p) =>
              (p as List<dynamic>).map((e) => e.toString()).toList())
          .toList(),
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.exercises,
  });

  final String id;
  final String title;
  final List<Exercise> exercises;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.title,
    this.description = '',
    required this.lessons,
  });

  final String id;
  final String title;
  final String description;
  final List<Lesson> lessons;

  factory CourseUnit.fromJson(Map<String, dynamic> json) {
    return CourseUnit(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      lessons: (json['lessons'] as List<dynamic>? ?? [])
          .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Course {
  const Course({
    required this.language,
    required this.languageName,
    required this.units,
  });

  final String language;
  final String languageName;
  final List<CourseUnit> units;

  /// 全部关卡拉平成一条路径（解锁逻辑按这个顺序）。
  List<Lesson> get allLessons =>
      units.expand((u) => u.lessons).toList(growable: false);

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      language: json['language'] as String? ?? '',
      languageName: json['languageName'] as String? ?? '',
      units: (json['units'] as List<dynamic>? ?? [])
          .map((e) => CourseUnit.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
