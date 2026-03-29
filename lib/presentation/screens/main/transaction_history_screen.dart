//import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
//import 'package:provider/provider.dart';
//import '../../providers/transaction_provider.dart';
//import '../../theme/app_colors.dart';
//import '../../theme/responsive.dart';
//import '../../widgets/transaction_tile.dart';
//import '../../../core/localization/app_localizations.dart';
//
//class TransactionHistoryScreen extends StatefulWidget {
//  const TransactionHistoryScreen({super.key});
//
//  @override
//  State<TransactionHistoryScreen> createState() =>
//      _TransactionHistoryScreenState();
//}
//
//class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
//  String _filterType = 'all';
//  String _searchQuery = '';
//  final _searchCtrl = TextEditingController();
//
//  @override
//  void dispose() {
//    _searchCtrl.dispose();
//    super.dispose();
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//    final transactionProvider = Provider.of<TransactionProvider>(context);
//    final isCompact = Responsive.isCompact(context);
//    final hPad = isCompact ? Spacing.lg : Spacing.xl;
//
//    final filtered = transactionProvider.transactions.where((t) {
//      bool matchType = true;
//      if (_filterType == 'deposit') matchType = t.contains('Deposited');
//      if (_filterType == 'withdraw') matchType = t.contains('Withdrew');
//      if (_filterType == 'transfer') matchType = t.contains('Transferred');
//
//      bool matchSearch = _searchQuery.isEmpty ||
//          t.toLowerCase().contains(_searchQuery.toLowerCase());
//
//      return matchType && matchSearch;
//    }).toList();
//
//    return Scaffold(
//      appBar: AppBar(
//        title: Text(AppLocalizations.of(context)!.translate('history'),
//            style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
//        automaticallyImplyLeading: false,
//      ),
//      body: Column(
//        children: [
//          // Search bar
//          Padding(
//            padding: EdgeInsets.fromLTRB(hPad, Spacing.sm, hPad, Spacing.xs),
//            child: TextField(
//              controller: _searchCtrl,
//              onChanged: (v) => setState(() => _searchQuery = v),
//              decoration: InputDecoration(
//                hintText: AppLocalizations.of(context)!.translate('search_transactions'),
//                prefixIcon:
//                    Icon(Icons.search_rounded, color: AppColors.muted(isDark)),
//                suffixIcon: _searchQuery.isNotEmpty
//                    ? IconButton(
//                        icon: Icon(Icons.close_rounded,
//                            color: AppColors.muted(isDark), size: 20),
//                        onPressed: () {
//                          _searchCtrl.clear();
//                          setState(() => _searchQuery = '');
//                        },
//                      )
//                    : null,
//              ),
//            ),
//          ),
//
//          // Filter chips
//          SingleChildScrollView(
//            scrollDirection: Axis.horizontal,
//            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: Spacing.md),
//            child: Row(
//              children: ['all', 'deposit', 'withdraw', 'transfer'].map((type) {
//                final isActive = _filterType == type;
//                return Padding(
//                  padding: const EdgeInsets.only(left: 8),
//                  child: GestureDetector(
//                    onTap: () => setState(() => _filterType = type),
//                    child: AnimatedContainer(
//                      duration: const Duration(milliseconds: 200),
//                      padding: const EdgeInsets.symmetric(
//                          horizontal: 14, vertical: 8),
//                      decoration: BoxDecoration(
//                        color: isActive
//                            ? AppColors.accent
//                            : AppColors.card(isDark),
//                        borderRadius: BorderRadius.circular(10),
//                        border: Border.all(
//                          color: isActive
//                              ? AppColors.accent
//                              : AppColors.border(isDark),
//                        ),
//                      ),
//                      child: Text(
//                        AppLocalizations.of(context)!.translate(type),
//                        style: GoogleFonts.inter(
//                          fontSize: 13,
//                          fontWeight: FontWeight.w600,
//                          color: isActive
//                              ? Colors.white
//                              : AppColors.text(isDark),
//                        ),
//                        maxLines: 1,
//                        overflow: TextOverflow.ellipsis,
//                      ),
//                    ),
//                  ),
//                );
//              }).toList(),
//            ),
//          ),
//
//          // Transaction list
//          Expanded(
//            child: filtered.isEmpty
//                ? Center(
//                    child: Column(
//                      mainAxisSize: MainAxisSize.min,
//                      children: [
//                        Icon(Icons.receipt_long_rounded,
//                            size: 48,
//                            color: AppColors.muted(isDark).withOpacity(0.4)),
//                        const SizedBox(height: 12),
//                        Text(
//                          AppLocalizations.of(context)!.translate('no_transactions'),
//                          style: GoogleFonts.inter(
//                            color: AppColors.subtext(isDark),
//                          ),
//                        ),
//                      ],
//                    ),
//                  )
//                : ListView.builder(
//                    padding: EdgeInsets.symmetric(horizontal: hPad),
//                    itemCount: filtered.length,
//                    itemBuilder: (_, idx) {
//                      final t = filtered[filtered.length - 1 - idx];
//                      TransactionType type;
//                      if (t.contains('Deposited')) {
//                        type = TransactionType.deposit;
//                      } else if (t.contains('Withdrew')) {
//                        type = TransactionType.withdraw;
//                      } else {
//                        type = TransactionType.transfer;
//                      }
//
//                      final display = _stripTimestamp(t);
//                      final time = _timeAgo(t, context);
//
//                      return TransactionTile(
//                        title: display,
//                        subtitle: time,
//                        type: type,
//                        onTap: () {
//                          Navigator.pushNamed(
//                            context,
//                            '/transaction_details',
//                            arguments: t,
//                          );
//                        },
//                      );
//                    },
//                  ),
//          ),
//        ],
//      ),
//    );
//  }
//
//  String _stripTimestamp(String t) {
//    final idx = t.indexOf(': ');
//    return idx == -1 ? t : t.substring(idx + 2);
//  }
//
//  String _timeAgo(String t, BuildContext context) {
//    final idx = t.indexOf(': ');
//    if (idx == -1) return '';
//    final ts = DateTime.tryParse(t.substring(0, idx));
//    if (ts == null) return '';
//    final diff = DateTime.now().difference(ts);
//    if (diff.inMinutes < 1) return AppLocalizations.of(context)!.translate('just_now');
//    if (diff.inMinutes < 60) return AppLocalizations.of(context)!.translate('mins_ago').replaceAll('{}', diff.inMinutes.toString());
//    if (diff.inHours < 24) return AppLocalizations.of(context)!.translate('hours_ago').replaceAll('{}', diff.inHours.toString());
//    return AppLocalizations.of(context)!.translate('days_ago').replaceAll('{}', diff.inDays.toString());
//  }
//}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/transaction_tile.dart';
import '../../../services/export_service.dart';
import '../../../generated/l10n.dart';
import '../../../domain/entities/transaction.dart';

