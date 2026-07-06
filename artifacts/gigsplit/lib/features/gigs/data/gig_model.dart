import 'package:hive_flutter/hive_flutter.dart';

part 'gig_model.g.dart';

/// Gig status values.
enum GigStatus { confirmed, awaiting, cancelled, paid }

/// Payment status values.
enum PaymentStatus { unpaid, depositPaid, paid }

/// Represents a single booked gig.
@HiveType(typeId: 0)
class Gig extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String venue;

  @HiveField(2)
  late String address;

  @HiveField(3)
  late DateTime date;

  @HiveField(4)
  late DateTime? arrivalTime;

  @HiveField(5)
  late DateTime? startTime;

  @HiveField(6)
  late DateTime? finishTime;

  @HiveField(7)
  late double fee;

  @HiveField(8)
  late double deposit;

  @HiveField(9)
  late String contactName;

  @HiveField(10)
  late String contactPhone;

  @HiveField(11)
  late String contactEmail;

  @HiveField(12)
  late String setList;

  @HiveField(13)
  late String notes;

  @HiveField(14)
  late String equipmentNotes;

  @HiveField(15)
  late String parkingNotes;

  @HiveField(16)
  late bool paRequired;

  @HiveField(17)
  late String accommodation;

  @HiveField(18)
  late int statusIndex; // GigStatus index

  @HiveField(19)
  late int paymentStatusIndex; // PaymentStatus index

  @HiveField(20)
  late DateTime createdAt;

  @HiveField(21)
  late DateTime updatedAt;

  // Transient helpers
  GigStatus get status => GigStatus.values[statusIndex];
  set status(GigStatus s) => statusIndex = s.index;

  PaymentStatus get paymentStatus => PaymentStatus.values[paymentStatusIndex];
  set paymentStatus(PaymentStatus s) => paymentStatusIndex = s.index;

  double get balanceRemaining {
    switch (paymentStatus) {
      case PaymentStatus.paid:
        return 0;
      case PaymentStatus.depositPaid:
        return fee - deposit;
      case PaymentStatus.unpaid:
        return fee;
    }
  }

  /// Days until this gig from today.
  int get daysUntil {
    final now = DateTime.now();
    final gigDay = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    return gigDay.difference(today).inDays;
  }

  bool get isPast => daysUntil < 0;
  bool get isToday => daysUntil == 0;
  bool get isUpcoming => daysUntil >= 0;

  Gig();

  factory Gig.create({
    required String id,
    required String venue,
    String address = '',
    required DateTime date,
    DateTime? arrivalTime,
    DateTime? startTime,
    DateTime? finishTime,
    double fee = 0,
    double deposit = 0,
    String contactName = '',
    String contactPhone = '',
    String contactEmail = '',
    String setList = '',
    String notes = '',
    String equipmentNotes = '',
    String parkingNotes = '',
    bool paRequired = false,
    String accommodation = '',
    GigStatus status = GigStatus.awaiting,
    PaymentStatus paymentStatus = PaymentStatus.unpaid,
  }) {
    final now = DateTime.now();
    return Gig()
      ..id = id
      ..venue = venue
      ..address = address
      ..date = date
      ..arrivalTime = arrivalTime
      ..startTime = startTime
      ..finishTime = finishTime
      ..fee = fee
      ..deposit = deposit
      ..contactName = contactName
      ..contactPhone = contactPhone
      ..contactEmail = contactEmail
      ..setList = setList
      ..notes = notes
      ..equipmentNotes = equipmentNotes
      ..parkingNotes = parkingNotes
      ..paRequired = paRequired
      ..accommodation = accommodation
      ..statusIndex = status.index
      ..paymentStatusIndex = paymentStatus.index
      ..createdAt = now
      ..updatedAt = now;
  }
}
