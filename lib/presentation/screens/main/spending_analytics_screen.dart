import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';

class SpendingAnalyticsScreen extends StatelessWidget {
  const SpendingAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transactionProvider = context.watch<TransactionProvider>();
    final trans = transactionProvider.transactions;
    final isCompact = Responsive.isCompact(context);
    final pagePadding = EdgeInsets.all(isCompact ? Spacing.lg : Spacing.xl);
    final chartHeight = isCompact ? 240.0 : 300.0;
    final titleSize = Responsive.scale(context, 18, minFactor: 0.85, maxFactor: 1.0);

    // Simulation of categories based on keywords
    int food = 0;
    int transfer = 0;
    int shopping = 0;
    int other = 0;

    for (var t in trans) {
      final text = t.toLowerCase();
      if (text.contains('food') || text.contains('restaurant')) {
        food++;
      } else if (text.contains('transfer') || text.contains('sent')) {
        transfer++;
      } else if (text.contains('shopping') || text.contains('buy')) {
        shopping++;
      } else {
        other++;
      }
    }

    // Default data if empty
    if (trans.isEmpty) {
      transfer = 5; food = 2; shopping = 3; other = 1;
    }

    final total = food + transfer + shopping + other;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('analytics'), 
          style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: pagePadding,
        child: Column(
          children: [
            Container(
              height: chartHeight,
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              padding: EdgeInsets.all(isCompact ? Spacing.lg : Spacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.pie_chart_rounded, size: isCompact ? 64 : 80, color: AppColors.accent.withOpacity(0.5)),
                   const SizedBox(height: 24),
                   Text(
                     AppLocalizations.of(context)!.translate('spending_overview'),
                     style: GoogleFonts.inter(
                       fontSize: titleSize,
                       fontWeight: FontWeight.w600,
                       color: AppColors.text(isDark),
                     ),
                   ),
                   const SizedBox(height: 8),
                   Text(
                     'Total Transactions: $total',
                     style: GoogleFonts.inter(
                       color: AppColors.muted(isDark),
                     ),
                   ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.xxxl),
            _buildLegendItem('Transfers', Colors.blue, transfer, isDark),
            _buildLegendItem('Food & Dining', Colors.green, food, isDark),
            _buildLegendItem('Shopping', Colors.orange, shopping, isDark),
            _buildLegendItem('Other', Colors.purple, other, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(width: 16, height: 16, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(color: AppColors.text(isDark)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            value.toString(),
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.text(isDark)),
          ),
        ],
      ),
    );
  }
}
