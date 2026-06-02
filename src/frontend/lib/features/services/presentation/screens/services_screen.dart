import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../bookings/presentation/screens/new_booking_screen.dart';

// ── Palette ───────────────────────────────────────────────────────────────────
const _kSaffron = AppColors.saffron;
const _kViolet  = Color(0xFF7C5CFF);
const _kEmerald = Color(0xFF2E9E6B);
const _kRose    = Color(0xFFE0457B);
const _kBlue    = Color(0xFF2D8FE0);
const _kGold    = AppColors.gold;
const _kOrange  = Color(0xFFFF7B54);
const _kTeal    = Color(0xFF00B4D8);

// ── Models ────────────────────────────────────────────────────────────────────
enum SvcCategory { astrology, poojaHomam }

class SvcDef {
  const SvcDef(this.name, this.nameTa, this.icon, this.color, this.category);
  final String name;
  final String nameTa;
  final IconData icon;
  final Color color;
  final SvcCategory category;
}

// ── Full 44-service catalog (SRS §4) ─────────────────────────────────────────
const kAllServices = <SvcDef>[
  // ── Astrology (24) ──────────────────────────────────────────────────────────
  SvcDef('Jadhagam Reading',        'ஜாதகம்',                 Icons.auto_awesome_rounded,         _kSaffron, SvcCategory.astrology),
  SvcDef('Prasannam',               'பிரசன்னம்',              Icons.help_center_rounded,           _kViolet,  SvcCategory.astrology),
  SvcDef('Marriage Matching',       'திருமண பொருத்தம்',      Icons.favorite_rounded,              _kRose,    SvcCategory.astrology),
  SvcDef('Bride & Groom Horoscope', 'மணமகன்/மணமகள் ஜாதகம்', Icons.people_rounded,                _kRose,    SvcCategory.astrology),
  SvcDef('Numerology',              'எண் கணிதம்',            Icons.looks_one_rounded,             _kViolet,  SvcCategory.astrology),
  SvcDef('Vastu Consultation',      'வாஸ்து',                 Icons.home_work_rounded,             _kEmerald, SvcCategory.astrology),
  SvcDef('Name Suggestion',         'பெயர் சூட்டல்',         Icons.drive_file_rename_outline,     _kBlue,    SvcCategory.astrology),
  SvcDef('Muhurtham',               'முகூர்த்தம்',            Icons.event_rounded,                 _kGold,    SvcCategory.astrology),
  SvcDef('Dosham Analysis',         'தோஷ ஆய்வு',             Icons.warning_rounded,               _kOrange,  SvcCategory.astrology),
  SvcDef('Pariharam',               'பரிகாரம்',               Icons.healing,                       _kTeal,    SvcCategory.astrology),
  SvcDef('Career Astrology',        'தொழில் ஜோதிடம்',        Icons.work_rounded,                  _kBlue,    SvcCategory.astrology),
  SvcDef('Business Astrology',      'வணிக ஜோதிடம்',          Icons.business_rounded,              _kEmerald, SvcCategory.astrology),
  SvcDef('Child Naming',            'குழந்தை பெயர்',          Icons.child_care,                    _kOrange,  SvcCategory.astrology),
  SvcDef('Property Consultation',   'சொத்து ஆலோசனை',         Icons.apartment_rounded,             _kEmerald, SvcCategory.astrology),
  SvcDef('Vehicle Purchase',        'வாகன வாங்கல்',           Icons.directions_car_rounded,        _kBlue,    SvcCategory.astrology),
  SvcDef('Education Astrology',     'கல்வி ஜோதிடம்',         Icons.school_rounded,                _kViolet,  SvcCategory.astrology),
  SvcDef('Health Astrology',        'உடல் நல ஜோதிடம்',       Icons.local_hospital_rounded,        _kEmerald, SvcCategory.astrology),
  SvcDef('Family Consultation',     'குடும்ப ஆலோசனை',        Icons.groups_rounded,                _kRose,    SvcCategory.astrology),
  SvcDef('Temple Consultation',     'கோவில் ஆலோசனை',         Icons.account_balance_rounded,       _kSaffron, SvcCategory.astrology),
  SvcDef('Nadi Astrology',          'நாடி ஜோதிடம்',           Icons.fingerprint,                   _kViolet,  SvcCategory.astrology),
  SvcDef('Palm Reading',            'கைரேகை',                 Icons.back_hand_rounded,             _kOrange,  SvcCategory.astrology),
  SvcDef('Tamil Astrology',         'தமிழ் ஜோதிடம்',         Icons.language_rounded,              _kSaffron, SvcCategory.astrology),
  SvcDef('Face Reading',            'முகம் பார்த்தல்',        Icons.face_rounded,                  _kRose,    SvcCategory.astrology),
  SvcDef('Spiritual Consultation',  'ஆன்மிக ஆலோசனை',        Icons.self_improvement,              _kViolet,  SvcCategory.astrology),

  // ── Pooja & Homam (20) ──────────────────────────────────────────────────────
  SvcDef('Ganapathy Homam',       'கணபதி ஹோமம்',          Icons.local_fire_department_rounded,   _kSaffron, SvcCategory.poojaHomam),
  SvcDef('Lakshmi Pooja',         'லட்சுமி பூஜை',          Icons.spa,                             _kGold,    SvcCategory.poojaHomam),
  SvcDef('Ayush Homam',           'ஆயுஷ் ஹோமம்',           Icons.favorite_border_rounded,         _kEmerald, SvcCategory.poojaHomam),
  SvcDef('Sudarshana Homam',      'சுதர்சன ஹோமம்',         Icons.whatshot_rounded,                _kOrange,  SvcCategory.poojaHomam),
  SvcDef('Navagraha Homam',       'நவகிரக ஹோமம்',          Icons.public_rounded,                  _kBlue,    SvcCategory.poojaHomam),
  SvcDef('House Warming Pooja',   'கிரஹப்பிரவேசம்',        Icons.house_rounded,                   _kEmerald, SvcCategory.poojaHomam),
  SvcDef('Bhoomi Pooja',          'பூமிபூஜை',              Icons.landscape_rounded,               _kEmerald, SvcCategory.poojaHomam),
  SvcDef('Vehicle Pooja',         'வாகன பூஜை',             Icons.drive_eta_rounded,               _kBlue,    SvcCategory.poojaHomam),
  SvcDef('Sathyanarayana Pooja',  'சத்யனாராயண பூஜை',      Icons.star_rounded,                    _kGold,    SvcCategory.poojaHomam),
  SvcDef('Marriage Rituals',      'திருமண சடங்கு',          Icons.celebration_rounded,             _kRose,    SvcCategory.poojaHomam),
  SvcDef('Seemantham',            'சீமந்தம்',               Icons.child_friendly,                  _kRose,    SvcCategory.poojaHomam),
  SvcDef('Naming Ceremony',       'நாமகரணம்',              Icons.badge,                           _kOrange,  SvcCategory.poojaHomam),
  SvcDef('Annual Rituals',        'ஆண்டு விழா',            Icons.calendar_today_rounded,          _kSaffron, SvcCategory.poojaHomam),
  SvcDef('Temple Rituals',        'கோவில் சடங்கு',          Icons.account_balance,                 _kSaffron, SvcCategory.poojaHomam),
  SvcDef('Rahu Ketu Pooja',       'ராகு கேது பூஜை',        Icons.nights_stay_rounded,             _kViolet,  SvcCategory.poojaHomam),
  SvcDef('Thila Homam',           'தில ஹோமம்',             Icons.local_fire_department,           _kOrange,  SvcCategory.poojaHomam),
  SvcDef('Amavasya Rituals',      'அமாவாசை சடங்கு',        Icons.dark_mode_rounded,               _kViolet,  SvcCategory.poojaHomam),
  SvcDef('Festival Poojas',       'திருவிழா பூஜை',          Icons.emoji_events_rounded,            _kGold,    SvcCategory.poojaHomam),
  SvcDef('Corporate Poojas',      'நிறுவன பூஜை',            Icons.business_center_rounded,         _kBlue,    SvcCategory.poojaHomam),
  SvcDef('Customized Rituals',    'சிறப்பு சடங்கு',         Icons.tune_rounded,                    _kTeal,    SvcCategory.poojaHomam),
];

