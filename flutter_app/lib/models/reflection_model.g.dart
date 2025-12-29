// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reflection_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReflectionModelAdapter extends TypeAdapter<ReflectionModel> {
  @override
  final int typeId = 0;

  @override
  ReflectionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReflectionModel(
      localId: fields[0] as String,
      serverId: fields[1] as String?,
      prompt: fields[2] as String,
      responseText: fields[3] as String,
      audioUrl: fields[4] as String?,
      audioPath: fields[5] as String?,
      themes: (fields[6] as List).cast<String>(),
      createdAt: fields[7] as DateTime,
      synced: fields[8] as bool,
      wordCount: fields[9] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ReflectionModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.localId)
      ..writeByte(1)
      ..write(obj.serverId)
      ..writeByte(2)
      ..write(obj.prompt)
      ..writeByte(3)
      ..write(obj.responseText)
      ..writeByte(4)
      ..write(obj.audioUrl)
      ..writeByte(5)
      ..write(obj.audioPath)
      ..writeByte(6)
      ..write(obj.themes)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.synced)
      ..writeByte(9)
      ..write(obj.wordCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReflectionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}


