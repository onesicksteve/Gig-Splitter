// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'gig_model.dart';

class GigAdapter extends TypeAdapter<Gig> {
  @override
  final int typeId = 0;

  @override
  Gig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Gig()
      ..id = fields[0] as String
      ..venue = fields[1] as String
      ..address = fields[2] as String
      ..date = fields[3] as DateTime
      ..arrivalTime = fields[4] as DateTime?
      ..startTime = fields[5] as DateTime?
      ..finishTime = fields[6] as DateTime?
      ..fee = fields[7] as double
      ..deposit = fields[8] as double
      ..contactName = fields[9] as String
      ..contactPhone = fields[10] as String
      ..contactEmail = fields[11] as String
      ..setList = fields[12] as String
      ..notes = fields[13] as String
      ..equipmentNotes = fields[14] as String
      ..parkingNotes = fields[15] as String
      ..paRequired = fields[16] as bool
      ..accommodation = fields[17] as String
      ..statusIndex = fields[18] as int
      ..paymentStatusIndex = fields[19] as int
      ..createdAt = fields[20] as DateTime
      ..updatedAt = fields[21] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Gig obj) {
    writer
      ..writeByte(22)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.venue)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.arrivalTime)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.finishTime)
      ..writeByte(7)
      ..write(obj.fee)
      ..writeByte(8)
      ..write(obj.deposit)
      ..writeByte(9)
      ..write(obj.contactName)
      ..writeByte(10)
      ..write(obj.contactPhone)
      ..writeByte(11)
      ..write(obj.contactEmail)
      ..writeByte(12)
      ..write(obj.setList)
      ..writeByte(13)
      ..write(obj.notes)
      ..writeByte(14)
      ..write(obj.equipmentNotes)
      ..writeByte(15)
      ..write(obj.parkingNotes)
      ..writeByte(16)
      ..write(obj.paRequired)
      ..writeByte(17)
      ..write(obj.accommodation)
      ..writeByte(18)
      ..write(obj.statusIndex)
      ..writeByte(19)
      ..write(obj.paymentStatusIndex)
      ..writeByte(20)
      ..write(obj.createdAt)
      ..writeByte(21)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
