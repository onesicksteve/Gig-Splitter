/// Web stub — home screen widgets are not supported on web.
class WidgetService {
  static final WidgetService _i = WidgetService._();
  factory WidgetService() => _i;
  WidgetService._();

  Future<void> update({
    required List<dynamic> upcomingGigs,
    required double monthlyEarnings,
    required double outstanding,
  }) async {}
}
