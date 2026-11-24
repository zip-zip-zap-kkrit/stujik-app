// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LessonAdapter extends TypeAdapter<Lesson> {
  @override
  final int typeId = 0;

  @override
  Lesson read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Lesson(
      number: fields[0] as String,
      subject: fields[1] as String,
      teacher: fields[2] as String,
      room: fields[3] as String,
      group: fields[4] as String,
      date: fields[5] as String,
      id: fields[6] as int,
      lessonNumber: fields[7] as int,
      isDistance: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Lesson obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.number)
      ..writeByte(1)
      ..write(obj.subject)
      ..writeByte(2)
      ..write(obj.teacher)
      ..writeByte(3)
      ..write(obj.room)
      ..writeByte(4)
      ..write(obj.group)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.id)
      ..writeByte(7)
      ..write(obj.lessonNumber)
      ..writeByte(8)
      ..write(obj.isDistance);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LessonAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
