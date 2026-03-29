//import 'dart:async';
//import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
//import 'package:provider/provider.dart';
//import '../../providers/user_provider.dart';
//import '../../theme/app_colors.dart';
//import '../../theme/responsive.dart';
//import '../../../domain/entities/currency.dart';
//import '../../../domain/entities/user.dart';
//import '../../../domain/repositories/account_repository.dart';
//import '../../../core/localization/app_localizations.dart';
//
//class AdminDashboardScreen extends StatefulWidget {
//  const AdminDashboardScreen({super.key});
//
//  @override
//  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
//}
//
//class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
//  Timer? _timer;
//  int _totalTransactions = 0;
//
//  @override
//  void initState() {
//    super.initState();
//    WidgetsBinding.instance.addPostFrameCallback((_) {
//      _loadData();
//      _timer = Timer.periodic(const Duration(seconds: 30), (timer) => _loadData());
//    });
//  }
//
//  @override
//  void dispose() {
//    _timer?.cancel();
//    super.dispose();
//  }
//
//  Future<void> _loadData() async {
//    final userProvider = context.read<UserProvider>();
//    final repository = context.read<AccountRepository>();
//
//    await userProvider.loadAllUsers();
//    final count = await repository.getAllTransactionsCount();
//
//    if (mounted) {
//      setState(() {
//        _totalTransactions = count;
//      });
//    }
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//    final userProvider = context.watch<UserProvider>();
//    final width = MediaQuery.sizeOf(context).width;
//    final isNarrow = width < 360;
//    final statCrossAxis = isNarrow ? 1 : 2;
//    final menuCrossAxis = isNarrow ? 2 : 3;
//    final statAspect = isNarrow ? 2.6 : 1.3;
//
//    if (!userProvider.isAdmin && !userProvider.isAuditor) {
//      return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.translate('access_denied'))));
//    }
//
//    // Calculate statistics
//    final totalUsers = userProvider.allUsers.length;
//    int totalAccounts = 0;
//    double totalBalanceUSD = 0;
//    Map<Currency, double> currencyDist = {for (var c in Currency.values) c: 0};
//
//    for (var user in userProvider.allUsers) {
//      totalAccounts += user.accounts.length;
//      for (var acc in user.accounts) {
//        currencyDist[acc.currency] = (currencyDist[acc.currency] ?? 0) + 1;
//        if (acc.currency == Currency.USD) {
//          totalBalanceUSD += acc.balance;
//        } else if (acc.currency == Currency.SAR) {
//          totalBalanceUSD += (acc.balance / 3.75);
//        } else if (acc.currency == Currency.EUR) {
//          totalBalanceUSD += (acc.balance / 0.92);
//        } else {
//          totalBalanceUSD += acc.balance;
//        }
//      }
//    }
//
//    return Scaffold(
//      appBar: AppBar(
//        title: Text(AppLocalizations.of(context)!.translate('admin_dashboard'), style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
//        centerTitle: true,
//      ),
//      body: RefreshIndicator(
//        onRefresh: _loadData,
//        child: SingleChildScrollView(
//          padding: const EdgeInsets.all(Spacing.xl),
//          physics: const AlwaysScrollableScrollPhysics(),
//          child: Column(
//            crossAxisAlignment: CrossAxisAlignment.start,
//            children: [
//              _buildSectionTitle(AppLocalizations.of(context)!.translate('system_overview'), isDark),
//              const SizedBox(height: Spacing.lg),
//              GridView.count(
//                shrinkWrap: true,
//                physics: const NeverScrollableScrollPhysics(),
//                crossAxisCount: statCrossAxis,
//                crossAxisSpacing: Spacing.lg,
//                mainAxisSpacing: Spacing.lg,
//                childAspectRatio: statAspect,
//                children: [
//                  _StatCard(title: AppLocalizations.of(context)!.translate('total_users'), value: totalUsers.toString(), icon: Icons.people_rounded, color: Colors.blue, isDark: isDark),
//                  _StatCard(title: AppLocalizations.of(context)!.translate('total_accounts'), value: totalAccounts.toString(), icon: Icons.account_balance_rounded, color: Colors.orange, isDark: isDark),
//                  _StatCard(title: AppLocalizations.of(context)!.translate('system_balance'), value: '\$${totalBalanceUSD.toStringAsFixed(0)}', icon: Icons.monetization_on_rounded, color: Colors.green, isDark: isDark),
//                  _StatCard(title: AppLocalizations.of(context)!.translate('history'), value: _totalTransactions.toString(), icon: Icons.history_rounded, color: Colors.purple, isDark: isDark),
//                ],
//              ),
//              const SizedBox(height: Spacing.xxxl),
//
//              _buildSectionTitle(AppLocalizations.of(context)!.translate('currency_distribution'), isDark),
//              const SizedBox(height: Spacing.lg),
//              _buildPieChart(currencyDist, isDark),
//
//              const SizedBox(height: Spacing.xxxl),
//              _buildSectionTitle(AppLocalizations.of(context)!.translate('system_management'), isDark),
//              const SizedBox(height: Spacing.lg),
//              _buildManagementGrid(context, isDark, menuCrossAxis),
//
//              const SizedBox(height: Spacing.xxxl),
//              _buildSectionTitle(AppLocalizations.of(context)!.translate('recent_activity'), isDark),
//              const SizedBox(height: Spacing.lg),
//              _buildUserList(userProvider.allUsers, isDark),
//            ],
//          ),
//        ),
//      ),
//    );
//  }
//
//  Widget _buildPieChart(Map<Currency, double> dist, bool isDark) {
//    return Container(
//      height: 200,
//      padding: const EdgeInsets.all(24),
//      decoration: BoxDecoration(
//        color: AppColors.card(isDark),
//        borderRadius: BorderRadius.circular(20),
//        border: Border.all(color: AppColors.border(isDark)),
//      ),
//      child: Column(
//        mainAxisAlignment: MainAxisAlignment.center,
//        children: [
//          Icon(Icons.pie_chart_outline_rounded, size: 48, color: AppColors.muted(isDark)),
//          const SizedBox(height: 12),
//          Text(
//            AppLocalizations.of(context)!.translate('currency_distribution'),
//            style: GoogleFonts.inter(
//              fontWeight: FontWeight.w600,
//              color: AppColors.text(isDark),
//            ),
//          ),
//          const SizedBox(height: 8),
//          Wrap(
//            spacing: 12,
//            children: dist.entries.map((e) {
//              final color = e.key == Currency.USD ? Colors.blue : (e.key == Currency.SAR ? Colors.green : Colors.orange);
//              return Row(
//                mainAxisSize: MainAxisSize.min,
//                children: [
//                  Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
//                  const SizedBox(width: 4),
//                  Text('${e.key.code}: ${e.value.toInt()}', style: TextStyle(fontSize: 10, color: AppColors.muted(isDark))),
//                ],
//              );
//            }).toList(),
//          ),
//        ],
//      ),
//    );
//  }
//
//  Widget _buildManagementGrid(BuildContext context, bool isDark, int menuCrossAxis) {
//    final userProvider = context.watch<UserProvider>();
//    return GridView.count(
//      shrinkWrap: true,
//      physics: const NeverScrollableScrollPhysics(),
//      crossAxisCount: menuCrossAxis,
//      crossAxisSpacing: Spacing.md,
//      mainAxisSpacing: Spacing.md,
//      children: [
//        if (userProvider.isAdmin)
//          _MenuButton(label: AppLocalizations.of(context)!.translate('users_nav'), icon: Icons.manage_accounts_rounded, color: Colors.blue, onTap: () => Navigator.pushNamed(context, '/admin/users'), isDark: isDark),
//        _MenuButton(label: AppLocalizations.of(context)!.translate('audit_nav'), icon: Icons.assignment_rounded, color: Colors.teal, onTap: () => Navigator.pushNamed(context, '/admin/audit_logs'), isDark: isDark),
//        _MenuButton(label: AppLocalizations.of(context)!.translate('fraud_nav'), icon: Icons.gpp_maybe_rounded, color: Colors.red, onTap: () => Navigator.pushNamed(context, '/admin/fraud_alerts'), isDark: isDark),
//        _MenuButton(label: AppLocalizations.of(context)!.translate('reports_nav'), icon: Icons.summarize_rounded, color: Colors.orange, onTap: () => Navigator.pushNamed(context, '/admin/reports'), isDark: isDark),
//      ],
//    );
//  }
//
//  Widget _buildSectionTitle(String title, bool isDark) {
//    final fontSize = Responsive.scale(context, 18, minFactor: 0.85, maxFactor: 1.0);
//    return Text(
//      title,
//      style: GoogleFonts.inter(
//        fontSize: fontSize,
//        fontWeight: FontWeight.w700,
//        color: AppColors.text(isDark),
//      ),
//    );
//  }
//
//  Widget _buildUserList(List<User> users, bool isDark) {
//    if (users.isEmpty) return const SizedBox.shrink();
//    return Container(
//      decoration: BoxDecoration(
//        color: AppColors.card(isDark),
//        borderRadius: BorderRadius.circular(20),
//        border: Border.all(color: AppColors.border(isDark)),
//      ),
//      child: ListView.separated(
//        shrinkWrap: true,
//        physics: const NeverScrollableScrollPhysics(),
//        itemCount: users.length > 5 ? 5 : users.length,
//        separatorBuilder: (context, index) => Divider(color: AppColors.border(isDark), height: 1),
//        itemBuilder: (context, index) {
//          final user = users[index];
//          return ListTile(
//            leading: CircleAvatar(
//              backgroundColor: AppColors.accent.withOpacity(0.1),
//              child: Text(user.username[0].toUpperCase(), style: const TextStyle(color: AppColors.accent)),
//            ),
//            title: Text(
//              user.username,
//              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
//              maxLines: 1,
//              overflow: TextOverflow.ellipsis,
//            ),
//            trailing: _RoleChip(role: user.role),
//          );
//        },
//      ),
//    );
//  }
//}
//
//class _StatCard extends StatelessWidget {
//  final String title;
//  final String value;
//  final IconData icon;
//  final Color color;
//  final bool isDark;
//  const _StatCard({required this.title, required this.value, required this.icon, required this.color, required this.isDark});
//
//  @override
//  Widget build(BuildContext context) {
//    return Container(
//      padding: const EdgeInsets.all(16),
//      decoration: BoxDecoration(color: AppColors.card(isDark), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border(isDark))),
//      child: Column(
//        crossAxisAlignment: CrossAxisAlignment.start,
//        mainAxisAlignment: MainAxisAlignment.spaceBetween,
//        children: [
//          Icon(icon, color: color, size: 24),
//          Column(
//            crossAxisAlignment: CrossAxisAlignment.start,
//            children: [
//              FittedBox(
//                child: Text(
//                  value,
//                  style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.text(isDark)),
//                  maxLines: 1,
//                  overflow: TextOverflow.ellipsis,
//                ),
//              ),
//              Text(
//                title,
//                style: GoogleFonts.inter(fontSize: 12, color: AppColors.muted(isDark)),
//                maxLines: 1,
//                overflow: TextOverflow.ellipsis,
//              ),
//            ],
//          ),
//        ],
//      ),
//    );
//  }
//}
//
//class _MenuButton extends StatelessWidget {
//  final String label;
//  final IconData icon;
//  final Color color;
//  final VoidCallback onTap;
//  final bool isDark;
//  const _MenuButton({required this.label, required this.icon, required this.color, required this.onTap, required this.isDark});
//
//  @override
//  Widget build(BuildContext context) {
//    return GestureDetector(
//      onTap: onTap,
//      child: Container(
//        decoration: BoxDecoration(color: AppColors.card(isDark), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border(isDark))),
//        child: Column(
//          mainAxisAlignment: MainAxisAlignment.center,
//          children: [
//            Icon(icon, color: color, size: 28),
//            const SizedBox(height: 8),
//            Text(
//              label,
//              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text(isDark)),
//              maxLines: 1,
//              overflow: TextOverflow.ellipsis,
//            ),
//          ],
//        ),
//      ),
//    );
//  }
//}
//
//class _RoleChip extends StatelessWidget {
//  final UserRole role;
//  const _RoleChip({required this.role});
//
//  @override
//  Widget build(BuildContext context) {
//    Color color = role == UserRole.admin ? Colors.red : (role == UserRole.auditor ? Colors.orange : Colors.green);
//    return Container(
//      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
//      child: Text(role.name.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
//    );
//  }
//}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/glass_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final adminProvider = Provider.of<AdminProvider>(context);

    if (!authProvider.isAdmin) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.red),
              const Text('Access Denied',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('You do not have permission to access this page',
                  style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Go Back')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => adminProvider.loadDashboardData()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => adminProvider.loadDashboardData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GlassCard(
                child: Row(
                  children: [
                    Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.admin_panel_settings,
                            color: Colors.blue, size: 32)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Welcome back, ${authProvider.currentUser?.username ?? 'Admin'}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                              'Here\'s what\'s happening with your system today',
                              style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard('Total Users', '${adminProvider.totalUsers}',
                      Icons.people, Colors.blue),
                  _buildStatCard('Active Users', '${adminProvider.activeUsers}',
                      Icons.person, Colors.green),
                  _buildStatCard('Blocked Users',
                      '${adminProvider.blockedUsers}', Icons.block, Colors.red),
                  _buildStatCard(
                      'Total Accounts',
                      '${adminProvider.totalAccounts}',
                      Icons.account_balance,
                      Colors.purple),
                  _buildStatCard(
                      'Transactions',
                      '${adminProvider.totalTransactions}',
                      Icons.history,
                      Colors.orange),
                  _buildStatCard(
                      'Total Balance',
                      '\$${adminProvider.totalBalance}',
                      Icons.attach_money,
                      Colors.teal),
                  _buildStatCard('Virtual Cards', '${adminProvider.totalCards}',
                      Icons.credit_card, Colors.indigo),
                  _buildStatCard('Fraud Alerts', '${adminProvider.fraudAlerts}',
                      Icons.warning, Colors.red),
                ],
              ),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  children: [
                    const Text('Transaction Overview',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SizedBox(
                        height: 200,
                        child: _buildTransactionsChart(adminProvider)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  children: [
                    const Text('Recent Users',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ...adminProvider.recentUsers
                        .map((user) => ListTile(
                              leading: CircleAvatar(
                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                  child: Text(user.username[0].toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.bold))),
                              title: Text(user.username),
                              subtitle: Text(user.email),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                    color: user.isBlocked
                                        ? Colors.red.withOpacity(0.1)
                                        : Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Text(
                                    user.isBlocked ? 'Blocked' : 'Active',
                                    style: TextStyle(
                                        color: user.isBlocked
                                            ? Colors.red
                                            : Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ))
                        .toList(),
                    Center(
                        child: TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/admin-users'),
                            child: const Text('View All Users'))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTransactionsChart(AdminProvider provider) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun'
                    ];
                    if (value >= 0 && value < days.length)
                      return Text(days[value.toInt()],
                          style: const TextStyle(fontSize: 10));
                    return const Text('');
                  })),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: provider.transactionSpots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: true),
            belowBarData:
                BarAreaData(show: true, color: Colors.blue.withOpacity(0.1)),
          ),
        ],
      ),
    );
  }
}
