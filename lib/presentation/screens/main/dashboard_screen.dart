//import 'package:flutter/material.dart';
//import 'package:flutter/services.dart';
//import 'package:google_fonts/google_fonts.dart';
//import 'package:provider/provider.dart';
//import '../../../domain/entities/account_entity.dart';
//import '../../../domain/entities/savings_account.dart';
//import '../../providers/account_provider.dart';
//import '../../providers/transaction_provider.dart';
//import '../../providers/user_provider.dart';
//import '../../theme/app_colors.dart';
//import '../../theme/responsive.dart';
//import '../../widgets/balance_card.dart';
//import '../../widgets/action_button.dart';
//import '../../widgets/stat_chip.dart';
//import '../../widgets/transaction_tile.dart';
//import '../../../core/localization/app_localizations.dart';
//import '../common/premium_scaffold.dart';
//import 'account_details_screen.dart';
//import 'profile_screen.dart';
//import 'transaction_history_screen.dart';
//import 'transfer_screen.dart';
//import '../settings/settings_screen.dart';
//import 'virtual_cards_screen.dart';
//
//class DashboardScreen extends StatefulWidget {
//  const DashboardScreen({super.key});
//
//  @override
//  State<DashboardScreen> createState() => _DashboardScreenState();
//}
//
//class _DashboardScreenState extends State<DashboardScreen>
//    with SingleTickerProviderStateMixin {
//  int _selectedIndex = 0;
//  late AnimationController _animCtrl;
//  late Animation<double> _fadeAnim;
//
//  @override
//  void initState() {
//    super.initState();
//    _animCtrl = AnimationController(
//      vsync: this,
//      duration: const Duration(milliseconds: 700),
//    );
//    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
//    _animCtrl.forward();
//
//    WidgetsBinding.instance.addPostFrameCallback((_) {
//      final accountProvider = Provider.of<AccountProvider>(context, listen: false);
//      final transactionProvider =
//          Provider.of<TransactionProvider>(context, listen: false);
//      final account = accountProvider.account;
//      if (account != null) {
//        transactionProvider.loadTransactions(account);
//      }
//    });
//  }
//
//  @override
//  void dispose() {
//    _animCtrl.dispose();
//    super.dispose();
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final userProvider = Provider.of<UserProvider>(context);
//    final accountProvider = Provider.of<AccountProvider>(context);
//    final transactionProvider = Provider.of<TransactionProvider>(context);
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//
//    final account = accountProvider.account;
//    if (account == null) {
//      return const Scaffold(body: Center(child: CircularProgressIndicator()));
//    }
//
//    final screens = [
//      _buildHome(context, account, accountProvider, transactionProvider,
//          userProvider, isDark),
//      const TransactionHistoryScreen(),
//      const TransferScreen(),
//      const VirtualCardsScreen(),
//      const AccountDetailsScreen(),
//      const ProfileScreen(),
//      const SettingsScreen(),
//    ];
//
//    return PremiumScaffold(
//      body: IndexedStack(
//        index: _selectedIndex,
//        children: screens,
//      ),
//      bottomNavigationBar: Container(
//        decoration: BoxDecoration(
//          color: AppColors.card(isDark),
//          border: Border(
//            top: BorderSide(color: AppColors.border(isDark), width: 0.5),
//          ),
//        ),
//        child: SafeArea(
//          child: Padding(
//            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
//            child: Row(
//              mainAxisAlignment: MainAxisAlignment.spaceAround,
//              children: [
//                Expanded(
//                  child: _NavItem(Icons.home_rounded, AppLocalizations.of(context)!.translate('dashboard'), 0, _selectedIndex,
//                      (i) => setState(() => _selectedIndex = i)),
//                ),
//                Expanded(
//                  child: _NavItem(Icons.receipt_long_rounded, AppLocalizations.of(context)!.translate('history'), 1,
//                      _selectedIndex, (i) => setState(() => _selectedIndex = i)),
//                ),
//                Expanded(
//                  child: _NavItem(Icons.swap_horiz_rounded, AppLocalizations.of(context)!.translate('transfer'), 2, _selectedIndex,
//                      (i) => setState(() => _selectedIndex = i)),
//                ),
//                Expanded(
//                  child: _NavItem(Icons.credit_card_rounded, AppLocalizations.of(context)!.translate('virtual_cards'), 3,
//                      _selectedIndex, (i) => setState(() => _selectedIndex = i)),
//                ),
//                Expanded(
//                  child: _NavItem(Icons.more_horiz_rounded, AppLocalizations.of(context)!.translate('more_label'), 4,
//                      _selectedIndex, (i) => _showMoreMenu(context, isDark)),
//                ),
//              ],
//            ),
//          ),
//        ),
//      ),
//    );
//  }
//
//  Widget _buildHome(
//    BuildContext context,
//    AccountEntity account,
//    AccountProvider accountProvider,
//    TransactionProvider transactionProvider,
//    UserProvider userProvider,
//    bool isDark,
//  ) {
//    final transactions = transactionProvider.transactions;
//    final recentTx = transactions.length > 5
//        ? transactions.sublist(transactions.length - 5)
//        : transactions;
//    final isCompact = Responsive.isCompact(context);
//    final horizontalPadding = isCompact ? Spacing.lg : Spacing.xl;
//    final verticalPadding = isCompact ? Spacing.xl : Spacing.xxl;
//    final headerFontSize = Responsive.scale(context, 24, minFactor: 0.8, maxFactor: 1.0);
//    final subHeaderFontSize = Responsive.scale(context, 14, minFactor: 0.85, maxFactor: 1.0);
//    final avatarSize = Responsive.scale(context, 44, minFactor: 0.85, maxFactor: 1.0);
//    final quickActionHeight = isCompact ? 72.0 : 80.0;
//
//    // Compute stats
//    int inflow = 0, outflow = 0;
//    for (final t in transactions) {
//      final amt = _extractAmount(t);
//      if (t.contains('Deposited')) {
//        inflow += amt;
//      } else if (t.contains('Withdrew') || t.contains('Transferred')) {
//        outflow += amt;
//      }
//    }
//
//    final lastActivity = transactions.isEmpty
//        ? AppLocalizations.of(context)!.translate('no_transactions')
//        : _timeAgo(transactions.last, context);
//
//    return SafeArea(
//      child: FadeTransition(
//        opacity: _fadeAnim,
//        child: SingleChildScrollView(
//          padding: EdgeInsets.symmetric(
//            horizontal: horizontalPadding,
//            vertical: verticalPadding,
//          ),
//          child: Column(
//            crossAxisAlignment: CrossAxisAlignment.start,
//            children: [
//              // Header
//              Row(
//                children: [
//                  Expanded(
//                    child: Column(
//                      crossAxisAlignment: CrossAxisAlignment.start,
//                      children: [
//                        Row(
//                          children: [
//                            Expanded(
//                              child: Text(
//                                '${AppLocalizations.of(context)!.translate('welcome_user')} ${userProvider.currentUser?.username ?? ''}',
//                                style: GoogleFonts.inter(
//                                  fontSize: headerFontSize,
//                                  fontWeight: FontWeight.w800,
//                                  color: AppColors.text(isDark),
//                                  letterSpacing: -0.5,
//                                ),
//                                maxLines: 1,
//                                softWrap: false,
//                                overflow: TextOverflow.ellipsis,
//                              ),
//                            ),
//                            const SizedBox(width: 8),
//                            Flexible(
//                              fit: FlexFit.loose,
//                              child: _buildGraduationBadge(context, isDark),
//                            ),
//                          ],
//                        ),
//                        const SizedBox(height: 4),
//                        Text(
//                          AppLocalizations.of(context)!.translate('dashboard'),
//                          style: GoogleFonts.inter(
//                            fontSize: subHeaderFontSize,
//                            fontWeight: FontWeight.w500,
//                            color: AppColors.subtext(isDark),
//                            letterSpacing: 0.5,
//                          ),
//                        ),
//                      ],
//                    ),
//                  ),
//                   const SizedBox(width: 8),
//                   GestureDetector(
//                     onTap: () => setState(() => _selectedIndex = 5),
//                     child: Container(
//                       padding: const EdgeInsets.all(3),
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(colors: AppColors.accentGradient),
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Container(
//                         width: avatarSize,
//                         height: avatarSize,
//                         decoration: BoxDecoration(
//                           color: AppColors.card(isDark),
//                           borderRadius: BorderRadius.circular(avatarSize * 0.3),
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(avatarSize * 0.3),
//                           child: userProvider.currentUser?.avatarUrl != null
//                               ? Image.network(userProvider.currentUser!.avatarUrl!, fit: BoxFit.cover)
//                               : Icon(Icons.person_rounded, color: AppColors.accent.withOpacity(0.8), size: 24),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//              const SizedBox(height: Spacing.xl),
//
//              // Currency Selector
//              SizedBox(
//                height: 40,
//                child: ListView.builder(
//                  scrollDirection: Axis.horizontal,
//                  itemCount: accountProvider.allAccounts.length,
//                  itemBuilder: (context, index) {
//                    final acc = accountProvider.allAccounts[index];
//                    final isSelected = account.id == acc.id;
//                    return GestureDetector(
//                      onTap: () {
//                        HapticFeedback.selectionClick();
//                        accountProvider.switchAccount(acc.id);
//                        transactionProvider.loadTransactions(acc);
//                      },
//                      child: Container(
//                        margin: const EdgeInsets.only(right: 10),
//                        padding: const EdgeInsets.symmetric(horizontal: 16),
//                        decoration: BoxDecoration(
//                          color: isSelected
//                              ? AppColors.accent
//                              : AppColors.card(isDark),
//                          borderRadius: BorderRadius.circular(20),
//                          border: Border.all(
//                            color: isSelected
//                                ? AppColors.accent
//                                : AppColors.border(isDark),
//                          ),
//                        ),
//                        child: Center(
//                          child: Text(
//                            acc.currency.code,
//                            style: GoogleFonts.inter(
//                              fontSize: 13,
//                              fontWeight: FontWeight.w600,
//                              color: isSelected
//                                  ? Colors.white
//                                  : AppColors.text(isDark),
//                            ),
//                          ),
//                        ),
//                      ),
//                    );
//                  },
//                ),
//              ),
//              const SizedBox(height: Spacing.xl),
//
//              // Balance card
//              BalanceCard(
//                balance: '${account.balance}',
//                currencySymbol: account.currency.symbol,
//                accountId: account.id,
//                accountType:
//                    account is SavingsAccount ? AppLocalizations.of(context)!.translate('savings_account') : AppLocalizations.of(context)!.translate('checking_account'),
//                lastActivity: lastActivity,
//              ),
//              const SizedBox(height: Spacing.xxxl),
//
//              // Quick actions
//              Text(
//                AppLocalizations.of(context)!.translate('quick_actions'),
//                style: GoogleFonts.inter(
//                  fontSize: 15,
//                  fontWeight: FontWeight.w600,
//                  color: AppColors.text(isDark),
//                ),
//              ),
//              const SizedBox(height: 14),
//              SizedBox(
//                height: quickActionHeight,
//                child: ListView(
//                  scrollDirection: Axis.horizontal,
//                  children: [
//                    _buildQuickAction(
//                      context: context,
//                      label: AppLocalizations.of(context)!.translate('deposit'),
//                      icon: Icons.south_west_rounded,
//                      color: AppColors.success,
//                      onTap: () => _showAmountDialog(
//                        context: context,
//                        title: AppLocalizations.of(context)!.translate('deposit'),
//                        accent: AppColors.success,
//                        onConfirm: (amt) async {
//                          final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
//                          final success = await accountProvider.deposit(amt);
//                          if (success && mounted) {
//                            transactionProvider.loadTransactions(account);
//                          }
//                        },
//                      ),
//                    ),
//                    _buildQuickAction(
//                      context: context,
//                      label: AppLocalizations.of(context)!.translate('withdraw'),
//                      icon: Icons.north_east_rounded,
//                      color: AppColors.danger,
//                      onTap: () => _showAmountDialog(
//                        context: context,
//                        title: AppLocalizations.of(context)!.translate('withdraw'),
//                        accent: AppColors.danger,
//                        onConfirm: (amt) async {
//                          final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
//                          final success = await accountProvider.withdraw(amt);
//                          if (success && mounted) {
//                            transactionProvider.loadTransactions(account);
//                          }
//                        },
//                      ),
//                    ),
//                    _buildQuickAction(
//                      context: context,
//                      label: AppLocalizations.of(context)!.translate('transfer'),
//                      icon: Icons.swap_horiz_rounded,
//                      color: AppColors.info,
//                      onTap: () => setState(() => _selectedIndex = 2),
//                    ),
//                    _buildQuickAction(
//                      context: context,
//                      label: AppLocalizations.of(context)!.translate('virtual_cards'),
//                      icon: Icons.credit_card_rounded,
//                      color: AppColors.warning,
//                      onTap: () => setState(() => _selectedIndex = 3),
//                    ),
//                    _buildQuickAction(
//                      context: context,
//                      label: AppLocalizations.of(context)!.translate('analytics'),
//                      icon: Icons.pie_chart_rounded,
//                      color: Colors.deepPurple,
//                      onTap: () => Navigator.pushNamed(context, '/analytics'),
//                    ),
//                    if (userProvider.isAdmin || userProvider.isAuditor)
//                      _buildQuickAction(
//                        context: context,
//                        label: AppLocalizations.of(context)!.translate('manage'),
//                        icon: Icons.admin_panel_settings_rounded,
//                        color: Colors.blueGrey,
//                        onTap: () => Navigator.pushNamed(context, '/admin_dashboard'),
//                      ),
//                  ],
//                ),
//              ),
//              const SizedBox(height: Spacing.xxxl),
//
//              // Stat chips
//              Text(
//                AppLocalizations.of(context)!.translate('overview'),
//                style: GoogleFonts.inter(
//                  fontSize: 15,
//                  fontWeight: FontWeight.w600,
//                  color: AppColors.text(isDark),
//                ),
//              ),
//              const SizedBox(height: 14),
//              Row(
//                children: [
//                  Expanded(
//                    child: StatChip(
//                      title: AppLocalizations.of(context)!.translate('inflow'),
//                      value:
//                          '$inflow ${account.currency.symbol}',
//                      accent: AppColors.success,
//                    ),
//                  ),
//                  const SizedBox(width: 12),
//                  Expanded(
//                    child: StatChip(
//                      title: AppLocalizations.of(context)!.translate('outflow'),
//                      value:
//                          '$outflow ${account.currency.symbol}',
//                      accent: AppColors.danger,
//                    ),
//                  ),
//                ],
//              ),
//              const SizedBox(height: Spacing.xxxl),
//
//              // Recent transactions
//              Row(
//                children: [
//                  Text(
//                    AppLocalizations.of(context)!.translate('recent_transactions'),
//                    style: GoogleFonts.inter(
//                      fontSize: 15,
//                      fontWeight: FontWeight.w600,
//                      color: AppColors.text(isDark),
//                    ),
//                  ),
//                  const Spacer(),
//                  GestureDetector(
//                    onTap: () => setState(() => _selectedIndex = 1),
//                    child: Text(
//                      AppLocalizations.of(context)!.translate('see_all'),
//                      style: GoogleFonts.inter(
//                        fontSize: 13,
//                        fontWeight: FontWeight.w500,
//                        color: AppColors.accent,
//                      ),
//                    ),
//                  ),
//                ],
//              ),
//              const SizedBox(height: Spacing.lg),
//
//              if (recentTx.isEmpty)
//                Container(
//                  width: double.infinity,
//                  padding: const EdgeInsets.all(32),
//                  decoration: BoxDecoration(
//                    color: AppColors.card(isDark),
//                    borderRadius: BorderRadius.circular(16),
//                    border: Border.all(color: AppColors.border(isDark)),
//                  ),
//                  child: Column(
//                    children: [
//                      Icon(Icons.receipt_long_rounded,
//                          size: 40,
//                          color: AppColors.muted(isDark)),
//                      const SizedBox(height: 12),
//                      Text(
//                        AppLocalizations.of(context)!.translate('no_transactions'),
//                        style: GoogleFonts.inter(
//                          color: AppColors.subtext(isDark),
//                        ),
//                      ),
//                    ],
//                  ),
//                )
//              else
//                ...recentTx.reversed.map((t) {
//                  TransactionType type;
//                  if (t.contains('Deposited')) {
//                    type = TransactionType.deposit;
//                  } else if (t.contains('Withdrew')) {
//                    type = TransactionType.withdraw;
//                  } else {
//                    type = TransactionType.transfer;
//                  }
//                  String? avatar;
//                  if (type == TransactionType.transfer) {
//                    final parts = t.split(' ');
//                    final otherUsername = parts.last;
//                    final otherUser = userProvider.allUsers.where((u) => u.username == otherUsername).firstOrNull;
//                    avatar = otherUser?.avatarUrl;
//                  }
//
//                  return TransactionTile(
//                    title: _stripTimestamp(t),
//                    subtitle: _timeAgo(t, context),
//                    avatarUrl: avatar,
//                    type: type,
//                    onTap: () {
//                      Navigator.pushNamed(
//                        context,
//                        '/transaction_details',
//                        arguments: t,
//                      );
//                    },
//                  );
//                }),
//            ],
//          ),
//        ),
//      ),
//    );
//  }
//
//  void _showMoreMenu(BuildContext context, bool isDark) {
//    showModalBottomSheet(
//      context: context,
//      backgroundColor: Colors.transparent,
//      builder: (context) => Container(
//        decoration: BoxDecoration(
//          color: AppColors.card(isDark),
//          borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xxl)),
//        ),
//        padding: const EdgeInsets.symmetric(vertical: Spacing.xxl),
//        child: Column(
//          mainAxisSize: MainAxisSize.min,
//          children: [
//            _buildMoreItem(
//              context,
//              Icons.account_balance_wallet_rounded,
//              AppLocalizations.of(context)!.translate('my_account'),
//              4,
//              isDark,
//            ),
//            _buildMoreItem(
//              context,
//              Icons.person_rounded,
//              AppLocalizations.of(context)!.translate('profile'),
//              5,
//              isDark,
//            ),
//            _buildMoreItem(
//              context,
//              Icons.settings_rounded,
//              AppLocalizations.of(context)!.translate('settings'),
//              6,
//              isDark,
//            ),
//            const SizedBox(height: Spacing.lg),
//          ],
//        ),
//      ),
//    );
//  }
//
//  Widget _buildMoreItem(BuildContext context, IconData icon, String label, int index, bool isDark) {
//    return ListTile(
//      leading: Icon(icon, color: AppColors.accent),
//      title: Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: AppColors.text(isDark))),
//      onTap: () {
//        Navigator.pop(context);
//        setState(() => _selectedIndex = index);
//      },
//    );
//  }
//
//  Widget _buildQuickAction({
//    required BuildContext context,
//    required String label,
//    required IconData icon,
//    required Color color,
//    required VoidCallback onTap,
//  }) {
//    final itemWidth = Responsive.scale(context, 72, minFactor: 0.85, maxFactor: 1.0);
//    final itemSpacing = Responsive.scale(context, 8, minFactor: 0.8, maxFactor: 1.0);
//    return Padding(
//      padding: EdgeInsets.only(right: itemSpacing),
//      child: SizedBox(
//        width: itemWidth,
//        height: double.infinity,
//        child: ActionButton(
//          label: label,
//          icon: icon,
//          color: color,
//          onTap: onTap,
//        ),
//      ),
//    );
//  }
//
//  // ─── Helpers ──────────────────────────────────────
//
//  int _extractAmount(String t) {
//    final match = RegExp(r'(\d+)').firstMatch(t);
//    if (match == null) return 0;
//    return int.tryParse(match.group(1) ?? '') ?? 0;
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
//
//  void _showAmountDialog({
//    required BuildContext context,
//    required String title,
//    required Color accent,
//    required Future<void> Function(int) onConfirm,
//  }) {
//    final controller = TextEditingController();
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//
//    showModalBottomSheet(
//      context: context,
//      isScrollControlled: true,
//      backgroundColor: Colors.transparent,
//      builder: (ctx) => Container(
//        padding: EdgeInsets.fromLTRB(
//            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
//        decoration: BoxDecoration(
//          color: AppColors.card(isDark),
//          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
//        ),
//        child: Column(
//          mainAxisSize: MainAxisSize.min,
//          children: [
//            // Drag handle
//            Container(
//              width: 40,
//              height: 4,
//              decoration: BoxDecoration(
//                color: AppColors.muted(isDark),
//                borderRadius: BorderRadius.circular(2),
//              ),
//            ),
//            const SizedBox(height: 20),
//            Text(
//              title,
//              style: GoogleFonts.inter(
//                fontSize: 20,
//                fontWeight: FontWeight.w600,
//                color: AppColors.text(isDark),
//              ),
//            ),
//            const SizedBox(height: 20),
//            TextField(
//              controller: controller,
//              keyboardType: TextInputType.number,
//              autofocus: true,
//              textAlign: TextAlign.center,
//              style: GoogleFonts.inter(
//                fontSize: 32,
//                fontWeight: FontWeight.w700,
//                color: AppColors.text(isDark),
//              ),
//              decoration: InputDecoration(
//                hintText: '0',
//                hintStyle: GoogleFonts.inter(
//                  fontSize: 32,
//                  fontWeight: FontWeight.w700,
//                  color: AppColors.muted(isDark),
//                ),
//                border: InputBorder.none,
//              ),
//            ),
//            const SizedBox(height: 24),
//            SizedBox(
//              width: double.infinity,
//              child: ElevatedButton(
//                onPressed: () async {
//                  HapticFeedback.lightImpact();
//                  final amount = int.tryParse(controller.text) ?? 0;
//                  if (amount > 0) {
//                    await onConfirm(amount);
//                    if (ctx.mounted) Navigator.pop(ctx);
//                  }
//                },
//                style: ElevatedButton.styleFrom(
//                  backgroundColor: accent,
//                  foregroundColor: Colors.white,
//                  padding: const EdgeInsets.symmetric(vertical: 16),
//                  shape: RoundedRectangleBorder(
//                    borderRadius: BorderRadius.circular(16),
//                  ),
//                ),
//                child: Text(title,
//                    style: GoogleFonts.inter(
//                        fontSize: 16, fontWeight: FontWeight.w600)),
//              ),
//            ),
//          ],
//        ),
//      ),
//    );
//  }
//
//  Widget _buildGraduationBadge(BuildContext context, bool isDark) {
//    final badgePaddingH = Responsive.scale(context, 8, minFactor: 0.8, maxFactor: 1.0);
//    final badgePaddingV = Responsive.scale(context, 2, minFactor: 0.8, maxFactor: 1.0);
//    final iconSize = Responsive.scale(context, 10, minFactor: 0.85, maxFactor: 1.0);
//    final textSize = Responsive.scale(context, 9, minFactor: 0.85, maxFactor: 1.0);
//    return Container(
//      padding: EdgeInsets.symmetric(horizontal: badgePaddingH, vertical: badgePaddingV),
//      decoration: BoxDecoration(
//        color: AppColors.accent.withOpacity(0.1),
//        borderRadius: BorderRadius.circular(100),
//        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
//      ),
//      child: Row(
//        mainAxisSize: MainAxisSize.min,
//        children: [
//          Icon(Icons.school_rounded, color: AppColors.accent, size: iconSize),
//          SizedBox(width: Responsive.scale(context, 4, minFactor: 0.8, maxFactor: 1.0)),
//          Text(AppLocalizations.of(context)!.translate('graduation_project_short'),
//              style: GoogleFonts.inter(
//                  fontSize: textSize,
//                  fontWeight: FontWeight.bold,
//                  color: AppColors.accent)),
//        ],
//      ),
//    );
//  }
//}
//
//// ─── Custom Bottom Nav Item ───────────────────────────
//
//class _NavItem extends StatelessWidget {
//  final IconData icon;
//  final String label;
//  final int index;
//  final int selected;
//  final ValueChanged<int> onTap;
//
//  const _NavItem(this.icon, this.label, this.index, this.selected, this.onTap);
//
//  @override
//  Widget build(BuildContext context) {
//    final isActive = index == selected;
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//    final isCompact = Responsive.isCompact(context);
//
//    return GestureDetector(
//      onTap: () {
//        HapticFeedback.selectionClick();
//        onTap(index);
//      },
//      behavior: HitTestBehavior.opaque,
//      child: Column(
//        mainAxisSize: MainAxisSize.min,
//        children: [
//          AnimatedContainer(
//            duration: const Duration(milliseconds: 200),
//            width: isActive ? 36 : 0,
//            height: 3,
//            decoration: BoxDecoration(
//              color: AppColors.accent,
//              borderRadius: BorderRadius.circular(2),
//            ),
//          ),
//          const SizedBox(height: 6),
//          Icon(
//            icon,
//            size: isCompact ? 20 : 22,
//            color: isActive ? AppColors.accent : AppColors.muted(isDark),
//          ),
//          const SizedBox(height: 4),
//          Text(
//            label,
//            textAlign: TextAlign.center,
//            maxLines: 1,
//            overflow: TextOverflow.ellipsis,
//            style: GoogleFonts.inter(
//              fontSize: isCompact ? 9 : 10,
//              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//              color: isActive ? AppColors.accent : AppColors.muted(isDark),
//            ),
//          ),
//        ],
//      ),
//    );
//  }
//}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_balance.dart';
import '../../widgets/transaction_tile.dart';
import '../../../generated/l10n.dart';
import '../transfer/transfer_screen.dart';
import '../qr/my_qr_code_screen.dart';
import '../qr/scan_qr_screen.dart';
import '../store/digital_store_screen.dart';
import '../agents/agents_map_screen.dart';
import 'new_services_screen.dart';

/// الشاشة الرئيسية بعد تسجيل الدخول
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user != null && user.accounts.isNotEmpty) {
      await accountProvider.loadAccount(user.accounts.first.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final accountProvider = Provider.of<AccountProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.apps),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NewServicesScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAccount,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // بطاقة الرصيد
              GlassCard(
                child: Column(
                  children: [
                    const Text(
                      'Current Balance',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    AnimatedBalance(
                      balance: accountProvider.balance,
                      currencySymbol: accountProvider.currency.symbol,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Account: ${accountProvider.currentAccount?.ownerName ?? ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // أزرار الإجراءات السريعة
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _buildActionButton(
                    icon: Icons.arrow_downward,
                    label: 'Deposit',
                    color: Colors.green,
                    onTap: () {
                      _showAmountDialog(context, 'Deposit', (amount) {
                        accountProvider.deposit(amount);
                      });
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.arrow_upward,
                    label: 'Withdraw',
                    color: Colors.red,
                    onTap: () {
                      _showAmountDialog(context, 'Withdraw', (amount) {
                        accountProvider.withdraw(amount);
                      });
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.swap_horiz,
                    label: 'Transfer',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TransferScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.qr_code,
                    label: 'QR Pay',
                    color: Colors.purple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ScanQRScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.qr_code,
                    label: 'My QR',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyQRCodeScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.store,
                    label: 'Store',
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DigitalStoreScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.map,
                    label: 'Agents',
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AgentsMapScreen()),
                      );
                    },
                  ),
                  _buildActionButton(
                    icon: Icons.credit_card,
                    label: 'Cards',
                    color: Colors.pink,
                    onTap: () {
                      Navigator.pushNamed(context, '/cards');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // آخر المعاملات
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: عرض كل المعاملات
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              accountProvider.transactions.isEmpty
                  ? const Center(child: Text('No transactions yet'))
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: accountProvider.transactions.length > 5
                          ? 5
                          : accountProvider.transactions.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        return TransactionTile(
                          transaction: accountProvider.transactions[index],
                          onTap: () {
                            // TODO: عرض تفاصيل المعاملة
                          },
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(context, authProvider),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showAmountDialog(BuildContext context, String title, Function(int) onConfirm) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixIcon: Icon(Icons.attach_money),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = int.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                onConfirm(amount);
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid amount'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthProvider authProvider) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    authProvider.currentUser?.username[0].toUpperCase() ?? 'U',
                    style: const TextStyle(fontSize: 24, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  authProvider.currentUser?.username ?? 'User',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  authProvider.currentUser?.email ?? '',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.credit_card),
            title: const Text('Cards'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/cards');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Transaction History'),
            onTap: () {
              Navigator.pop(context);
              // TODO: عرض سجل المعاملات
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              Navigator.pop(context);
              await authProvider.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
    );
  }
}