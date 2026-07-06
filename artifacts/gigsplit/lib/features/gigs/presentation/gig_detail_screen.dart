import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/extensions/currency_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../providers/gig_provider.dart';
import '../data/gig_model.dart';

class GigDetailScreen extends StatelessWidget {
  final String gigId;
  const GigDetailScreen({super.key, required this.gigId});

  @override
  Widget build(BuildContext context) {
    final gig = context.watch<GigProvider>().getGig(gigId);

    if (gig == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Gig not found')),
      );
    }

    return _GigDetailView(gig: gig);
  }
}

class _GigDetailView extends StatelessWidget {
  final Gig gig;
  const _GigDetailView({required this.gig});

  Color _statusColor() => switch (gig.status) {
        GigStatus.confirmed => AppColors.confirmed,
        GigStatus.awaiting  => AppColors.awaiting,
        GigStatus.cancelled => AppColors.cancelled,
        GigStatus.paid      => AppColors.paid,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor();

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero header ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/gigs/${gig.id}/edit'),
                tooltip: 'Edit',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context),
                tooltip: 'Delete',
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      statusColor.withOpacity(0.15),
                      isDark
                          ? AppColors.darkBackground
                          : AppColors.lightBackground,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            GigStatusBadge(status: gig.status),
                            const SizedBox(width: 8),
                            PaymentBadge(status: gig.paymentStatus),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(gig.venue, style: theme.textTheme.headlineMedium),
                        if (gig.address.isNotEmpty)
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 14,
                                  color: theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(gig.address,
                                    style: theme.textTheme.bodyMedium),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Date & Time ──────────────────────────────────
                _Section(
                  title: 'Date & Time',
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date',
                        value: gig.date.longDate,
                      ),
                      if (gig.arrivalTime != null)
                        _DetailRow(
                          icon: Icons.directions_walk_outlined,
                          label: 'Arrival',
                          value: gig.arrivalTime!.timeHm,
                        ),
                      if (gig.startTime != null)
                        _DetailRow(
                          icon: Icons.play_circle_outline,
                          label: 'Start',
                          value: gig.startTime!.timeHm,
                        ),
                      if (gig.finishTime != null)
                        _DetailRow(
                          icon: Icons.stop_circle_outlined,
                          label: 'Finish',
                          value: gig.finishTime!.timeHm,
                        ),
                    ],
                  ),
                ),

                // ── Money ────────────────────────────────────────
                _Section(
                  title: 'Payment',
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.attach_money_rounded,
                        label: 'Fee',
                        value: gig.fee.gbp,
                        valueColor: AppColors.accent,
                      ),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Deposit',
                        value: gig.deposit.gbp,
                      ),
                      _DetailRow(
                        icon: Icons.pending_outlined,
                        label: 'Balance Due',
                        value: gig.balanceRemaining.gbp,
                        valueColor: gig.balanceRemaining > 0
                            ? AppColors.cancelled
                            : AppColors.confirmed,
                      ),
                    ],
                  ),
                ),

                // ── Contact ──────────────────────────────────────
                if (gig.contactName.isNotEmpty ||
                    gig.contactPhone.isNotEmpty ||
                    gig.contactEmail.isNotEmpty)
                  _Section(
                    title: 'Contact',
                    child: Column(
                      children: [
                        if (gig.contactName.isNotEmpty)
                          _DetailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Name',
                            value: gig.contactName,
                          ),
                        if (gig.contactPhone.isNotEmpty)
                          _DetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Phone',
                            value: gig.contactPhone,
                            copyable: true,
                          ),
                        if (gig.contactEmail.isNotEmpty)
                          _DetailRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: gig.contactEmail,
                            copyable: true,
                          ),
                      ],
                    ),
                  ),

                // ── Notes ────────────────────────────────────────
                if (gig.setList.isNotEmpty)
                  _Section(
                    title: 'Set List',
                    child: _TextBlock(text: gig.setList),
                  ),

                if (gig.equipmentNotes.isNotEmpty)
                  _Section(
                    title: 'Equipment',
                    child: _TextBlock(text: gig.equipmentNotes),
                  ),

                if (gig.parkingNotes.isNotEmpty)
                  _Section(
                    title: 'Parking',
                    child: _TextBlock(text: gig.parkingNotes),
                  ),

                if (gig.accommodation.isNotEmpty)
                  _Section(
                    title: 'Accommodation',
                    child: _TextBlock(text: gig.accommodation),
                  ),

                if (gig.notes.isNotEmpty)
                  _Section(
                    title: 'Notes',
                    child: _TextBlock(text: gig.notes),
                  ),

                // ── Flags ────────────────────────────────────────
                _Section(
                  title: 'Details',
                  child: _DetailRow(
                    icon: gig.paRequired
                        ? Icons.speaker_rounded
                        : Icons.speaker_outlined,
                    label: 'PA Required',
                    value: gig.paRequired ? 'Yes' : 'No',
                    valueColor: gig.paRequired ? AppColors.accent : null,
                  ),
                ),

                // ── Mark paid / status buttons ───────────────────
                const SizedBox(height: 8),
                _StatusActions(gig: gig),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Gig'),
        content: Text('Delete "${gig.venue}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.cancelled),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<GigProvider>().deleteGig(gig.id);
      context.pop();
    }
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    letterSpacing: 0.8,
                  )),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: child,
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05);
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool copyable;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: copyable
            ? () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label copied')),
                );
              }
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(icon,
                  size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 14),
              Text(label, style: theme.textTheme.bodyMedium),
              const Spacer(),
              Flexible(
                child: Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: valueColor ??
                        (theme.brightness == Brightness.dark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                ),
              ),
              if (copyable) ...[
                const SizedBox(width: 8),
                Icon(Icons.copy_outlined,
                    size: 15, color: theme.colorScheme.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TextBlock extends StatelessWidget {
  final String text;
  const _TextBlock({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(text,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: null),
    );
  }
}

class _StatusActions extends StatelessWidget {
  final Gig gig;
  const _StatusActions({required this.gig});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GigProvider>();

    Future<void> updateStatus(GigStatus s) async {
      gig.status = s;
      await provider.updateGig(gig);
    }

    Future<void> updatePayment(PaymentStatus s) async {
      gig.paymentStatus = s;
      if (s == PaymentStatus.paid && gig.status != GigStatus.cancelled) {
        gig.status = GigStatus.paid;
      }
      await provider.updateGig(gig);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Update Status',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in GigStatus.values)
              ActionChip(
                label: Text(s.name[0].toUpperCase() + s.name.substring(1)),
                onPressed: gig.status == s ? null : () => updateStatus(s),
                backgroundColor: gig.status == s
                    ? _statusColor(s).withOpacity(0.2)
                    : null,
                side: BorderSide(
                  color: gig.status == s
                      ? _statusColor(s)
                      : Theme.of(context).dividerColor,
                ),
                labelStyle: TextStyle(
                  color: gig.status == s ? _statusColor(s) : null,
                  fontWeight: gig.status == s ? FontWeight.w700 : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Payment Status',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in PaymentStatus.values)
              ActionChip(
                label: Text(_paymentLabel(s)),
                onPressed: gig.paymentStatus == s ? null : () => updatePayment(s),
                backgroundColor: gig.paymentStatus == s
                    ? _paymentColor(s).withOpacity(0.2)
                    : null,
                side: BorderSide(
                  color: gig.paymentStatus == s
                      ? _paymentColor(s)
                      : Theme.of(context).dividerColor,
                ),
                labelStyle: TextStyle(
                  color: gig.paymentStatus == s ? _paymentColor(s) : null,
                  fontWeight:
                      gig.paymentStatus == s ? FontWeight.w700 : null,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Color _statusColor(GigStatus s) => switch (s) {
        GigStatus.confirmed => AppColors.confirmed,
        GigStatus.awaiting  => AppColors.awaiting,
        GigStatus.cancelled => AppColors.cancelled,
        GigStatus.paid      => AppColors.paid,
      };

  Color _paymentColor(PaymentStatus s) => switch (s) {
        PaymentStatus.paid        => AppColors.confirmed,
        PaymentStatus.depositPaid => AppColors.awaiting,
        PaymentStatus.unpaid      => AppColors.cancelled,
      };

  String _paymentLabel(PaymentStatus s) => switch (s) {
        PaymentStatus.paid        => 'Paid',
        PaymentStatus.depositPaid => 'Deposit Paid',
        PaymentStatus.unpaid      => 'Unpaid',
      };
}
