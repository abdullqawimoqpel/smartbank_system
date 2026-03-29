import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';

class ProjectInfoScreen extends StatelessWidget {
  const ProjectInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = Responsive.isCompact(context);
    final pagePadding = EdgeInsets.all(isCompact ? 16 : 24);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Project Showcase', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text(isDark),
      ),
      body: SingleChildScrollView(
        padding: pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(context, isDark),
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Project Objective', isDark),
            const SizedBox(height: 12),
            Text(
              'Smart Bank is a modular, secure, and multi-layered digital banking solution built with Flutter. It implements enterprise-standard security and role-based access control to demonstrate modern software engineering practices in Fintech.',
              style: GoogleFonts.inter(height: 1.6, color: AppColors.text(isDark).withOpacity(0.8)),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Core Technologies', isDark),
            const SizedBox(height: 16),
            _buildTechGrid(isDark),
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Enterprise Features', isDark),
            const SizedBox(height: 16),
            _buildFeatureList(isDark),
            const SizedBox(height: 40),
            _buildArchitectureCard(context, isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, bool isDark) {
    final isCompact = Responsive.isCompact(context);
    final iconSize = isCompact ? 40.0 : 48.0;
    final titleSize = Responsive.scale(context, 28, minFactor: 0.85, maxFactor: 1.0);
    final subtitleSize = Responsive.scale(context, 14, minFactor: 0.9, maxFactor: 1.0);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 24 : 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
            ? [Colors.blue.withOpacity(0.2), Colors.purple.withOpacity(0.2)]
            : [Colors.blue.withOpacity(0.1), Colors.purple.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            child: Icon(Icons.account_balance_rounded, color: Colors.white, size: iconSize),
          ),
          const SizedBox(height: 20),
          Text(
            'Smart Bank v1.0',
            style: GoogleFonts.inter(fontSize: titleSize, fontWeight: FontWeight.bold, color: AppColors.accent),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            'Next-Gen Digital Banking Solution',
            style: GoogleFonts.inter(fontSize: subtitleSize, color: Colors.grey, letterSpacing: 1.1),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, bool isDark) {
    final fontSize = Responsive.scale(context, 20, minFactor: 0.85, maxFactor: 1.0);
    return Text(
      title,
      style: GoogleFonts.inter(fontSize: fontSize, fontWeight: FontWeight.bold, color: AppColors.text(isDark)),
    );
  }

  Widget _buildTechGrid(bool isDark) {
    final techs = [
      {'name': 'Flutter', 'icon': Icons.flutter_dash_rounded},
      {'name': 'Provider', 'icon': Icons.cell_tower_rounded},
      {'name': 'SQLite', 'icon': Icons.storage_rounded},
      {'name': 'Clean Arch', 'icon': Icons.architecture_rounded},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        final count = isCompact ? 1 : 2;
        final aspect = isCompact ? 3.2 : 2.5;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: count,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: aspect,
          children: techs.map((t) => Container(
            decoration: BoxDecoration(
              color: AppColors.card(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(isDark)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(t['icon'] as IconData, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    t['name'] as String,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )).toList(),
        );
      },
    );
  }

  Widget _buildFeatureList(bool isDark) {
    final features = [
      'Role-Based Access Control (RBAC)',
      'SHA-256 Cloud-Grade Encryption',
      'Real-time Fraud Monitoring',
      'Professional Audit Logging',
      'Dynamic Multi-Currency Engine',
      'PDF & Excel Report Exports',
    ];

    return Column(
      children: features.map((f) => Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                f,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.text(isDark)),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildArchitectureCard(BuildContext context, bool isDark) {
    final isCompact = Responsive.isCompact(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 18 : 24),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.layers_rounded, color: Colors.blue),
              const SizedBox(width: 12),
              Text('Clean Architecture Design', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          _archStep('Domain', 'Entities, Repositories, Use Cases (Pure Dart)', true),
          _archStep('Data', 'SQLite Implementations, Services, Models', true),
          _archStep('Presentation', 'Flutter UI Components & Providers', false),
        ],
      ),
    );
  }

  Widget _archStep(String title, String desc, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            ),
            if (showLine)
              Container(width: 2, height: 40, color: Colors.blue.withOpacity(0.3)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14)),
              Text(desc, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}