// ── Screen ────────────────────────────────────────────────────────────────────
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _query     = '';
  int    _tab       = 0;     // 0=All  1=Astrology  2=Pooja & Homam
  bool   _moreAstro = false;
  bool   _morePooja = false;

  static const _initial = 6;

  List<SvcDef> _filtered(SvcCategory cat) {
    final q = _query.toLowerCase().trim();
    return kAllServices.where((s) {
      if (s.category != cat) return false;
      if (q.isEmpty)         return true;
      return s.name.toLowerCase().contains(q) || s.nameTa.contains(q);
    }).toList();
  }

  void _openDetail(SvcDef svc) {
    final lang = ref.read(langProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(svc: svc, lang: lang),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang      = ref.watch(langProvider);
    final searching = _query.isNotEmpty;
    final astro     = _filtered(SvcCategory.astrology);
    final pooja     = _filtered(SvcCategory.poojaHomam);
    final t         = context.tokens;

    final showAstro = _tab == 0 || _tab == 1;
    final showPooja = _tab == 0 || _tab == 2;

    final astroItems  = (searching || _moreAstro) ? astro : astro.take(_initial).toList();
    final poojaItems  = (searching || _morePooja) ? pooja : pooja.take(_initial).toList();
    final astroHidden = (!searching && !_moreAstro && astro.length > _initial) ? astro.length - _initial : 0;
    final poojaHidden = (!searching && !_morePooja && pooja.length > _initial) ? pooja.length - _initial : 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Search + category chips ────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: lang == 'ta' ? 'சேவை தேடுக…' : 'Search services…',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () => setState(() => _query = ''),
                            )
                          : null,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      _TabChip(
                        icon: Icons.grid_view_rounded,
                        label: lang == 'ta' ? 'அனைத்தும்' : 'All',
                        count: astro.length + pooja.length,
                        selected: _tab == 0,
                        color: AppColors.saffron,
                        onTap: () => setState(() => _tab = 0),
                      ),
                      const SizedBox(width: 10),
                      _TabChip(
                        icon: Icons.auto_awesome_rounded,
                        label: lang == 'ta' ? 'ஜோதிடம்' : 'Astrology',
                        count: astro.length,
                        selected: _tab == 1,
                        color: _kSaffron,
                        onTap: () => setState(() => _tab = 1),
                      ),
                      const SizedBox(width: 10),
                      _TabChip(
                        icon: Icons.local_fire_department_rounded,
                        label: lang == 'ta' ? 'பூஜை & ஹோமம்' : 'Pooja & Homam',
                        count: pooja.length,
                        selected: _tab == 2,
                        color: _kOrange,
                        onTap: () => setState(() => _tab = 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Astrology section ──────────────────────────────────────────
          if (showAstro && astro.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _SectionHeader(
                icon: Icons.auto_awesome_rounded,
                title: lang == 'ta' ? 'ஜோதிட சேவைகள்' : 'Astrology Services',
                count: astro.length,
                color: _kSaffron,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              sliver: SliverList.builder(
                itemCount: astroItems.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SvcCard(
                    svc: astroItems[i],
                    lang: lang,
                    onTap: () => _openDetail(astroItems[i]),
                  ).animate(delay: (i * 22).ms).fadeIn().slideX(begin: 0.06),
                ),
              ),
            ),
            if (astroHidden > 0)
              SliverToBoxAdapter(
                child: _ShowMoreBtn(
                  count: astroHidden,
                  lang: lang,
                  onTap: () => setState(() => _moreAstro = true),
                ),
              ),
          ],

          // ── Pooja & Homam section ──────────────────────────────────────
          if (showPooja && pooja.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _SectionHeader(
                icon: Icons.local_fire_department_rounded,
                title: lang == 'ta' ? 'பூஜை & ஹோமம்' : 'Pooja & Homam',
                count: pooja.length,
                color: _kOrange,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              sliver: SliverList.builder(
                itemCount: poojaItems.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SvcCard(
                    svc: poojaItems[i],
                    lang: lang,
                    onTap: () => _openDetail(poojaItems[i]),
                  ).animate(delay: (i * 22).ms).fadeIn().slideX(begin: 0.06),
                ),
              ),
            ),
            if (poojaHidden > 0)
              SliverToBoxAdapter(
                child: _ShowMoreBtn(
                  count: poojaHidden,
                  lang: lang,
                  onTap: () => setState(() => _morePooja = true),
                ),
              ),
          ],

          // ── Empty state ────────────────────────────────────────────────
          if (astro.isEmpty && pooja.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded, size: 52, color: t.muted),
                    const SizedBox(height: 12),
                    Text(
                      lang == 'ta' ? 'எந்த சேவையும் கிடைக்கவில்லை' : 'No services found',
                      style: TextStyle(color: t.muted, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ── Category tab chip ─────────────────────────────────────────────────────────
class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String   label;
  final int      count;
  final bool     selected;
  final Color    color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.13) : t.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.55) : t.cardBorder,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withValues(alpha: 0.14), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? color : t.muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? color : t.muted,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? color.withValues(alpha: 0.22)
                    : t.muted.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : t.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
  });
  final IconData icon;
  final String   title;
  final int      count;
  final Color    color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.08)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.22)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.notoSerif(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: context.scheme.onSurface,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.22)),
            ),
            child: Text(
              '$count',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Service list card ─────────────────────────────────────────────────────────
class _SvcCard extends StatelessWidget {
  const _SvcCard({required this.svc, required this.lang, required this.onTap});
  final SvcDef       svc;
  final String       lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t       = context.tokens;
    final name    = lang == 'ta' ? svc.nameTa : svc.name;
    final sub     = lang == 'ta' ? svc.name   : svc.nameTa;
    final lighter = Color.lerp(svc.color, Colors.white, 0.44)!;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: svc.color.withValues(alpha: 0.08),
        highlightColor: svc.color.withValues(alpha: 0.04),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // ── Gradient icon badge ──────────────────────────────────
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(
                    colors: [lighter, svc.color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: svc.color.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(svc.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),

              // ── Name + Tamil name ────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.onSurface,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      sub,
                      style: TextStyle(fontSize: 12, color: t.muted, height: 1.2),
                    ),
                  ],
                ),
              ),

              // ── Arrow badge ──────────────────────────────────────────
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: svc.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: svc.color.withValues(alpha: 0.18)),
                ),
                child: Icon(Icons.arrow_forward_ios_rounded, size: 13, color: svc.color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Show-more button ──────────────────────────────────────────────────────────
class _ShowMoreBtn extends StatelessWidget {
  const _ShowMoreBtn({required this.count, required this.lang, required this.onTap});
  final int          count;
  final String       lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = lang == 'ta'
        ? '$count மேலும் சேவைகள் காண்க'
        : 'Show $count more services';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.saffron,
          side: BorderSide(color: AppColors.saffron.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(double.infinity, 0),
        ),
        icon: const Icon(Icons.expand_more_rounded, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
    );
  }
}

