import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../../features/gigs/data/gig_model.dart';
import '../../features/band/data/member_model.dart';

/// Coloured pill badge for gig status.
class GigStatusBadge extends StatelessWidget {
  final GigStatus status;
  final bool compact;

  const GigStatusBadge({super.key, required this.status, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      GigStatus.confirmed => ('Confirmed', AppColors.confirmed),
      GigStatus.awaiting  => ('Awaiting', AppColors.awaiting),
      GigStatus.cancelled => ('Cancelled', AppColors.cancelled),
      GigStatus.paid      => ('Paid', AppColors.paid),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Coloured pill badge for payment status.
class PaymentBadge extends StatelessWidget {
  final PaymentStatus status;
  final bool compact;

  const PaymentBadge({super.key, required this.status, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      PaymentStatus.paid         => ('Paid', AppColors.confirmed),
      PaymentStatus.depositPaid  => ('Deposit Paid', AppColors.awaiting),
      PaymentStatus.unpaid       => ('Unpaid', AppColors.cancelled),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Coloured dot + label badge for availability.
class AvailabilityBadge extends StatelessWidget {
  final MemberAvailability availability;
  final bool compact;

  const AvailabilityBadge({
    super.key,
    required this.availability,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (availability) {
      MemberAvailability.available   => ('Available', AppColors.available),
      MemberAvailability.unavailable => ('Unavailable', AppColors.unavailable),
      MemberAvailability.maybe       => ('Maybe', AppColors.maybe),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
