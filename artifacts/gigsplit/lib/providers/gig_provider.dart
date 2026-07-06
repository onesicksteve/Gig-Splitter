import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../features/gigs/data/gig_model.dart';
import '../core/constants/app_constants.dart';
import '../services/notification_service.dart';
import '../services/widget_service.dart';

/// ViewModel / Provider for all gig data.
/// Uses Hive for local persistence.
class GigProvider extends ChangeNotifier {
  late Box<Gig> _box;
  final _uuid = const Uuid();

  List<Gig> _gigs = [];
  String _searchQuery = '';
  GigStatus? _statusFilter;
  SortOrder _sortOrder = SortOrder.dateAsc;

  List<Gig> get allGigs => _gigs;
  String get searchQuery => _searchQuery;
  GigStatus? get statusFilter => _statusFilter;
  SortOrder get sortOrder => _sortOrder;

  /// Filtered and sorted gigs for the Gigs list.
  List<Gig> get filteredGigs {
    var result = _gigs.where((g) {
      final q = _searchQuery.toLowerCase();
      if (q.isNotEmpty) {
        final match = g.venue.toLowerCase().contains(q) ||
            g.address.toLowerCase().contains(q) ||
            g.contactName.toLowerCase().contains(q) ||
            g.notes.toLowerCase().contains(q) ||
            g.setList.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_statusFilter != null && g.status != _statusFilter) return false;
      return true;
    }).toList();

    switch (_sortOrder) {
      case SortOrder.dateAsc:
        result.sort((a, b) => a.date.compareTo(b.date));
      case SortOrder.dateDesc:
        result.sort((a, b) => b.date.compareTo(a.date));
      case SortOrder.feeDesc:
        result.sort((a, b) => b.fee.compareTo(a.fee));
      case SortOrder.venueAsc:
        result.sort((a, b) => a.venue.compareTo(b.venue));
    }

    return result;
  }

  /// Upcoming gigs (today or later), sorted date ascending.
  List<Gig> get upcomingGigs {
    return _gigs
        .where((g) => g.isUpcoming && g.status != GigStatus.cancelled)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// The very next gig.
  Gig? get nextGig => upcomingGigs.isNotEmpty ? upcomingGigs.first : null;

  /// Gigs on a specific date.
  List<Gig> gigsOnDate(DateTime date) {
    return _gigs.where((g) => g.date.year == date.year &&
        g.date.month == date.month &&
        g.date.day == date.day).toList();
  }

  /// Gigs in a specific month.
  List<Gig> gigsInMonth(DateTime month) {
    return _gigs.where((g) =>
        g.date.year == month.year && g.date.month == month.month).toList();
  }

  // Money aggregates
  double get totalEarningsAllTime {
    return _gigs
        .where((g) => g.paymentStatus == PaymentStatus.paid)
        .fold(0.0, (sum, g) => sum + g.fee);
  }

  double get thisMonthEarnings {
    final now = DateTime.now();
    return _gigs
        .where((g) =>
            g.paymentStatus == PaymentStatus.paid &&
            g.date.month == now.month &&
            g.date.year == now.year)
        .fold(0.0, (sum, g) => sum + g.fee);
  }

  double get thisYearEarnings {
    final now = DateTime.now();
    return _gigs
        .where((g) =>
            g.paymentStatus == PaymentStatus.paid && g.date.year == now.year)
        .fold(0.0, (sum, g) => sum + g.fee);
  }

  double get totalOutstanding {
    return _gigs
        .where((g) =>
            g.status != GigStatus.cancelled &&
            g.paymentStatus != PaymentStatus.paid)
        .fold(0.0, (sum, g) => sum + g.balanceRemaining);
  }

  List<Gig> get unpaidGigs {
    return _gigs
        .where((g) =>
            g.status != GigStatus.cancelled &&
            g.paymentStatus != PaymentStatus.paid)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<Gig> get paidGigs {
    return _gigs
        .where((g) => g.paymentStatus == PaymentStatus.paid)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Monthly earnings map for the past 12 months.
  Map<String, double> get monthlyEarnings {
    final now = DateTime.now();
    final result = <String, double>{};
    for (int i = 11; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final key = '${m.year}-${m.month.toString().padLeft(2, '0')}';
      result[key] = 0;
    }
    for (final gig in _gigs) {
      if (gig.paymentStatus == PaymentStatus.paid) {
        final key =
            '${gig.date.year}-${gig.date.month.toString().padLeft(2, '0')}';
        if (result.containsKey(key)) {
          result[key] = (result[key] ?? 0) + gig.fee;
        }
      }
    }
    return result;
  }

  Future<void> init() async {
    _box = Hive.box<Gig>(AppConstants.gigsBox);
    _loadFromBox();
    _box.listenable().addListener(_loadFromBox);
    // Reschedule reminders for all upcoming gigs on startup.
    final svc = NotificationService();
    for (final gig in _box.values) {
      if (gig.isUpcoming) {
        svc.scheduleGigReminders(gig);
      }
    }
  }

  void _loadFromBox() {
    _gigs = _box.values.toList();
    _pushWidgetData();
    notifyListeners();
  }

  void _pushWidgetData() {
    WidgetService().update(
      upcomingGigs: upcomingGigs,
      monthlyEarnings: thisMonthEarnings,
      outstanding: totalOutstanding,
    );
  }

  Future<void> addGig(Gig gig) async {
    await _box.put(gig.id, gig);
    NotificationService().scheduleGigReminders(gig);
    notifyListeners();
  }

  Future<void> updateGig(Gig gig) async {
    gig.updatedAt = DateTime.now();
    await gig.save();
    NotificationService().scheduleGigReminders(gig);
    notifyListeners();
  }

  Future<void> deleteGig(String id) async {
    NotificationService().cancelGigReminders(id);
    await _box.delete(id);
    notifyListeners();
  }

  Gig? getGig(String id) => _box.get(id);

  String generateId() => _uuid.v4();

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setStatusFilter(GigStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSortOrder(SortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _sortOrder = SortOrder.dateAsc;
    notifyListeners();
  }
}

enum SortOrder { dateAsc, dateDesc, feeDesc, venueAsc }
