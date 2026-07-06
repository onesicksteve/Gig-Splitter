import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/gig_provider.dart';
import '../data/gig_model.dart';

/// Add or edit a gig.
class GigFormScreen extends StatefulWidget {
  final String? gigId;
  final DateTime? initialDate;

  const GigFormScreen({super.key, this.gigId, this.initialDate});

  @override
  State<GigFormScreen> createState() => _GigFormScreenState();
}

class _GigFormScreenState extends State<GigFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _venue;
  late TextEditingController _address;
  late TextEditingController _fee;
  late TextEditingController _deposit;
  late TextEditingController _contactName;
  late TextEditingController _contactPhone;
  late TextEditingController _contactEmail;
  late TextEditingController _setList;
  late TextEditingController _notes;
  late TextEditingController _equipmentNotes;
  late TextEditingController _parkingNotes;
  late TextEditingController _accommodation;

  DateTime _date = DateTime.now();
  DateTime? _arrivalTime;
  DateTime? _startTime;
  DateTime? _finishTime;
  GigStatus _status = GigStatus.awaiting;
  PaymentStatus _paymentStatus = PaymentStatus.unpaid;
  bool _paRequired = false;

  bool _isEditing = false;
  bool _saving = false;
  Gig? _existingGig;

  @override
  void initState() {
    super.initState();
    _venue = TextEditingController();
    _address = TextEditingController();
    _fee = TextEditingController();
    _deposit = TextEditingController();
    _contactName = TextEditingController();
    _contactPhone = TextEditingController();
    _contactEmail = TextEditingController();
    _setList = TextEditingController();
    _notes = TextEditingController();
    _equipmentNotes = TextEditingController();
    _parkingNotes = TextEditingController();
    _accommodation = TextEditingController();

    if (widget.initialDate != null) {
      _date = widget.initialDate!;
    }

    if (widget.gigId != null) {
      _isEditing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadGig());
    }
  }

  void _loadGig() {
    final gig = context.read<GigProvider>().getGig(widget.gigId!);
    if (gig == null) return;
    _existingGig = gig;
    setState(() {
      _venue.text = gig.venue;
      _address.text = gig.address;
      _fee.text = gig.fee > 0 ? gig.fee.toStringAsFixed(2) : '';
      _deposit.text = gig.deposit > 0 ? gig.deposit.toStringAsFixed(2) : '';
      _contactName.text = gig.contactName;
      _contactPhone.text = gig.contactPhone;
      _contactEmail.text = gig.contactEmail;
      _setList.text = gig.setList;
      _notes.text = gig.notes;
      _equipmentNotes.text = gig.equipmentNotes;
      _parkingNotes.text = gig.parkingNotes;
      _accommodation.text = gig.accommodation;
      _date = gig.date;
      _arrivalTime = gig.arrivalTime;
      _startTime = gig.startTime;
      _finishTime = gig.finishTime;
      _status = gig.status;
      _paymentStatus = gig.paymentStatus;
      _paRequired = gig.paRequired;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _venue, _address, _fee, _deposit, _contactName, _contactPhone,
      _contactEmail, _setList, _notes, _equipmentNotes, _parkingNotes,
      _accommodation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<GigProvider>();
    final fee = double.tryParse(_fee.text.replaceAll('£', '').trim()) ?? 0;
    final deposit =
        double.tryParse(_deposit.text.replaceAll('£', '').trim()) ?? 0;

    if (_isEditing && _existingGig != null) {
      _existingGig!
        ..venue = _venue.text.trim()
        ..address = _address.text.trim()
        ..date = _date
        ..arrivalTime = _arrivalTime
        ..startTime = _startTime
        ..finishTime = _finishTime
        ..fee = fee
        ..deposit = deposit
        ..contactName = _contactName.text.trim()
        ..contactPhone = _contactPhone.text.trim()
        ..contactEmail = _contactEmail.text.trim()
        ..setList = _setList.text.trim()
        ..notes = _notes.text.trim()
        ..equipmentNotes = _equipmentNotes.text.trim()
        ..parkingNotes = _parkingNotes.text.trim()
        ..accommodation = _accommodation.text.trim()
        ..status = _status
        ..paymentStatus = _paymentStatus
        ..paRequired = _paRequired;
      await provider.updateGig(_existingGig!);
    } else {
      final gig = Gig.create(
        id: provider.generateId(),
        venue: _venue.text.trim(),
        address: _address.text.trim(),
        date: _date,
        arrivalTime: _arrivalTime,
        startTime: _startTime,
        finishTime: _finishTime,
        fee: fee,
        deposit: deposit,
        contactName: _contactName.text.trim(),
        contactPhone: _contactPhone.text.trim(),
        contactEmail: _contactEmail.text.trim(),
        setList: _setList.text.trim(),
        notes: _notes.text.trim(),
        equipmentNotes: _equipmentNotes.text.trim(),
        parkingNotes: _parkingNotes.text.trim(),
        accommodation: _accommodation.text.trim(),
        status: _status,
        paymentStatus: _paymentStatus,
        paRequired: _paRequired,
      );
      await provider.addGig(gig);
    }

    if (mounted) context.pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<DateTime?> _pickTime(BuildContext context, DateTime? existing) async {
    final now = existing ?? DateTime.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (picked == null) return null;
    return DateTime(_date.year, _date.month, _date.day,
        picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title:
            Text(_isEditing ? 'Edit Gig' : 'New Gig'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(_isEditing ? 'Save' : 'Add',
                    style: const TextStyle(
                        color: AppColors.accent, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            // ── Venue ──────────────────────────────────────────────
            _FormSection(
              title: 'Venue',
              children: [
                _Field(
                  controller: _venue,
                  label: 'Venue Name',
                  hint: 'The Fleece, Bristol',
                  icon: Icons.location_city_outlined,
                  required: true,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _address,
                  label: 'Address',
                  hint: '12 St Thomas St, Bristol BS1 6JJ',
                  icon: Icons.map_outlined,
                  maxLines: 2,
                ),
              ],
            ),

            // ── Date & Time ────────────────────────────────────────
            _FormSection(
              title: 'Date & Time',
              children: [
                _TappableField(
                  label: 'Date',
                  icon: Icons.calendar_today_outlined,
                  value: '${_date.day} ${_monthName(_date.month)} ${_date.year}',
                  onTap: _pickDate,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TappableField(
                        label: 'Arrival',
                        icon: Icons.directions_walk_outlined,
                        value: _arrivalTime != null
                            ? _timeStr(_arrivalTime!)
                            : 'Optional',
                        onTap: () async {
                          final t = await _pickTime(context, _arrivalTime);
                          if (t != null) setState(() => _arrivalTime = t);
                        },
                        dimmed: _arrivalTime == null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TappableField(
                        label: 'Start',
                        icon: Icons.play_circle_outline,
                        value: _startTime != null
                            ? _timeStr(_startTime!)
                            : 'Optional',
                        onTap: () async {
                          final t = await _pickTime(context, _startTime);
                          if (t != null) setState(() => _startTime = t);
                        },
                        dimmed: _startTime == null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TappableField(
                        label: 'Finish',
                        icon: Icons.stop_circle_outlined,
                        value: _finishTime != null
                            ? _timeStr(_finishTime!)
                            : 'Optional',
                        onTap: () async {
                          final t = await _pickTime(context, _finishTime);
                          if (t != null) setState(() => _finishTime = t);
                        },
                        dimmed: _finishTime == null,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // ── Payment ────────────────────────────────────────────
            _FormSection(
              title: 'Payment',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        controller: _fee,
                        label: 'Fee (£)',
                        hint: '0.00',
                        icon: Icons.attach_money_rounded,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Field(
                        controller: _deposit,
                        label: 'Deposit (£)',
                        hint: '0.00',
                        icon: Icons.payments_outlined,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SegmentedRow<PaymentStatus>(
                  label: 'Payment Status',
                  values: PaymentStatus.values,
                  selected: _paymentStatus,
                  labelOf: (s) => switch (s) {
                    PaymentStatus.unpaid => 'Unpaid',
                    PaymentStatus.depositPaid => 'Deposit',
                    PaymentStatus.paid => 'Paid',
                  },
                  onChanged: (s) => setState(() => _paymentStatus = s),
                ),
              ],
            ),

            // ── Status ─────────────────────────────────────────────
            _FormSection(
              title: 'Status',
              children: [
                _SegmentedRow<GigStatus>(
                  label: 'Gig Status',
                  values: GigStatus.values,
                  selected: _status,
                  labelOf: (s) => s.name[0].toUpperCase() + s.name.substring(1),
                  onChanged: (s) => setState(() => _status = s),
                ),
              ],
            ),

            // ── Contact ────────────────────────────────────────────
            _FormSection(
              title: 'Contact',
              children: [
                _Field(
                  controller: _contactName,
                  label: 'Contact Name',
                  hint: 'Jane Smith',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _contactPhone,
                  label: 'Phone',
                  hint: '+44 7700 900000',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _contactEmail,
                  label: 'Email',
                  hint: 'booking@venue.co.uk',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),

            // ── Notes ──────────────────────────────────────────────
            _FormSection(
              title: 'Notes',
              children: [
                _Field(
                  controller: _setList,
                  label: 'Set List',
                  hint: 'Song 1, Song 2…',
                  icon: Icons.queue_music_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _equipmentNotes,
                  label: 'Equipment Notes',
                  hint: 'Bring DI box, 2x guitar stands…',
                  icon: Icons.speaker_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _parkingNotes,
                  label: 'Parking Notes',
                  hint: 'Car park at rear, code 1234',
                  icon: Icons.local_parking_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _accommodation,
                  label: 'Accommodation',
                  hint: 'Premier Inn Bristol, room booked',
                  icon: Icons.hotel_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _Field(
                  controller: _notes,
                  label: 'General Notes',
                  hint: 'Anything else worth noting…',
                  icon: Icons.notes_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                _SwitchRow(
                  label: 'PA Required',
                  icon: Icons.speaker_rounded,
                  value: _paRequired,
                  onChanged: (v) => setState(() => _paRequired = v),
                ),
              ],
            ),
          ].animate(interval: 40.ms).fadeIn(duration: 250.ms).slideY(begin: 0.05),
        ),
      ),
    );
  }

  String _timeStr(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _monthName(int m) => const [
        '', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ][m];
}

// ── Form building blocks ──────────────────────────────────────────────────────

class _FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _FormSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.5,
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool required;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }
}

class _TappableField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;
  final bool dimmed;

  const _TappableField({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, size: 16,
                    color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    value,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: dimmed ? FontWeight.w400 : FontWeight.w600,
                      color: dimmed
                          ? theme.colorScheme.onSurfaceVariant
                          : (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedRow<T> extends StatelessWidget {
  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  const _SegmentedRow({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: values.map((v) {
              final isSelected = v == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(labelOf(v)),
                  selected: isSelected,
                  onSelected: (_) => onChanged(v),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
