import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../features/band/data/member_model.dart';
import '../core/constants/app_constants.dart';

/// ViewModel / Provider for band member data.
class BandProvider extends ChangeNotifier {
  late Box<BandMember> _box;
  final _uuid = const Uuid();

  List<BandMember> _members = [];
  String _searchQuery = '';

  List<BandMember> get allMembers => _members;

  List<BandMember> get filteredMembers {
    if (_searchQuery.isEmpty) return _members;
    final q = _searchQuery.toLowerCase();
    return _members.where((m) =>
        m.name.toLowerCase().contains(q) ||
        m.instrument.toLowerCase().contains(q) ||
        m.email.toLowerCase().contains(q) ||
        m.phone.contains(q)).toList();
  }

  int get availableCount =>
      _members.where((m) => m.availability == MemberAvailability.available).length;

  int get unavailableCount =>
      _members.where((m) => m.availability == MemberAvailability.unavailable).length;

  int get maybeCount =>
      _members.where((m) => m.availability == MemberAvailability.maybe).length;

  Future<void> init() async {
    _box = Hive.box<BandMember>(AppConstants.membersBox);
    _loadFromBox();
    _box.listenable().addListener(_loadFromBox);
  }

  void _loadFromBox() {
    _members = _box.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  Future<void> addMember(BandMember member) async {
    await _box.put(member.id, member);
    notifyListeners();
  }

  Future<void> updateMember(BandMember member) async {
    member.updatedAt = DateTime.now();
    await member.save();
    notifyListeners();
  }

  Future<void> deleteMember(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  BandMember? getMember(String id) => _box.get(id);

  String generateId() => _uuid.v4();

  String randomAvatarColor() {
    final colors = AppConstants.avatarColors;
    return colors[_members.length % colors.length];
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }
}
