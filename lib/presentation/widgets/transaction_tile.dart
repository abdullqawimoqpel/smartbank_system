import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../../domain/entities/transaction.dart';

enum TransactionType { deposit, withdraw, transfer }

/// Styled transaction list item with type icon, amount, and time.
class TransactionTile extends StatelessWidget {
  final Transaction? transaction;
  final String? title;
  final String? subtitle;
  final String? avatarUrl;
  final TransactionType? type;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    this.title,
    this.subtitle,
    this.avatarUrl,
    this.type,
    this.onTap,
    this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final actualType = transaction != null
        ? (transaction!.amount >= 0
            ? TransactionType.deposit
            : (transaction!.type == 'withdraw' ? TransactionType.withdraw : TransactionType.transfer))
        : type!;

    final actualTitle = transaction != null
        ? (transaction!.description ?? (transaction!.amount >= 0 ? 'Deposit' : 'Withdrawal'))
        : title!;

    final actualSubtitle = transaction != null
        ? '${transaction!.timestamp.day}/${transaction!.timestamp.month}/${transaction!.timestamp.year}'
        : subtitle;

    final color = switch (actualType) {
      TransactionType.deposit => AppColors.success,
      TransactionType.withdraw => AppColors.danger,
      TransactionType.transfer => AppColors.info,
    };
    final icon = switch (actualType) {
      TransactionType.deposit => Icons.south_west_rounded,
      TransactionType.withdraw => Icons.north_east_rounded,
      TransactionType.transfer => Icons.swap_horiz_rounded,
    };
    final typeLabel = switch (actualType) {
      TransactionType.deposit => 'Deposit',
      TransactionType.withdraw => 'Withdraw',
      TransactionType.transfer => 'Transfer',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border(isDark),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon or Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(isDark ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: avatarUrl != null 
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(avatarUrl!, fit: BoxFit.cover),
                    )
                  : Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      actualTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text(isDark),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      actualSubtitle ?? typeLabel,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.subtext(isDark),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Type badge & Chevron
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(isDark ? 0.12 : 0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      typeLabel,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded,
                        color: AppColors.muted(isDark), size: 18),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