// ── Service detail bottom sheet ───────────────────────────────────────────────
class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.svc, required this.lang});
  final SvcDef svc;
  final String lang;

  void _book(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => NewBookingScreen(preselectedService: svc.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t       = context.tokens;
    final name    = lang == 'ta' ? svc.nameTa : svc.name;
    final sub     = lang == 'ta' ? svc.name   : svc.nameTa;
    final lighter = Color.lerp(svc.color, Colors.white, 0.40)!;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // drag handle
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: t.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Large icon
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [lighter, svc.color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: svc.color.withValues(alpha: 0.38),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(svc.icon, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 16),

          Text(
            name,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSerif(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: context.scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: t.muted),
          ),
          const SizedBox(height: 10),

          // Category badge
          Container(
            margin: const EdgeInsets.only(bottom: 26),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: svc.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: svc.color.withValues(alpha: 0.22)),
            ),
            child: Text(
              svc.category == SvcCategory.astrology
                  ? (lang == 'ta' ? 'ஜோதிட சேவை' : 'Astrology Service')
                  : (lang == 'ta' ? 'பூஜை & ஹோமம்' : 'Pooja & Homam'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: svc.color,
              ),
            ),
          ),

          // Book Now
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _book(context),
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(
                lang == 'ta' ? 'இப்போது பதிவு செய்' : 'Book Now',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              lang == 'ta' ? 'மூடு' : 'Close',
              style: TextStyle(color: t.muted),
            ),
          ),
        ],
      ),
    );
  }
}
