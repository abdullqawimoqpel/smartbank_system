import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../core/error/result.dart';

class ReportGenerationScreen extends StatefulWidget {
  const ReportGenerationScreen({super.key});

  @override
  State<ReportGenerationScreen> createState() => _ReportGenerationScreenState();
}

class _ReportGenerationScreenState extends State<ReportGenerationScreen> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = Responsive.isCompact(context);
    final pad = isCompact ? 16.0 : 20.0;

    if (!userProvider.isAdmin && !userProvider.isAuditor) {
      return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.translate('access_denied'))));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('reports_analytics'), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text(isDark),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReportCard(
              title: AppLocalizations.of(context)!.translate('user_balances_pdf'),
              description: AppLocalizations.of(context)!.translate('user_balances_pdf_desc'),
              icon: Icons.picture_as_pdf_rounded,
              color: Colors.redAccent,
              onTap: () async {
                setState(() => _isGenerating = true);
                final file = await userProvider.reportService.generateUserBalancesPDF(userProvider.allUsers);
                if (!context.mounted) return;
                setState(() => _isGenerating = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.translate('pdf_saved').replaceAll('{}', file.path))));
              },
            ),
            const SizedBox(height: 16),
            _buildReportCard(
              title: AppLocalizations.of(context)!.translate('transactions_excel'),
              description: AppLocalizations.of(context)!.translate('transactions_excel_desc'),
              icon: Icons.table_view_rounded,
              color: Colors.green,
              onTap: () async {
                setState(() => _isGenerating = true);
                final repository = Provider.of<AccountRepository>(context, listen: false);
                final allTxsResult = await repository.getAllSystemTransactions();
                final allTxs = allTxsResult.isSuccess ? allTxsResult.dataOrNull! : <Map<String, dynamic>>[];
                final file = await userProvider.reportService.generateTransactionsExcel(allTxs);
                if (!context.mounted) return;
                setState(() => _isGenerating = false);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.translate('excel_saved').replaceAll('{}', file.path))));
              },
            ),
            const SizedBox(height: 32),
            Text(AppLocalizations.of(context)!.translate('recent_transactions_overview'), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildTransactionPreview(userProvider, isDark),
          ],
        ),
      ),
      floatingActionButton: _isGenerating ? const CircularProgressIndicator() : null,
    );
  }

  Widget _buildReportCard({required String title, required String description, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionPreview(UserProvider userProvider, bool isDark) {
    final repository = Provider.of<AccountRepository>(context, listen: false);
    return FutureBuilder<Result<List<Map<String, dynamic>>>>(
      future: repository.getAllSystemTransactions(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isFailure) return const Center(child: CircularProgressIndicator());
        final txs = snapshot.data!.dataOrNull ?? [];
        if (txs.isEmpty) return Center(child: Text(AppLocalizations.of(context)!.translate('no_transactions')));

        return Container(
          decoration: BoxDecoration(
            color: AppColors.card(isDark),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border(isDark)),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: txs.length > 10 ? 10 : txs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final tx = txs[index];
              return ListTile(
                dense: true,
                title: Text(
                  tx['transactionText'],
                  style: const TextStyle(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${AppLocalizations.of(context)!.translate('my_account')}: ${tx['accountId']}',
                  style: const TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.info_outline, size: 16),
              );
            },
          ),
        );
      },
    );
  }
}
