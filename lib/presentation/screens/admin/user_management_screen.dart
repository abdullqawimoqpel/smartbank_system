import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../../domain/entities/user.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive.dart';
import '../../../core/localization/app_localizations.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _searchQuery = '';
  UserRole? _selectedRole;
  bool? _isBlockedFilter;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompact = Responsive.isCompact(context);

    if (!userProvider.isAdmin) {
      return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.translate('access_denied'))));
    }

    final filteredUsers = userProvider.allUsers.where((u) {
      final matchesSearch = u.username.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                           u.email.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesRole = _selectedRole == null || u.role == _selectedRole;
      final matchesStatus = _isBlockedFilter == null || u.isBlocked == _isBlockedFilter;
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('enterprise_user_management'), style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text(isDark),
      ),
      body: Column(
        children: [
          _buildStatsHeader(userProvider.allUsers, isDark, isCompact),
          _buildFilters(isDark),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => userProvider.loadAllUsers(),
              child: filteredUsers.isEmpty 
                ? _buildEmptyState(isDark)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return _UserCard(user: user, isDark: isDark);
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(List<User> users, bool isDark, bool isCompact) {
    final active = users.where((u) => !u.isBlocked).length;
    final blocked = users.length - active;
    final admins = users.where((u) => u.isAdmin).length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          _StatItem(label: AppLocalizations.of(context)!.translate('all'), value: users.length.toString(), color: Colors.blue, isDark: isDark, isCompact: isCompact),
          _StatItem(label: AppLocalizations.of(context)!.translate('active'), value: active.toString(), color: Colors.green, isDark: isDark, isCompact: isCompact),
          _StatItem(label: AppLocalizations.of(context)!.translate('blocked'), value: blocked.toString(), color: Colors.red, isDark: isDark, isCompact: isCompact),
          _StatItem(label: AppLocalizations.of(context)!.translate('admins'), value: admins.toString(), color: Colors.orange, isDark: isDark, isCompact: isCompact),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.translate('search_users_hint'),
              prefixIcon: const Icon(Icons.search_rounded),
              fillColor: AppColors.card(isDark),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(AppLocalizations.of(context)!.translate('all_roles'), _selectedRole == null, () => setState(() => _selectedRole = null), isDark),
                const SizedBox(width: 8),
                ...UserRole.values.map((r) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: _buildFilterChip(r.name.toUpperCase(), _selectedRole == r, () => setState(() => _selectedRole = r), isDark),
                )),
                const VerticalDivider(width: 20),
                _buildFilterChip(AppLocalizations.of(context)!.translate('all_status'), _isBlockedFilter == null, () => setState(() => _isBlockedFilter = null), isDark),
                const SizedBox(width: 8),
                _buildFilterChip(AppLocalizations.of(context)!.translate('active'), _isBlockedFilter == false, () => setState(() => _isBlockedFilter = false), isDark),
                const SizedBox(width: 8),
                _buildFilterChip(AppLocalizations.of(context)!.translate('blocked'), _isBlockedFilter == true, () => setState(() => _isBlockedFilter = true), isDark),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.text(isDark)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.accent,
      backgroundColor: AppColors.card(isDark),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isSelected ? AppColors.accent : AppColors.border(isDark))),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 64, color: AppColors.muted(isDark)),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context)!.translate('no_users_found'), style: GoogleFonts.inter(color: AppColors.muted(isDark))),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;
  final bool isCompact;
  const _StatItem({required this.label, required this.value, required this.color, required this.isDark, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: isCompact ? 16 : 18, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatefulWidget {
  final User user;
  final bool isDark;
  const _UserCard({required this.user, required this.isDark});

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card(widget.isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(widget.isDark)),
        boxShadow: widget.isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          ListTile(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            leading: CircleAvatar(
              backgroundColor: AppColors.accent.withOpacity(0.1),
              child: Text(widget.user.username[0].toUpperCase(), style: const TextStyle(color: AppColors.accent)),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.user.username,
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _RoleBadge(role: widget.user.role),
              ],
            ),
            subtitle: Text(
              widget.user.email,
              style: const TextStyle(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(_isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded),
          ),
          if (_isExpanded) ...[
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildDetailRow(AppLocalizations.of(context)!.translate('user_id'), widget.user.id),
                  _buildDetailRow(AppLocalizations.of(context)!.translate('total_accounts'), widget.user.accounts.length.toString()),
                  _buildDetailRow(AppLocalizations.of(context)!.translate('blocked_label'), widget.user.isBlocked ? AppLocalizations.of(context)!.translate('confirm_transfer').replaceAll('Confirm ', '') : 'NO', valueColor: widget.user.isBlocked ? Colors.red : Colors.green),
                  _buildDetailRow(AppLocalizations.of(context)!.translate('failed_logins'), widget.user.failedLoginCount.toString()),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: widget.user.isBlocked ? Colors.green : Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => userProvider.toggleUserBlock(widget.user),
                        icon: Icon(widget.user.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded, size: 18),
                        label: Text(widget.user.isBlocked ? AppLocalizations.of(context)!.translate('unblock') : AppLocalizations.of(context)!.translate('block')),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => _showRoleDialog(context, widget.user),
                        icon: const Icon(Icons.shield_rounded, size: 18),
                        label: Text(AppLocalizations.of(context)!.translate('change_role')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: valueColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showRoleDialog(BuildContext context, User targetUser) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.translate('change_role_for').replaceAll('{}', targetUser.username)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: UserRole.values.map((role) {
            return ListTile(
              title: Text(role.name.toUpperCase(), style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              leading: Radio<UserRole>(value: role, groupValue: targetUser.role, onChanged: (_) {}),
              onTap: () {
                userProvider.changeUserRole(targetUser, role);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    Color color = role == UserRole.admin ? Colors.red : (role == UserRole.auditor ? Colors.orange : Colors.blue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.3))),
      child: Text(role.name.toUpperCase(), style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold)),
    );
  }
}
