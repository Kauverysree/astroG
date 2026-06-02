import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';

class AdminTenantsScreen extends StatefulWidget {
  const AdminTenantsScreen({super.key});
  @override
  State<AdminTenantsScreen> createState() => _AdminTenantsScreenState();
}

class _AdminTenantsScreenState extends State<AdminTenantsScreen> {
  int _filter = 0;
  static const _filters = ['All', 'Active', 'Trial', 'Suspended'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0820),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tenants', style: GoogleFonts.notoSerif(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by name or mobile',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.gold),
                    filled: true,
                    fillColor: const Color(0xFF1A0F2E),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2D1B69))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.gold, width: 2)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ChoiceChip(
                      label: Text(_filters[i]),
                      selected: i == _filter,
                      selectedColor: AppColors.gold.withValues(alpha: 0.2),
                      backgroundColor: const Color(0xFF1A0F2E),
                      labelStyle: TextStyle(color: i == _filter ? AppColors.gold : Colors.white38, fontWeight: FontWeight.w600),
                      side: BorderSide(color: i == _filter ? AppColors.gold : const Color(0xFF2D1B69)),
                      onSelected: (_) => setState(() => _filter = i),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.store_outlined, size: 54, color: Color(0xFF2D1B69)),
                  const SizedBox(height: 12),
                  Text('No tenants yet', style: GoogleFonts.notoSerif(fontSize: 18, color: Colors.white54)),
                  const SizedBox(height: 6),
                  Text('Onboard astrologers from "Add User" tab', style: TextStyle(color: Colors.white38, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
