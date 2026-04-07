import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

class SmartScreen extends StatefulWidget {
  const SmartScreen({super.key});

  @override
  State<SmartScreen> createState() => _SmartScreenState();
}

class _SmartScreenState extends State<SmartScreen> {
  int _tab = 0;

  final _automations = [
    {
      'title': 'Turn ON All the Lights',
      'tasks': '1 task',
      'icons': ['⏰', '→', '☀️'],
      'enabled': true,
    },
    {
      'title': 'Go to Office',
      'tasks': '2 tasks',
      'icons': ['📍', '⏰', '→', '🕓', '🏷️'],
      'enabled': true,
    },
    {
      'title': 'Energy Saver Mode',
      'tasks': '2 tasks',
      'icons': ['💼', '→', '🛡️', '🔔'],
      'enabled': false,
    },
    {
      'title': 'Work Mode Activate',
      'tasks': '1 tasks',
      'icons': ['👆', '→', '🏷️'],
      'enabled': true,
    },
    {
      'title': 'Night Time Bliss',
      'tasks': '2 tasks',
      'icons': ['🌙', '→', '💡', '🎵'],
      'enabled': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Text('My Home',
                        style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    const Icon(Icons.keyboard_arrow_down, size: 22),
                  ]),
                  Row(children: [
                    const Icon(Icons.description_outlined,
                        color: Colors.black54, size: 26),
                    const SizedBox(width: 14),
                    const Icon(Icons.grid_view_rounded,
                        color: Colors.black54, size: 26),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  Expanded(child: _buildTab(0, 'Automation')),
                  Expanded(child: _buildTab(1, 'Tap-to-Run')),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            // Automation list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _automations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) => _automationCard(i),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey.shade400,
        backgroundColor: Colors.white,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Smart'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart_outlined_rounded), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Account'),
        ],
        onTap: (_) {},
      ),
    );
  }

  Widget _buildTab(int i, String label) {
    final sel = _tab == i;
    return GestureDetector(
      onTap: () => setState(() => _tab = i),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: sel ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: GoogleFonts.poppins(
                color: sel ? Colors.white : AppColors.textSecondary,
                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                fontSize: 14)),
      ),
    );
  }

  Widget _automationCard(int i) {
    final a = _automations[i];
    bool enabled = a['enabled'] as bool;
    final icons = a['icons'] as List<String>;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(a['title'] as String,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary)),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38, size: 22),
            ],
          ),
          const SizedBox(height: 4),
          Text(a['tasks'] as String,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              ...icons.map((e) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(e, style: const TextStyle(fontSize: 20)),
                  )),
              const Spacer(),
              Switch(
                value: enabled,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _automations[i]['enabled'] = v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
