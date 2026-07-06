import '../features/gigs/data/gig_model.dart';

/// Web / unsupported-platform stub — all methods are no-ops.
class NotificationService {
  static final NotificationService _i = NotificationService._();
  factory NotificationService() => _i;
  NotificationService._();

  bool get isSupported => false;

  Future<void> init() async {}
  Future<bool> requestPermissions() async => false;
  Future<void> scheduleGigReminders(Gig gig) async {}
  Future<void> cancelGigReminders(String gigId) async {}
  Future<void> cancelAllReminders() async {}
}
