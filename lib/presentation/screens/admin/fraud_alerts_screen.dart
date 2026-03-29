import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../../domain/entities/fraud_alert.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/error/result.dart';

class FraudAlertsScreen extends StatelessWidget {
  const FraudAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = Responsive.isCompact(context);
    final pad = isCompact ? 12.0 : 16.0;

    if (!userProvider.isAdmin && !userProvider.isAuditor) {
      return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.translate('access_denied'))));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('fraud_alerts'), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text(isDark),
      ),
      body: FutureBuilder<Result<List<FraudAlert>>>(
        future: userProvider.fraudService.getAlerts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final result = snapshot.data;
          if (result == null || result is Failure) {
            return Center(child: Text(result is Failure ? (result as Failure).message : 'Error loading alerts'));
          }

          final alerts = (result as Success<List<FraudAlert>>).data;
          if (alerts.isEmpty) return Center(child: Text(AppLocalizations.of(context)!.translate('no_fraud_alerts')));

          return ListView.builder(
            padding: EdgeInsets.all(pad),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return _AlertCard(alert: alert, isDark: isDark);
            },
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final FraudAlert alert;
  final bool isDark;

  const _AlertCard({required this.alert, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: alert.isResolved ? AppColors.card(isDark) : AppColors.danger.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: alert.isResolved ? AppColors.border(isDark) : AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  alert.reason,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.danger),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (alert.isResolved)
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${AppLocalizations.of(context)!.translate('my_account')}: ${alert.accountId}',
            style: TextStyle(fontSize: 12, color: AppColors.text(isDark)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text('Amount: \$${alert.amount}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('MM/dd HH:mm').format(alert.timestamp),
                  style: TextStyle(fontSize: 10, color: AppColors.muted(isDark)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!alert.isResolved && userProvider.isAdmin)
                TextButton(
                  onPressed: () {
                    if (alert.id != null) {
                      userProvider.fraudService.resolveAlert(alert.id!);
                      (context as Element).markNeedsBuild();
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.translate('resolve')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
