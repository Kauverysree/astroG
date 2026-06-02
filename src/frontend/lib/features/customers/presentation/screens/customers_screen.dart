import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/i18n/app_lang.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../bookings/application/bookings_provider.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(ref.watch(langProvider));
    final all = ref.watch(customersProvider);
    final list = _query.isEmpty
        ? all
        : all.where((c) => c.name.toLowerCase().contains(_query.toLowerCase()) || c.phone.contains(_query)).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l.pick('Search by name or mobile', 'பெயர் / எண் தேடல்'),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.saffron),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? _Empty(l: l)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final c = list[i];
                      final t = context.tokens;
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
                        child: Row(
                          children: [
                            Container(
                              width: 48, height: 48,
                              decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
                              child: Center(child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: context.scheme.onSurface)),
                                  const SizedBox(height: 2),
                                  Text(c.phone, style: TextStyle(fontSize: 12, color: t.muted)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(l.pick('${c.visits} visits', '${c.visits} முறை'), style: TextStyle(fontSize: 12, color: t.muted)),
                                const SizedBox(height: 4),
                                Text(c.lastService, style: const TextStyle(fontSize: 12, color: AppColors.saffron, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.l});
  final L10n l;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline_rounded, size: 56, color: t.muted),
          const SizedBox(height: 12),
          Text(l.pick('No customers yet', 'வாடிக்கையாளர்கள் இல்லை'), style: GoogleFonts.notoSerif(fontSize: 18, color: context.scheme.onSurface)),
          const SizedBox(height: 4),
          Text(l.pick('They appear here after a booking', 'பதிவுக்குப் பிறகு இங்கே தோன்றும்'), style: TextStyle(color: t.muted)),
        ],
      ),
    );
  }
}
