import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../features/gigs/data/gig_model.dart';

/// Pushes data to Android / iOS home screen widgets via home_widget.
class WidgetService {
  static final WidgetService _i = WidgetService._();
  factory WidgetService() => _i;
  WidgetService._();

  static const _pkg = 'com.gigsplit.gigsplit';

  Future<void> update({
    required List<Gig> upcomingGigs,
    required double monthlyEarnings,
    required double outstanding,
  }) async {
    final next = upcomingGigs.isNotEmpty ? upcomingGigs.first : null;
    final dateFmt = DateFormat('EEE d MMM');
    final moneyFmt = NumberFormat.currency(
        locale: 'en_GB', symbol: '£', decimalDigits: 0);

    // ── Next Gig widget data ────────────────────────────────────────
    await HomeWidget.saveWidgetData<String>(
        'next_gig_venue', next?.venue ?? 'No gigs booked');
    await HomeWidget.saveWidgetData<String>(
        'next_gig_date', next != null ? dateFmt.format(next.date) : '');
    String daysText = '';
    if (next != null) {
      final d = next.daysUntil;
      daysText = d == 0 ? 'Today!' : d == 1 ? 'Tomorrow' : '$d days to go';
    }
    await HomeWidget.saveWidgetData<String>('next_gig_days', daysText);

    // ── Earnings widget data ────────────────────────────────────────
    await HomeWidget.saveWidgetData<String>(
        'earnings_month', moneyFmt.format(monthlyEarnings));
    await HomeWidget.saveWidgetData<String>(
        'earnings_outstanding', moneyFmt.format(outstanding));

    // ── Trigger widget refreshes ────────────────────────────────────
    await HomeWidget.updateWidget(
      androidName: 'NextGigWidgetProvider',
      qualifiedAndroidName: '$_pkg.NextGigWidgetProvider',
    );
    await HomeWidget.updateWidget(
      androidName: 'EarningsWidgetProvider',
      qualifiedAndroidName: '$_pkg.EarningsWidgetProvider',
    );
  }
}
