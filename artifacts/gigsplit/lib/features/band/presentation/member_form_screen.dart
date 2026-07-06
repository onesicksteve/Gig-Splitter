import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/band_provider.dart';
import '../data/member_model.dart';

class MemberFormScreen extends StatefulWidget {
  final String? memberId;
  const MemberFormScreen({super.key, this.memberId});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name;
  late TextEditingController _instrument;
  late TextEditingController _phone;
  late TextEditingController _email;
  late TextEditingController _notes;
  MemberAvailability _availability = MemberAvailability.available;
  String _avatarColor = _kAvatarColors[0];

  static const List<String> _kAvatarColors = [
    '#7C5CFC', '#F87171', '#34D399', '#60A5FA',
    '#FBBF24', '#F472B6', '#A78BFA', '#34D3D3',
  ];
  bool _isEditing = false;
  bool _saving = false;
  BandMember? _existing;


  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _instrument = TextEditingController();
    _phone = TextEditingController();
    _email = TextEditingController();
    _notes = TextEditingController();
    if (widget.memberId != null) {
      _isEditing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadMember());
    }
  }

  void _loadMember() {
    final m = context.read<BandProvider>().getMember(widget.memberId!);
    if (m == null) return;
    _existing = m;
    setState(() {
      _name.text = m.name;
      _instrument.text = m.instrument;
      _phone.text = m.phone;
      _email.text = m.email;
      _notes.text = m.notes;
      _availability = m.availability;
      _avatarColor = m.avatarColor;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _instrument, _phone, _email, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = context.read<BandProvider>();

    if (_isEditing && _existing != null) {
      _existing!
        ..name = _name.text.trim()
        ..instrument = _instrument.text.trim()
        ..phone = _phone.text.trim()
        ..email = _email.text.trim()
        ..notes = _notes.text.trim()
        ..availability = _availability
        ..avatarColor = _avatarColor;
      await provider.updateMember(_existing!);
    } else {
      final member = BandMember.create(
        id: provider.generateId(),
        name: _name.text.trim(),
        instrument: _instrument.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        notes: _notes.text.trim(),
        availability: _availability,
        avatarColor: _avatarColor,
      );
      await provider.addMember(member);
    }

    if (mounted) context.pop();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Remove ${_name.text} from the band?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              style:
                  TextButton.styleFrom(foregroundColor: AppColors.cancelled),
              child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context
          .read<BandProvider>()
          .deleteMember(widget.memberId!);
      context.pop();
    }
  }

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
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
        title: Text(_isEditing ? 'Edit Member' : 'Add Member'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _confirmDelete,
              tooltip: 'Remove',
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(
                    _isEditing ? 'Save' : 'Add',
                    style: const TextStyle(
                        color: AppColors.accent, fontWeight: FontWeight.w700),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // Avatar colour picker
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor:
                        _hexToColor(_avatarColor).withOpacity(0.2),
                    child: Text(
                      _name.text.isNotEmpty
                          ? _name.text.trim().split(' ').map((p) => p[0]).take(2).join().toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: _hexToColor(_avatarColor),
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    children: _kAvatarColors.map((hex) {
                      final c = _hexToColor(hex);
                      final selected = hex == _avatarColor;
                      return GestureDetector(
                        onTap: () => setState(() => _avatarColor = hex),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: selected ? 36 : 30,
                          height: selected ? 36 : 30,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? Colors.white : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: selected
                                ? [BoxShadow(color: c.withOpacity(0.4), blurRadius: 8)]
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 350.ms),

            const SizedBox(height: 28),

            TextFormField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'Alex Johnson',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _instrument,
              decoration: const InputDecoration(
                labelText: 'Instrument / Role',
                hintText: 'Guitar, Drums, Vocals…',
                prefixIcon: Icon(Icons.music_note_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                hintText: '+44 7700 900000',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'alex@band.com',
                prefixIcon: Icon(Icons.email_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 24),

            Text('Availability',
                style: theme.textTheme.labelLarge
                    ?.copyWith(letterSpacing: 0.5)),
            const SizedBox(height: 12),
            _AvailabilitySelector(
              selected: _availability,
              onChanged: (a) => setState(() => _availability = a),
            ),

            const SizedBox(height: 24),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Anything useful to remember…',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 40),
                  child: Icon(Icons.notes_outlined, size: 20),
                ),
              ),
            ),
          ].animate(interval: 40.ms).fadeIn(duration: 250.ms),
        ),
      ),
    );
  }
}

class _AvailabilitySelector extends StatelessWidget {
  final MemberAvailability selected;
  final ValueChanged<MemberAvailability> onChanged;

  const _AvailabilitySelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final opts = [
      (MemberAvailability.available, 'Available', AppColors.available,
          Icons.check_circle_outline_rounded),
      (MemberAvailability.maybe, 'Maybe', AppColors.maybe,
          Icons.help_outline_rounded),
      (MemberAvailability.unavailable, 'Unavailable', AppColors.unavailable,
          Icons.cancel_outlined),
    ];

    return Row(
      children: opts.map((opt) {
        final (avail, label, color, icon) = opt;
        final isSelected = avail == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(avail),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.15)
                    : Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkSurface2
                        : AppColors.lightSurface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? color
                      : Theme.of(context).dividerColor,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(icon,
                      size: 22,
                      color:
                          isSelected ? color : Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isSelected ? color : null,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

