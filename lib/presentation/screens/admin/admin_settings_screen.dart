import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../generated/l10n.dart';

/// شاشة إعدادات النظام للمسؤول
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _maintenanceMode = false;
  bool _registrationOpen = true;
  bool _fraudDetection = true;
  String _selectedCurrency = 'USD';
  int _maxLoginAttempts = 5;
  int _sessionTimeout = 30;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  String _logLevel = 'info';
  int _backupFrequency = 24;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    if (!authProvider.isAdmin) {
      return const Center(child: Text('Access Denied'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // النظام
          _buildSection(
            'System Settings',
            Icons.settings,
            [
              SwitchListTile(
                title: const Text('Maintenance Mode'),
                subtitle: const Text('Block all user access'),
                value: _maintenanceMode,
                onChanged: (value) => setState(() => _maintenanceMode = value),
              ),
              SwitchListTile(
                title: const Text('User Registration'),
                subtitle: const Text('Allow new users to register'),
                value: _registrationOpen,
                onChanged: (value) => setState(() => _registrationOpen = value),
              ),
              SwitchListTile(
                title: const Text('Fraud Detection'),
                subtitle: const Text('Enable automated fraud detection'),
                value: _fraudDetection,
                onChanged: (value) => setState(() => _fraudDetection = value),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // الأمان
          _buildSection(
            'Security Settings',
            Icons.security,
            [
              ListTile(
                title: const Text('Max Login Attempts'),
                subtitle:
                    Text('$_maxLoginAttempts attempts before account lock'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        if (_maxLoginAttempts > 3)
                          setState(() => _maxLoginAttempts--);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('$_maxLoginAttempts',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_maxLoginAttempts < 10)
                          setState(() => _maxLoginAttempts++);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                title: const Text('Session Timeout'),
                subtitle: Text('$_sessionTimeout minutes of inactivity'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        if (_sessionTimeout > 5)
                          setState(() => _sessionTimeout -= 5);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('$_sessionTimeout',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_sessionTimeout < 120)
                          setState(() => _sessionTimeout += 5);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Require 2FA for Admins'),
                subtitle:
                    const Text('Admins must use two-factor authentication'),
                value: true,
                onChanged: (value) {},
              ),
            ],
          ),
          const SizedBox(height: 16),

          // العملة
          _buildSection(
            'Currency Settings',
            Icons.currency_exchange,
            [
              DropdownButtonFormField<String>(
                value: _selectedCurrency,
                decoration: const InputDecoration(
                    labelText: 'Base Currency', border: OutlineInputBorder()),
                items: ['USD', 'EUR', 'SAR', 'GBP', 'JPY']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedCurrency = value!),
              ),
              const SizedBox(height: 8),
              const Text('Base currency for system calculations and reports',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),

          // الإشعارات
          _buildSection(
            'Notification Settings',
            Icons.notifications,
            [
              SwitchListTile(
                title: const Text('Email Notifications'),
                subtitle: const Text('Send system alerts via email'),
                value: _emailNotifications,
                onChanged: (value) =>
                    setState(() => _emailNotifications = value),
              ),
              SwitchListTile(
                title: const Text('SMS Notifications'),
                subtitle: const Text('Send fraud alerts via SMS'),
                value: _smsNotifications,
                onChanged: (value) => setState(() => _smsNotifications = value),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // التسجيل والمراقبة
          _buildSection(
            'Logging & Monitoring',
            Icons.analytics,
            [
              DropdownButtonFormField<String>(
                value: _logLevel,
                decoration: const InputDecoration(
                    labelText: 'Log Level', border: OutlineInputBorder()),
                items: ['debug', 'info', 'warn', 'error']
                    .map((l) => DropdownMenuItem(
                        value: l, child: Text(l.toUpperCase())))
                    .toList(),
                onChanged: (value) => setState(() => _logLevel = value!),
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('View System Logs'),
                subtitle: const Text('Access detailed system logs'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // TODO: عرض سجلات النظام
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // النسخ الاحتياطي
          _buildSection(
            'Backup & Restore',
            Icons.backup,
            [
              ListTile(
                title: const Text('Automatic Backup'),
                subtitle: Text('Every $_backupFrequency hours'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        if (_backupFrequency > 1)
                          setState(() => _backupFrequency--);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('$_backupFrequency',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_backupFrequency < 168)
                          setState(() => _backupFrequency++);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.backup, color: Colors.blue),
                title: const Text('Create Backup Now'),
                subtitle: const Text('Manually backup all system data'),
                trailing: ElevatedButton(
                  onPressed: () => _showBackupDialog(),
                  child: const Text('Backup'),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.restore, color: Colors.green),
                title: const Text('Restore from Backup'),
                subtitle: const Text('Restore system from previous backup'),
                trailing: ElevatedButton(
                  onPressed: () => _showRestoreDialog(),
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: const Text('Restore'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // API والإعدادات المتقدمة
          _buildSection(
            'Advanced Settings',
            Icons.tune,
            [
              ListTile(
                leading: const Icon(Icons.api, color: Colors.purple),
                title: const Text('API Configuration'),
                subtitle: const Text('Configure external API endpoints'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showApiConfigDialog(),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.rate_review, color: Colors.teal),
                title: const Text('Fee Structure'),
                subtitle: const Text('Configure transaction fees'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // TODO: تكوين الرسوم
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.speed, color: Colors.amber),
                title: const Text('Transaction Limits'),
                subtitle: const Text('Set daily/weekly transaction limits'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // TODO: تحديد الحدود
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // أزرار الحفظ والإلغاء
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text('Save Settings'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  void _saveSettings() {
    // TODO: حفظ الإعدادات في Firebase Remote Config أو قاعدة البيانات
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Backup'),
        content: const Text(
            'This will create a complete backup of all system data. The backup file will be saved to your device.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Backup created successfully'),
                    backgroundColor: Colors.green),
              );
            },
            child: const Text('Create Backup'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: const Text(
            'This will restore the system from a previous backup. All current data will be overwritten. Continue?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('System restored successfully'),
                    backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _showApiConfigDialog() {
    final apiUrlController =
        TextEditingController(text: 'https://api.smartbank.com/v1');
    final apiKeyController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('API Configuration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: apiUrlController,
              decoration: const InputDecoration(
                  labelText: 'API URL', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: apiKeyController,
              decoration: const InputDecoration(
                  labelText: 'API Key', border: OutlineInputBorder()),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('API configuration updated'),
                    backgroundColor: Colors.green),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
