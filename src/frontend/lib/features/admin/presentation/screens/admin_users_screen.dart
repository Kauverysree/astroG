import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';

/// Admin screen: onboard a new astrologer tenant (per spec §17 & §4).
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bizCtrl    = TextEditingController();
  final _ownerCtrl  = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl  = TextEditingController();
  String _plan = 'Basic';
  bool _trial = true;
  bool _loading = false;

  static const _plans = ['Basic', 'Premium', 'Enterprise'];

  @override
  void dispose() {
    _bizCtrl.dispose(); _ownerCtrl.dispose(); _mobileCtrl.dispose(); _emailCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Astrologer "${_ownerCtrl.text.trim()}" created — connect backend to persist.'),
      backgroundColor: const Color(0xFF1D9E75),
      behavior: SnackBarBehavior.floating,
    ));
    _bizCtrl.clear(); _ownerCtrl.clear(); _mobileCtrl.clear(); _emailCtrl.clear();
    setState(() { _plan = 'Basic'; _trial = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0820),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Astrologer', style: GoogleFonts.notoSerif(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 4),
              Text('Creates a new tenant account with login credentials', style: TextStyle(fontSize: 12, color: Colors.white38)),
              const SizedBox(height: 24),

              _SectionLabel('Business Details'),
              const SizedBox(height: 10),
              _Field(ctrl: _bizCtrl, label: 'Business / Practice Name', hint: 'e.g. Sri Murugan Jothidam', icon: Icons.store_outlined,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 14),
              _Field(ctrl: _ownerCtrl, label: 'Astrologer Full Name', hint: "Owner's full name", icon: Icons.person_outline,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),

              const SizedBox(height: 22),
              _SectionLabel('Login Credentials'),
              const SizedBox(height: 10),
              _Field(ctrl: _mobileCtrl, label: 'Mobile Number (Login ID)', hint: '10-digit mobile',
                  icon: Icons.phone_outlined, type: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().length < 10) ? 'Enter valid mobile' : null),
              const SizedBox(height: 14),
              _Field(ctrl: _emailCtrl, label: 'Email (optional)', hint: 'astrologer@example.com',
                  icon: Icons.email_outlined, type: TextInputType.emailAddress, validator: (_) => null),

              const SizedBox(height: 22),
              _SectionLabel('Subscription Plan'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _plan,
                dropdownColor: const Color(0xFF1A0F2E),
                style: const TextStyle(color: Colors.white),
                decoration: _dec('Plan', Icons.workspace_premium_outlined),
                items: _plans.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => setState(() => _plan = v ?? _plan),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A0F2E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF2D1B69)),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Start with 14-day trial', style: TextStyle(color: Colors.white, fontSize: 14)),
                  subtitle: Text('Free access before billing starts', style: TextStyle(color: Colors.white38, fontSize: 12)),
                  value: _trial,
                  activeThumbColor: AppColors.gold,
                  onChanged: (v) => setState(() => _trial = v),
                ),
              ),

              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: const Color(0xFF0D0820),
                    disabledBackgroundColor: AppColors.gold.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  icon: _loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0D0820)))
                      : const Icon(Icons.check_rounded),
                  label: Text(_loading ? 'Creating…' : 'Create Astrologer Account'),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text('Default password: mobile@123 (astrologer changes on first login)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Colors.white24)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white38),
    prefixIcon: Icon(icon, color: AppColors.gold),
    filled: true,
    fillColor: const Color(0xFF1A0F2E),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.gold, width: 2)),
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.ctrl, required this.label, required this.hint, required this.icon,
      this.type = TextInputType.text, required this.validator});
  final TextEditingController ctrl;
  final String label, hint;
  final IconData icon;
  final TextInputType type;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white38),
        hintStyle: const TextStyle(color: Colors.white24),
        prefixIcon: Icon(icon, color: AppColors.gold),
        filled: true,
        fillColor: const Color(0xFF1A0F2E),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.gold, width: 2)),
        errorStyle: const TextStyle(color: Color(0xFFFF9B8A)),
      ),
      validator: validator,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: const TextStyle(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700, color: AppColors.gold));
}
