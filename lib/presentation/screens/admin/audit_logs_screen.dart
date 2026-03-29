import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../../domain/entities/audit_log.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/error/result.dart';

class AuditLogsScreen extends StatelessWidget {
  const AuditLogsScreen({super.key});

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
        title: Text(AppLocalizations.of(context)!.translate('audit_logs'), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text(isDark),
      ),
      body: FutureBuilder<Result<List<AuditLog>>>(
        future: userProvider.auditService.getLogs(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final result = snapshot.data;
          if (result == null || result is Failure) {
            return Center(child: Text(result is Failure ? (result as Failure).message : 'Error loading logs'));
          }

          final logs = (result as Success<List<AuditLog>>).data;
          if (logs.isEmpty) return Center(child: Text(AppLocalizations.of(context)!.translate('no_audit_logs')));

          return ListView.separated(
            padding: EdgeInsets.all(pad),
            itemCount: logs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final log = logs[index];
              return ListTile(
                leading: const Icon(Icons.history_rounded, color: AppColors.accent),
                title: Text(
                  log.action.name.replaceAll('_', ' '),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${AppLocalizations.of(context)!.translate('target')}: ${log.details['targetUserId'] ?? 'N/A'}\n${AppLocalizations.of(context)!.translate('by')}: ${log.adminId ?? 'System'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  DateFormat('MM/dd HH:mm').format(log.timestamp),
                  style: TextStyle(fontSize: 10, color: AppColors.muted(isDark)),
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
