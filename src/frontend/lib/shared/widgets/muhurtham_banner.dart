import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/i18n/app_lang.dart';
import '../../core/util/panchang.dart';

/// Panchang banner. Three pages: Good time · Muhurtham · Rahu Kalam.
/// Card shell is fully STATIC — only the centre text area slides via PageView.
class MuhurthamBanner extends ConsumerStatefulWidget {
  const MuhurthamBanner({super.key});
  @override
  ConsumerState<MuhurthamBanner> createState() => _MuhurthamBannerState();
}

class _MuhurthamBannerState extends ConsumerState<MuhurthamBanner> {
  late final PageController _pc;
  int _page = 0;
  late final _TickSvc _tick;

  @override
  void initState() {
    super.initState();
    _pc = PageController();
    _tick = _TickSvc(const Duration(seconds: 5), () {
      if (!mounted) return;
      final next = (_page + 1) % 3;
      _pc.animateToPage(next,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    })..start();
  }

  @override
  void dispose() {
    _tick.stop();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final l = L10n.of(lang);
    final en = lang != 'ta';
    final p = Panchang.today();

    final pages = <_PageData>[
      _PageData(
        icon: Icons.wb_sunny_rounded,
        iconColor: const Color(0xFF6FE0A8),
        title: l.goodTime,
        timeStr: fmtRange(p.goodTime),
        subtitle: en ? 'Auspicious morning window' : 'நல்ல காலை நேரம்',
      ),
      _PageData(
        icon: Icons.brightness_5_rounded,
        iconColor: const Color(0xFFFFD27A),
        title: l.muhurtham,
        timeStr: fmtRange(p.abhijit),
        subtitle: en ? 'Abhijit Muhurtham — midday' : 'அபிஜித் முகூர்த்தம்',
      ),
      _PageData(
        icon: Icons.do_not_disturb_on_rounded,
        iconColor: const Color(0xFFFF9B8A),
        title: l.badTime,
        timeStr: fmtRange(p.rahuKalam),
        subtitle: en ? 'Avoid important tasks' : 'முக்கியமான காரியங்களை தவிர்க்கவும்',
      ),
    ];

    final dateStr = p.fullDateStr;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: SizedBox(
        height: 72,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── STATIC dark-purple background (card never moves) ──────────
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF12103A), Color(0xFF1E1548), Color(0xFF231040)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // ── Stars (always visible) ─────────────────────────────────────
              const Positioned.fill(child: CustomPaint(painter: _StarPainter())),

              // ── Subtle mandala watermark ───────────────────────────────────
              Positioned(
                right: -6, top: -6,
                child: CustomPaint(
                  size: const Size(76, 76),
                  painter: _MandalaWatermark(),
                ),
              ),

              // ── Row: static icon (crossfades) │ sliding text PageView ──────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    // Left: icon crossfades per page, card stays put
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        key: ValueKey('ic_$_page'),
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pages[_page].iconColor.withValues(alpha: 0.15),
                          border: Border.all(
                              color: pages[_page].iconColor.withValues(alpha: 0.45)),
                        ),
                        child: Icon(pages[_page].icon,
                            color: pages[_page].iconColor, size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Right: ONLY this region slides — nothing outside it moves
                    Expanded(
                      child: PageView.builder(
                        controller: _pc,
                        itemCount: 3,
                        onPageChanged: (i) => setState(() => _page = i),
                        itemBuilder: (_, idx) {
                          final pg = pages[idx];
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(dateStr,
                                    style: GoogleFonts.notoSans(
                                        fontSize: 10.5,
                                        color: const Color(0xFFD9D2EA),
                                        letterSpacing: 0.2)),
                                const Spacer(),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(3, (k) {
                                    final on = k == idx;
                                    return AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      width: on ? 14 : 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(horizontal: 2),
                                      decoration: BoxDecoration(
                                        color: on ? pg.iconColor : Colors.white24,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    );
                                  }),
                                ),
                              ]),
                              const SizedBox(height: 3),
                              Row(children: [
                                Text(pg.title,
                                    style: GoogleFonts.notoSerif(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(pg.timeStr,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.notoSans(
                                          fontSize: 12.5,
                                          color: pg.iconColor.withValues(alpha: 0.9))),
                                ),
                              ]),
                              const SizedBox(height: 2),
                              Text(pg.subtitle,
                                  style: const TextStyle(
                                      fontSize: 10.5, color: Colors.white38),
                                  overflow: TextOverflow.ellipsis),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageData {
  const _PageData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.timeStr,
    required this.subtitle,
  });
  final IconData icon;
  final Color iconColor;
  final String title, timeStr, subtitle;
}

class _TickSvc {
  _TickSvc(this.interval, this.cb);
  final Duration interval;
  final VoidCallback cb;
  bool _on = false;
  void start() { _on = true; _run(); }
  void stop() => _on = false;
  void _run() => Future.delayed(interval, () { if (!_on) return; cb(); _run(); });
}

class _MandalaWatermark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final c = Offset(s.width / 2, s.height / 2);
    for (int r = 1; r <= 3; r++) { canvas.drawCircle(c, s.width * 0.14 * r, p); }
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * s.width * 0.14, c.dy + math.sin(a) * s.width * 0.14),
        Offset(c.dx + math.cos(a) * s.width * 0.42, c.dy + math.sin(a) * s.width * 0.42),
        p,
      );
    }
  }
  @override bool shouldRepaint(_) => false;
}

class _StarPainter extends CustomPainter {
  const _StarPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final rnd = math.Random(42);
    for (int i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
        rnd.nextDouble() * 0.9 + 0.2,
        Paint()..color = Colors.white.withValues(alpha: rnd.nextDouble() * 0.35 + 0.08),
      );
    }
  }
  @override bool shouldRepaint(_) => false;
}
