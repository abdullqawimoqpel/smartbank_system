import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final String transactionString;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionString,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = Responsive.isCompact(context);
    final pagePadding = isCompact ? 16.0 : 24.0;
    final cardPadding = isCompact ? 18.0 : 24.0;
    final iconSize = Responsive.scale(context, 64, minFactor: 0.85, maxFactor: 1.0);
    final titleSize = Responsive.scale(context, 18, minFactor: 0.85, maxFactor: 1.0);
    
    // Parse the transaction string
    // Format: "YYYY-MM-DD HH:MM:SS.mmm: Description"
    final splitIdx = transactionString.indexOf(': ');
    final timestampStr = splitIdx != -1 ? transactionString.substring(0, splitIdx) : '';
    final description = splitIdx != -1 ? transactionString.substring(splitIdx + 2) : transactionString;
    
    final dateTime = DateTime.tryParse(timestampStr) ?? DateTime.now();
    final dateValue = '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    final timeValue = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    // Determine type for icon/styling
    Color typeColor = AppColors.info;
    IconData typeIcon = Icons.swap_horiz_rounded;
    
    if (description.contains('Deposited')) {
      typeColor = AppColors.success;
      typeIcon = Icons.south_west_rounded;
    } else if (description.contains('Withdrew')) {
      typeColor = AppColors.danger;
      typeIcon = Icons.north_east_rounded;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('transaction_details'),
            style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(pagePadding),
        child: Column(
          children: [
            // Receipt header
            Container(
              padding: EdgeInsets.all(cardPadding),
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border(isDark)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(typeIcon, color: typeColor, size: iconSize * 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text(isDark),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.translate('completed_status'),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Divider(),
                  ),
                  _buildDetailRow(context, AppLocalizations.of(context)!.translate('date_label'), dateValue, isDark),
                  const SizedBox(height: 16),
                  _buildDetailRow(context, AppLocalizations.of(context)!.translate('time_label'), timeValue, isDark),
                  const SizedBox(height: 16),
                  _buildDetailRow(context, AppLocalizations.of(context)!.translate('status_label'), AppLocalizations.of(context)!.translate('completed_status'), isDark, valueColor: AppColors.success),
                  const SizedBox(height: 16),
                  _buildDetailRow(context, AppLocalizations.of(context)!.translate('reference_label'), '#${dateTime.millisecondsSinceEpoch.toString().substring(7)}', isDark),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Share button mockup
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share_rounded, size: 20),
                label: Text(AppLocalizations.of(context)!.translate('share')),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  side: BorderSide(color: AppColors.border(isDark)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, bool isDark, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.subtext(isDark),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.text(isDark),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
