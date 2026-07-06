// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'member_model.dart';

class BandMemberAdapter extends TypeAdapter<BandMember> {
  @override
  final int typeId = 1;

  @override
  BandMember read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BandMember()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..instrument = fields[2] as String
      ..phone = fields[3] as String
      ..email = fields[4] as String
      ..notes = fields[5] as String
      ..availabilityIndex = fields[6] as int
      ..createdAt = fields[7] as DateTime
      ..updatedAt = fields[8] as DateTime
      ..avatarColor = fields[9] as String;
  }

  @override
  void write(BinaryWriter writer, BandMember obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.instrument)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.availabilityIndex)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.avatarColor);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BandMemberAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
