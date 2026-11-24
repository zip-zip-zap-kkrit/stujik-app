// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

part 'lesson_model.g.dart';

/// Одна пара из ответа сервера.
///
/// Поля `number`, `lessonNumber` и `DO` повторяют формат API:
/// - [lessonNumber] — основной числовой номер пары (`0` у линеек);
/// - [number] — строковый дубль для старых клиентов;
/// - [isDistance] — результат разбора `DO` (`1` — дистанционно).
@HiveType(typeId: 0)
class Lesson extends HiveObject {
  @HiveField(0)
  final String number;

  @HiveField(1)
  final String subject;

  @HiveField(2)
  final String teacher;

  @HiveField(3)
  final String room;

  @HiveField(4)
  final String group;

  @HiveField(5)
  final String date;

  @HiveField(6)
  final int id;

  @HiveField(7)
  final int lessonNumber;

  @HiveField(8)
  final bool isDistance;

  Lesson({
    required this.number,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.group,
    required this.date,
    this.id = 0,
    this.lessonNumber = 0,
    this.isDistance = false,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'date': date,
      'group': group,
      'lessonNumber': lessonNumber,
      'number': number,
      'subject': subject,
      'teacher': teacher,
      'room': room,
      'DO': isDistance ? 1 : 0,
    };
  }

  factory Lesson.fromMap(Map<String, dynamic> map) {
    final rawLessonNumber = map['lessonNumber'] ?? map['number'];
    final lessonNumber = _asInt(rawLessonNumber);
    final rawNumber = map['number']?.toString().trim();

    return Lesson(
      id: _asInt(map['id']),
      date: _asString(map['date']),
      group: _asString(map['group']),
      lessonNumber: lessonNumber,
      number: rawNumber == null || rawNumber.isEmpty
          ? lessonNumber.toString()
          : rawNumber,
      subject: _asString(map['subject']),
      teacher: _asString(map['teacher']),
      room: _asString(map['room']),
      isDistance: _asBool(map['DO']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Lesson.fromJson(Map<String, dynamic> source) =>
      Lesson.fromMap(source);

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _asString(Object? value) => value?.toString() ?? '';

  static bool _asBool(Object? value) {
    return value == true || value == 1 || value?.toString() == '1';
  }
}
