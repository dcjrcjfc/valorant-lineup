// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lineup_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LineupModelAdapter extends TypeAdapter<LineupModel> {
  @override
  final int typeId = 2;

  @override
  LineupModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LineupModel(
      id: fields[0] as String,
      heroId: fields[1] as String,
      mapId: fields[2] as String,
      title: fields[3] as String,
      description: fields[4] as String,
      images: (fields[5] as List).cast<String>(),
      order: fields[6] as int,
      isFavorite: fields[7] as bool,
      isMastered: fields[8] as bool,
      isPreset: fields[9] as bool,
      side: fields[12] as int,
      site: fields[13] as int,
      createdAt: fields[10] as DateTime?,
      updatedAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LineupModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.heroId)
      ..writeByte(2)
      ..write(obj.mapId)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.images)
      ..writeByte(6)
      ..write(obj.order)
      ..writeByte(7)
      ..write(obj.isFavorite)
      ..writeByte(8)
      ..write(obj.isMastered)
      ..writeByte(9)
      ..write(obj.isPreset)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.side)
      ..writeByte(13)
      ..write(obj.site);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LineupModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
