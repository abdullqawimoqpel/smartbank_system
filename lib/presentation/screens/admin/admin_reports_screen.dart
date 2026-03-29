import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/loading_overlay.dart';
import '../../providers/auth_provider.dart';

/// شاشة تقارير المسؤول
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _reportType = 'transactions';
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isAdmin) {
      return const Center(child: Text('Access Denied'));
    }

    return LoadingOverlay(
      isLoading: _isGenerating,
      loadingMessage: 'Generating report...',
      child: Scaffold(
        appBar: AppBar(title: const Text('Reports')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // نوع التقرير
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Report Type',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ..._buildReportTypeOptions(),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // نطاق التاريخ
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Date Range',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildDateRangePicker(),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // خيارات التصدير
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Export Options',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildExportButton('PDF', Icons.picture_as_pdf,
                            Colors.red, () => _generateReport('pdf')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildExportButton('Excel', Icons.table_chart,
                            Colors.green, () => _generateReport('excel')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildExportButton('CSV', Icons.text_snippet,
                            Colors.blue, () => _generateReport('csv')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildExportButton('Print', Icons.print,
                            Colors.orange, () => _generateReport('print')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // معاينة سريعة (يمكن إضافة رسم بياني أو جدول هنا)
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quick Preview',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.insert_chart,
                              size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Preview will be shown here',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildReportTypeOptions() {
    final types = [
      {
        'value': 'transactions',
        'label': 'Transaction Report',
        'icon': Icons.history
      },
      {'value': 'users', 'label': 'User Report', 'icon': Icons.people},
      {
        'value': 'accounts',
        'label': 'Account Report',
        'icon': Icons.account_balance
      },
      {'value': 'fraud', 'label': 'Fraud Alert Report', 'icon': Icons.warning},
      {
        'value': 'financial',
        'label': 'Financial Summary',
        'icon': Icons.analytics
      },
      {'value': 'audit', 'label': 'Audit Log', 'icon': Icons.security},
    ];

    return types.map((type) {
      return RadioListTile<String>(
        title: Row(
          children: [
            Icon(type['icon'] as IconData, size: 20),
            const SizedBox(width: 8),
            Text(type['label'] as String),
          ],
        ),
        value: type['value'] as String,
        groupValue: _reportType,
        onChanged: (value) => setState(() => _reportType = value!),
      );
    }).toList();
  }

  Widget _buildDateRangePicker() {
    return Column(
      children: [
        ListTile(
          title: const Text('Start Date'),
          subtitle: Text(_startDate.toString().split(' ')[0]),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _startDate,
              firstDate: DateTime(2020),
              lastDate: _endDate,
            );
            if (date != null) setState(() => _startDate = date);
          },
        ),
        ListTile(
          title: const Text('End Date'),
          subtitle: Text(_endDate.toString().split(' ')[0]),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _endDate,
              firstDate: _startDate,
              lastDate: DateTime.now(),
            );
            if (date != null) setState(() => _endDate = date);
          },
        ),
      ],
    );
  }

  Widget _buildExportButton(
      String label, IconData icon, Color color, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _generateReport(String format) async {
    setState(() => _isGenerating = true);
    // محاكاة توليد التقرير
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isGenerating = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('Report generated successfully ($format)'),
          backgroundColor: Colors.green),
    );
  }
}
