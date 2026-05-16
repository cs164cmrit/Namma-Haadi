// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'haadi_path.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LatLngSimpleAdapter extends TypeAdapter<LatLngSimple> {
  @override
  final int typeId = 0;

  @override
  LatLngSimple read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LatLngSimple(
      fields[0] as double,
      fields[1] as double,
    );
  }

  @override
  void write(BinaryWriter writer, LatLngSimple obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.lat)
      ..writeByte(1)
      ..write(obj.lng);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLngSimpleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HaadiPathAdapter extends TypeAdapter<HaadiPath> {
  @override
  final int typeId = 1;

  @override
  HaadiPath read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HaadiPath(
      id: fields[0] as String,
      name: fields[1] as String,
      points: (fields[2] as List).cast<LatLngSimple>(),
      status: fields[3] as int,
      safety: fields[4] as int,
      safetyNote: fields[5] as String?,
      contributorName: fields[6] as String,
      updatedAt: fields[7] as DateTime,
      upvotes: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, HaadiPath obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.points)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.safety)
      ..writeByte(5)
      ..write(obj.safetyNote)
      ..writeByte(6)
      ..write(obj.contributorName)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.upvotes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HaadiPathAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContributorAdapter extends TypeAdapter<Contributor> {
  @override
  final int typeId = 2;

  @override
  Contributor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Contributor(
      name: fields[0] as String,
      pathsAdded: fields[1] as int,
      updatesGiven: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Contributor obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.pathsAdded)
      ..writeByte(2)
      ..write(obj.updatesGiven);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContributorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
