// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MapModelAdapter extends TypeAdapter<MapModel> {
  @override
  final int typeId = 1;

  @override
  MapModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MapModel(
      id: fields[0] as String,
      name: fields[1] as String,
      image: fields[2] as String,
      sites: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MapModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.sites);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
