// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

part 'filter_model.g.dart';

/// Типы справочников, которые поддерживает сервер.
abstract final class FilterTypes {
  static const String group = 'group';
  static const String teacher = 'teacher';
  static const String room = 'room';

  static const List<String> all = [group, teacher, room];

  static String label(String type) {
    return switch (type) {
      group => 'Группа',
      teacher => 'Преподаватель',
      room => 'Кабинет',
      _ => 'Фильтр',
    };
  }

  static String pluralLabel(String type) {
    return switch (type) {
      group => 'Группы',
      teacher => 'Преподаватели',
      room => 'Кабинеты',
      _ => 'Фильтры',
    };
  }
}

/// Выбранный фильтр: группа, преподаватель или кабинет.
@HiveType(typeId: 1)
class Filter {
  @HiveField(0)
  final String type; // FilterTypes.group | teacher | room

  @HiveField(1)
  final String value;

  const Filter({required this.type, required this.value});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'type': type, 'value': value};
  }

  factory Filter.fromMap(Map<String, dynamic> map) {
    return Filter(type: map['type'] as String, value: map['value'] as String);
  }

  String toJson() => json.encode(toMap());

  factory Filter.fromJson(String source) {
    return Filter.fromMap(json.decode(source) as Map<String, dynamic>);
  }

  @override
  bool operator ==(Object other) {
    return other is Filter && other.type == type && other.value == value;
  }

  @override
  int get hashCode => Object.hash(type, value);

  @override
  String toString() => '${FilterTypes.label(type)}: $value';
}
