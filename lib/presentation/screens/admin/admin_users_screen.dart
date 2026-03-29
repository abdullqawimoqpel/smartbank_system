import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/savings_account.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _searchQuery = '';
  String _filterRole = 'all';
  bool _showBlockedOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).loadAllUsers();
    });
  }

  List<User> _getFilteredUsers(List<User> users) {
    return users.where((user) {
      if (_searchQuery.isNotEmpty &&
          !user.username.toLowerCase().contains(_searchQuery.toLowerCase()) &&
          !user.email.toLowerCase().contains(_searchQuery.toLowerCase()))
        return false;
      if (_filterRole != 'all') {
        if (_filterRole == 'admin' && user.role != UserRole.admin) return false;
        if (_filterRole == 'customer' && user.role != UserRole.customer)
          return false;
        if (_filterRole == 'auditor' && user.role != UserRole.auditor)
          return false;
      }
      if (_showBlockedOnly && !user.isBlocked) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final users = _getFilteredUsers(adminProvider.allUsers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                      hintText: 'Search users...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                          label: const Text('All'),
                          selected: _filterRole == 'all',
                          onSelected: (s) =>
                              setState(() => _filterRole = 'all')),
                      const SizedBox(width: 8),
                      FilterChip(
                          label: const Text('Admin'),
                          selected: _filterRole == 'admin',
                          onSelected: (s) =>
                              setState(() => _filterRole = 'admin')),
                      const SizedBox(width: 8),
                      FilterChip(
                          label: const Text('Customer'),
                          selected: _filterRole == 'customer',
                          onSelected: (s) =>
                              setState(() => _filterRole = 'customer')),
                      const SizedBox(width: 8),
                      FilterChip(
                          label: const Text('Auditor'),
                          selected: _filterRole == 'auditor',
                          onSelected: (s) =>
                              setState(() => _filterRole = 'auditor')),
                      const SizedBox(width: 8),
                      FilterChip(
                          label: const Text('Blocked Only'),
                          selected: _showBlockedOnly,
                          onSelected: (s) =>
                              setState(() => _showBlockedOnly = s)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => adminProvider.loadAllUsers(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) => _buildUserCard(users[index]),
        ),
      ),
    );
  }

  Widget _buildUserCard(User user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getUserRoleColor(user.role).withOpacity(0.1),
          child: Text(user.username[0].toUpperCase(),
              style: TextStyle(
                  color: _getUserRoleColor(user.role),
                  fontWeight: FontWeight.bold)),
        ),
        title: Text(user.username,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: _getUserRoleColor(user.role).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(user.role.toString().split('.').last,
                      style: TextStyle(
                          color: _getUserRoleColor(user.role), fontSize: 10)),
                ),
                const SizedBox(width: 8),
                if (user.isBlocked)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Text('BLOCKED',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ],
        ),
        children: [
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...user.accounts.map((account) => _buildAccountInfo(account)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Accounts', '${user.accounts.length}',
                        Icons.account_balance),
                    _buildStatItem(
                        'Transactions',
                        '${user.accounts.fold(0, (sum, a) => sum + a.transactions.length)}',
                        Icons.history),
                    _buildStatItem(
                        'Total Balance',
                        '\$${user.accounts.fold(0, (sum, a) => sum + a.balance)}',
                        Icons.attach_money),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                        child: ElevatedButton(
                            onPressed: () => _showUserDetailsDialog(user),
                            child: const Text('View Details'))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: ElevatedButton(
                            onPressed: () => _showEditRoleDialog(user),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue),
                            child: const Text('Edit Role'))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _toggleBlockUser(user),
                        style: OutlinedButton.styleFrom(
                            foregroundColor:
                                user.isBlocked ? Colors.green : Colors.red,
                            side: BorderSide(
                                color: user.isBlocked
                                    ? Colors.green
                                    : Colors.red)),
                        child: Text(
                            user.isBlocked ? 'Unblock User' : 'Block User'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showDeleteUserDialog(user),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red)),
                        child: const Text('Delete User'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInfo(AccountEntity account) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(
              account is SavingsAccount ? Icons.savings : Icons.account_balance,
              size: 20,
              color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account: ${account.id.substring(0, 8)}...',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text('Balance: ${account.balance} ${account.currency.symbol}',
                    style: TextStyle(
                        color:
                            account.balance > 0 ? Colors.green : Colors.red)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: account is SavingsAccount
                    ? Colors.orange.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Text(account is SavingsAccount ? 'Savings' : 'Checking',
                style: TextStyle(
                    color:
                        account is SavingsAccount ? Colors.orange : Colors.blue,
                    fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }

  Color _getUserRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.auditor:
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  void _showUserDetailsDialog(User user) {/* ... */}
  void _showEditRoleDialog(User user) {/* ... */}
  void _toggleBlockUser(User user) {/* ... */}
  void _showDeleteUserDialog(User user) {/* ... */}
}
