import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';

/// 当前学习语言（MVP 先写死日语，Phase 3 做语言切换）。
final currentLanguageProvider = StateProvider<String>((ref) => 'ja');

/// 从 assets 加载课程 JSON。
final courseProvider = FutureProvider<Course>((ref) async {
  final lang = ref.watch(currentLanguageProvider);
  final raw = await rootBundle.loadString('assets/courses/$lang.json');
  return Course.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});
