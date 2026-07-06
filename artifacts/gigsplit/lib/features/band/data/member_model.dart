import 'package:hive_flutter/hive_flutter.dart';

part 'member_model.g.dart';

/// Availability status for a band member.
enum MemberAvailability { available, unavailable, maybe }

/// Represents a band member.
@HiveType(typeId: 1)
class BandMember extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String instrument;

  @HiveField(3)
  late String phone;

  @HiveField(4)
  late String email;

  @HiveField(5)
  late String notes;

  @HiveField(6)
  late int availabilityIndex; // MemberAvailability index

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  late DateTime updatedAt;

  @HiveField(9)
  late String avatarColor; // hex string for avatar background

  // Transient helpers
  MemberAvailability get availability => MemberAvailability.values[availabilityIndex];
  set availability(MemberAvailability a) => availabilityIndex = a.index;

  /// Returns initials from name (up to 2 chars).
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  BandMember();

  factory BandMember.create({
    required String id,
    required String name,
    String instrument = '',
    String phone = '',
    String email = '',
    String notes = '',
    MemberAvailability availability = MemberAvailability.available,
    String avatarColor = '#7C5CFC',
  }) {
    final now = DateTime.now();
    return BandMember()
      ..id = id
      ..name = name
      ..instrument = instrument
      ..phone = phone
      ..email = email
      ..notes = notes
      ..availabilityIndex = availability.index
      ..avatarColor = avatarColor
      ..createdAt = now
      ..updatedAt = now;
  }
}
