import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/bookings_provider.dart';
import '../../data/booking_model.dart';

class NewBookingScreen extends ConsumerStatefulWidget {
  const NewBookingScreen({super.key, this.preselectedService});
  final String? preselectedService;

  @override
  ConsumerState<NewBookingScreen> createState() => _NewBookingScreenState();
}

class _NewBookingScreenState extends ConsumerState<NewBookingScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _feeCtrl  = TextEditingController();
  final _notesCtrl = TextEditingController();

  static const _serviceOptions = [
    'Jadhagam',
    'Numerology',
    'Vastu',
    'Marriage Match',
    'Prasnam',
    'Muhurtham',
    'Palm Reading',
    'Dosham',
    'Career',
    'Business',
    'Name Suggestion',
    'Nadi Astrology',
    'Ganapathy Homam',
    'Lakshmi Pooja',
    'Navagraha Homam',
  ];

  static const _modes = ['In-person', 'Phone call', 'Video call'];

  final Set<String> _selectedServices = {};
  String _mode = 'In-person';
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  bool _paid = false;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedService != null &&
        _serviceOptions.contains(widget.preselectedService)) {
      _selectedServices.add(widget.preselectedService!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _feeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Please select at least one service'),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final dt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    ref.read(bookingsProvider.notifier).add(Booking(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          service: _selectedServices.join(', '),
          mode: _mode,
          dateTime: dt,
          fee: double.tryParse(_feeCtrl.text.trim()) ?? 0,
          notes: _notesCtrl.text.trim(),
          status: BookingStatus.confirmed,
          paid: _paid,
        ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Booking created for ${_nameCtrl.text.trim()}'),
      backgroundColor: context.tokens.positive,
      behavior: SnackBarBehavior.floating,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(ref.watch(langProvider));

    return Scaffold(
      appBar: AppBar(title: Text(l.newBooking)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _label(l.customerName),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: l.enterName,
                  prefixIcon: const Icon(Icons.person_outline, color: AppColors.saffron),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.required_ : null,
              ),

              _label(l.mobile),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: l.enterMobile,
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.saffron),
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? l.required_ : null,
              ),

              // ── Service chips — tap to select (green), multi-select ────
              _label(l.service),
              _ServiceChips(
                options: _serviceOptions,
                selected: _selectedServices,
                onToggle: (svc) => setState(() {
                  if (_selectedServices.contains(svc)) {
                    _selectedServices.remove(svc);
                  } else {
                    _selectedServices.add(svc);
                  }
                }),
              ),

              _label(l.mode),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in _modes)
                    ChoiceChip(
                      label: Text(m),
                      selected: _mode == m,
                      onSelected: (_) => setState(() => _mode = m),
                    ),
                ],
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Picker(
                      icon: Icons.calendar_today_outlined,
                      label: l.date,
                      value: '${_date.day}/${_date.month}/${_date.year}',
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Picker(
                      icon: Icons.schedule_outlined,
                      label: l.time,
                      value: _time.format(context),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),

              _label(l.fee),
              TextFormField(
                controller: _feeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: l.enterFee,
                  prefixIcon: const Icon(Icons.currency_rupee_rounded,
                      color: AppColors.saffron),
                ),
              ),

              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l.pick('Fee paid', 'கட்டணம் செலுத்தப்பட்டது'),
                  style: TextStyle(fontSize: 14, color: context.scheme.onSurface),
                ),
                value: _paid,
                onChanged: (v) => setState(() => _paid = v),
              ),

              _label(l.notes),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: InputDecoration(hintText: l.notesHint),
              ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(l.createBooking),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 16, 0, 8),
        child: Text(text,
            style: GoogleFonts.notoSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface)),
      );
}

// ── Service chips widget ───────────────────────────────────────────────────────
class _ServiceChips extends StatelessWidget {
  const _ServiceChips({
    required this.options,
    required this.selected,
    required this.onToggle,
  });
  final List<String> options;
  final Set<String> selected;
  final void Function(String) onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const kGreen = Color(0xFF1E8C5A);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final svc in options)
          GestureDetector(
            onTap: () => onToggle(svc),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: selected.contains(svc)
                    ? kGreen
                    : t.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected.contains(svc) ? kGreen : t.cardBorder,
                  width: selected.contains(svc) ? 1.5 : 1,
                ),
                boxShadow: selected.contains(svc)
                    ? [BoxShadow(
                        color: kGreen.withValues(alpha: 0.28),
                        blurRadius: 8, offset: const Offset(0, 3))]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected.contains(svc)) ...[
                    const Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    svc,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected.contains(svc)
                          ? Colors.white
                          : context.scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker(
      {required this.icon, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final String label, value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.04)
              : const Color(0xFFF2F3F8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.saffron, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 11, color: t.muted)),
                  Text(value,
                      style: TextStyle(
                          fontSize: 14,
                          color: context.scheme.onSurface,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
