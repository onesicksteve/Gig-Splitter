import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../features/gigs/data/gig_model.dart';

/// Full implementation for Android / iOS / macOS.
class NotificationService {
  static final NotificationService _i = NotificationService._();
  factory NotificationService() => _i;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channelId = 'gigsplit_reminders';
  static const _channelName = 'Gig Reminders';
  static const _channelDesc = 'Upcoming gig reminders from GigSplit';

  bool get isSupported => true;

  Future<void> init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _ready = true;
  }

  /// Ask the OS for notification permission (Android 13+ / iOS).
  Future<bool> requestPermissions() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final a = await android?.requestNotificationsPermission() ?? true;
    final i = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;
    return a && i;
  }

  /// Schedule a 24-hour-before reminder and a 7am day-of reminder.
  Future<void> scheduleGigReminders(Gig gig) async {
    await init();
    if (gig.status == GigStatus.cancelled) {
      await cancelGigReminders(gig.id);
      return;
    }

    await cancelGigReminders(gig.id);
    final now = tz.TZDateTime.now(tz.local);

    final startStr = gig.startTime != null
        ? '${_pad(gig.startTime!.hour)}:${_pad(gig.startTime!.minute)}'
        : '';

    // ── 24-hour reminder ───────────────────────────────────────────
    final remind24 = tz.TZDateTime.from(
      gig.date.subtract(const Duration(hours: 24)),
      tz.local,
    );
    if (remind24.isAfter(now)) {
      await _schedule(
        id: _id(gig.id, 0),
        title: '🎸 Gig Tomorrow — ${gig.venue}',
        body: startStr.isNotEmpty
            ? 'Showtime at $startStr. Sound check, set list, and all that jazz!'
            : 'Make sure your gear is packed and you\'re ready to rock!',
        when: remind24,
        payload: gig.id,
      );
    }

    // ── Day-of 7 am reminder ───────────────────────────────────────
    final dayOf7am = tz.TZDateTime(
      tz.local,
      gig.date.year,
      gig.date.month,
      gig.date.day,
      7,
    );
    if (dayOf7am.isAfter(now)) {
      await _schedule(
        id: _id(gig.id, 1),
        title: '🎵 Gig Day! — ${gig.venue}',
        body: startStr.isNotEmpty
            ? 'You\'re on at $startStr tonight. Have a great show!'
            : 'It\'s gig day! Break a leg.',
        when: dayOf7am,
        payload: gig.id,
      );
    }
  }

  /// Cancel all reminders for a given gig.
  Future<void> cancelGigReminders(String gigId) async {
    await _plugin.cancel(_id(gigId, 0));
    await _plugin.cancel(_id(gigId, 1));
  }

  Future<void> cancelAllReminders() async => _plugin.cancelAll();

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Stable int notification ID from a UUID gigId + slot offset (0 or 1).
  int _id(String gigId, int offset) {
    final hex = gigId.replaceAll('-', '').substring(0, 8);
    final n = int.parse(hex, radix: 16) % 999999;
    return n * 10 + offset;
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