/// شاشة عرض جميع معاملات المستخدم مع إمكانية التصدير والتصفية.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _filterType = 'all';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    // تحميل المعاملات إذا لم تكن محملة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider =
          Provider.of<AccountProvider>(context, listen: false);
      if (accountProvider.transactions.isEmpty &&
          accountProvider.currentAccount != null) {
        accountProvider.refreshTransactions();
      }
    });
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> all) {
    return all.where((tx) {
      if (_filterType != 'all' && tx.type != _filterType) return false;
      if (_startDate != null && tx.timestamp.isBefore(_startDate!))
        return false;
      if (_endDate != null && tx.timestamp.isAfter(_endDate!)) return false;
      return true;
    }).toList();
  }

  Future<void> _exportTransactions(String format) async {
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    if (accountProvider.currentAccount == null) return;

    setState(() => _isExporting = true);

    String? filePath;
    if (format == 'pdf') {
      filePath = await ExportService.exportToPdf(
        transactions: _getFilteredTransactions(accountProvider.transactions),
        account: accountProvider.currentAccount!,
        startDate: _startDate,
        endDate: _endDate,
      );
    } else {
      filePath = await ExportService.exportToExcel(
        transactions: _getFilteredTransactions(accountProvider.transactions),
        account: accountProvider.currentAccount!,
      );
    }

    setState(() => _isExporting = false);

    if (filePath != null) {
      await ExportService.shareFile(filePath);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Export failed'), backgroundColor: Colors.red),
      );
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Filter Transactions'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _filterType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All')),
                    DropdownMenuItem(value: 'deposit', child: Text('Deposit')),
                    DropdownMenuItem(
                        value: 'withdraw', child: Text('Withdraw')),
                    DropdownMenuItem(
                        value: 'transfer', child: Text('Transfer')),
                  ],
                  onChanged: (value) {
                    setStateDialog(() {
                      _filterType = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: _startDate != null
                      ? Text(_startDate!.toLocal().toString().split(' ')[0])
                      : null,
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _startDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setStateDialog(() {
                        _startDate = date;
                      });
                    }
                  },
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: _endDate != null
                      ? Text(_endDate!.toLocal().toString().split(' ')[0])
                      : null,
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setStateDialog(() {
                        _endDate = date;
                      });
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setStateDialog(() {
                    _filterType = 'all';
                    _startDate = null;
                    _endDate = null;
                  });
                },
                child: const Text('Clear'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _filterType = _filterType;
                    _startDate = _startDate;
                    _endDate = _endDate;
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final transactions = _getFilteredTransactions(accountProvider.transactions);
    final totalIncome = transactions
        .where((t) => t.amount > 0)
        .fold(0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.amount < 0)
        .fold(0, (sum, t) => sum + t.amount.abs());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _exportTransactions(value),
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'pdf', child: Text('Export as PDF')),
              PopupMenuItem(value: 'excel', child: Text('Export as Excel')),
            ],
          ),
        ],
      ),
      body: _isExporting
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ملخص سريع
                GlassCard(
                  margin: const EdgeInsets.all(16),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryItem(
                          'Total Income', totalIncome, Colors.green),
                      _buildSummaryItem(
                          'Total Expense', totalExpense, Colors.red),
                      _buildSummaryItem(
                          'Net',
                          totalIncome - totalExpense,
                          (totalIncome - totalExpense) >= 0
                              ? Colors.green
                              : Colors.red),
                    ],
                  ),
                ),
                Expanded(
                  child: transactions.isEmpty
                      ? const Center(child: Text('No transactions found'))
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: transactions.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            return TransactionTile(
                              transaction: transactions[index],
                              onTap: () {
                                // عرض تفاصيل المعاملة
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryItem(String label, int amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(
          '${amount >= 0 ? '+' : '-'}${amount.abs()} ${Provider.of<AccountProvider>(context, listen: false).currency.symbol}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
