import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/loading_overlay.dart';
import '../../../domain/entities/account_entity.dart';
import '../../../domain/entities/currency.dart';
import '../../../domain/entities/user.dart';
import '../../../services/currency_service.dart';
import '../../../domain/entities/savings_account.dart';
import '../../../domain/entities/bank_account.dart';
import '../../../generated/l10n.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transfer Money'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.swap_horiz), text: 'My Accounts'),
            Tab(icon: Icon(Icons.people), text: 'To Beneficiary'),
            Tab(icon: Icon(Icons.credit_card), text: 'By Card'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          MyAccountsTransferTab(),
          BeneficiaryTransferTab(),
          CardTransferTab(),
        ],
      ),
    );
  }
}

// تبويب التحويل بين حساباتي
class MyAccountsTransferTab extends StatefulWidget {
  const MyAccountsTransferTab({super.key});

  @override
  State<MyAccountsTransferTab> createState() => _MyAccountsTransferTabState();
}

class _MyAccountsTransferTabState extends State<MyAccountsTransferTab> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  AccountEntity? _fromAccount;
  AccountEntity? _toAccount;
  int _convertedAmount = 0;
  double _exchangeRate = 1.0;
  bool _showPreview = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    if (user == null || user.accounts.isEmpty) {
      return const Center(child: Text('No accounts found'));
    }
    final myAccounts = user.accounts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // من حساب
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('From Account',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<AccountEntity>(
                    value: _fromAccount,
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                    hint: const Text('Select source account'),
                    items: myAccounts
                        .map((acc) => DropdownMenuItem(
                              value: acc,
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: acc is SavingsAccount
                                          ? Colors.orange.withOpacity(0.1)
                                          : Colors.blue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                        acc is SavingsAccount
                                            ? Icons.savings
                                            : Icons.account_balance,
                                        color: acc is SavingsAccount
                                            ? Colors.orange
                                            : Colors.blue),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(acc.ownerName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                            '${acc.balance} ${acc.currency.symbol}',
                                            style: TextStyle(
                                                color: acc.balance > 0
                                                    ? Colors.green
                                                    : Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _fromAccount = value;
                        _showPreview = false;
                      });
                      _calculateConversion();
                    },
                    validator: (value) =>
                        value == null ? 'Select source account' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // إلى حساب
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('To Account',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<AccountEntity>(
                    value: _toAccount,
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                    hint: const Text('Select destination account'),
                    items: myAccounts
                        .where((a) => a.id != _fromAccount?.id)
                        .map((acc) => DropdownMenuItem(
                              value: acc,
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: acc is SavingsAccount
                                          ? Colors.orange.withOpacity(0.1)
                                          : Colors.blue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                        acc is SavingsAccount
                                            ? Icons.savings
                                            : Icons.account_balance,
                                        color: acc is SavingsAccount
                                            ? Colors.orange
                                            : Colors.blue),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(acc.ownerName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                            '${acc.balance} ${acc.currency.symbol}',
                                            style: TextStyle(
                                                color: acc.balance > 0
                                                    ? Colors.green
                                                    : Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _toAccount = value;
                        _showPreview = false;
                      });
                      _calculateConversion();
                    },
                    validator: (value) =>
                        value == null ? 'Select destination account' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // المبلغ
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Amount',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixText: _fromAccount?.currency.symbol ?? '',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (_fromAccount != null &&
                          _toAccount != null &&
                          value.isNotEmpty) {
                        _calculateConversion();
                        setState(() => _showPreview = true);
                      } else {
                        setState(() => _showPreview = false);
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter amount';
                      final amount = int.tryParse(value);
                      if (amount == null || amount <= 0) return 'Valid amount';
                      if (_fromAccount != null &&
                          amount > _fromAccount!.balance)
                        return 'Insufficient balance';
                      return null;
                    },
                  ),
                ],
              ),
            ),

            // معاينة التحويل
            if (_showPreview && _fromAccount != null && _toAccount != null) ...[
              const SizedBox(height: 16),
              GlassCard(
                color: Colors.blue.withOpacity(0.1),
                child: Column(
                  children: [
                    const Text('Transfer Preview',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildPreviewRow('From',
                        '${_fromAccount!.ownerName} (${_fromAccount!.currency.symbol})'),
                    _buildPreviewRow('To',
                        '${_toAccount!.ownerName} (${_toAccount!.currency.symbol})'),
                    _buildPreviewRow('You send',
                        '${_amountController.text} ${_fromAccount!.currency.symbol}'),
                    if (_fromAccount!.currency != _toAccount!.currency) ...[
                      _buildPreviewRow('Exchange Rate',
                          '1 ${_fromAccount!.currency.symbol} = ${_exchangeRate.toStringAsFixed(2)} ${_toAccount!.currency.symbol}',
                          icon: Icons.currency_exchange),
                      _buildPreviewRow('Recipient receives',
                          '$_convertedAmount ${_toAccount!.currency.symbol}',
                          isHighlight: true),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Row(
                        children: [
                          Icon(Icons.info, size: 16, color: Colors.blue),
                          SizedBox(width: 8),
                          Expanded(
                              child: Text(
                                  'This transfer is between your own accounts and will be processed immediately',
                                  style: TextStyle(fontSize: 12))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _validateAndTransfer,
                child: const Text('Transfer', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateConversion() {
    if (_fromAccount == null ||
        _toAccount == null ||
        _amountController.text.isEmpty) return;
    final amount = int.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;
    final cs = CurrencyService();
    _exchangeRate = cs.getRate(_fromAccount!.currency, _toAccount!.currency);
    _convertedAmount =
        cs.convertInt(amount, _fromAccount!.currency, _toAccount!.currency);
    setState(() {});
  }

  Widget _buildPreviewRow(String label, String value,
      {IconData? icon, bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (icon != null) Icon(icon, size: 16, color: Colors.grey),
          Expanded(
              child: Text(label, style: TextStyle(color: Colors.grey[600]))),
          Text(value,
              style: TextStyle(
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                  color: isHighlight ? Colors.green : null)),
        ],
      ),
    );
  }

  Future<void> _validateAndTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.parse(_amountController.text);
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Transfer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to transfer:'),
            const SizedBox(height: 16),
            Text('$amount ${_fromAccount!.currency.symbol}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('to ${_toAccount!.ownerName}'),
            if (_fromAccount!.currency != _toAccount!.currency)
              const SizedBox(height: 8),
            Text(
                'They will receive: $_convertedAmount ${_toAccount!.currency.symbol}',
                style: const TextStyle(color: Colors.green)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (confirm != true) return;
    final success = await accountProvider.transfer(_toAccount!, amount);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Transfer completed'), backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(accountProvider.error ?? 'Transfer failed'),
          backgroundColor: Colors.red));
    }
  }
}

// Tab content below...

// ===================== تبويب التحويل إلى مستفيد =====================
class BeneficiaryTransferTab extends StatefulWidget {
  const BeneficiaryTransferTab({super.key});

  @override
  State<BeneficiaryTransferTab> createState() => _BeneficiaryTransferTabState();
}

class _BeneficiaryTransferTabState extends State<BeneficiaryTransferTab> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _searchController = TextEditingController();

  AccountEntity? _fromAccount;
  User? _selectedBeneficiary;
  List<User> _beneficiaries = [];
  List<User> _filteredBeneficiaries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBeneficiaries();
    _searchController.addListener(_filterBeneficiaries);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBeneficiaries() async {
    setState(() => _isLoading = true);
    // محاكاة تحميل المستفيدين – في التطبيق الحقيقي تجلب من قاعدة البيانات
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _beneficiaries = [
        User(
          id: 'user2',
          username: 'ahmed_ali',
          passwordHash: '',
          passwordSalt: '',
          email: 'ahmed@example.com',
          accounts: [
            BankAccount(
              id: 'acc2',
              ownerName: 'Ahmed Ali',
              currency: Currency.USD,
              createdAt: DateTime.now(),
              balance: 5000,
            ),
          ],
          role: UserRole.customer,
          createdAt: DateTime.now(),
        ),
        User(
          id: 'user3',
          username: 'sara_mohammed',
          passwordHash: '',
          passwordSalt: '',
          email: 'sara@example.com',
          accounts: [
            BankAccount(
              id: 'acc3',
              ownerName: 'Sara Mohammed',
              currency: Currency.SAR,
              createdAt: DateTime.now(),
              balance: 3000,
            ),
          ],
          role: UserRole.customer,
          createdAt: DateTime.now(),
        ),
      ];
      _filteredBeneficiaries = _beneficiaries;
      _isLoading = false;
    });
  }

  void _filterBeneficiaries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBeneficiaries = _beneficiaries.where((user) {
        return user.username.toLowerCase().contains(query) ||
            user.accounts.first.ownerName.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    if (user == null || user.accounts.isEmpty) {
      return const Center(child: Text('No accounts found'));
    }
    final myAccounts = user.accounts;

    return LoadingOverlay(
      isLoading: _isLoading,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // من حساب
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('From Account',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<AccountEntity>(
                      value: _fromAccount,
                      decoration:
                          const InputDecoration(border: OutlineInputBorder()),
                      hint: const Text('Select source account'),
                      items: myAccounts
                          .map((acc) => DropdownMenuItem(
                                value: acc,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: acc is SavingsAccount
                                            ? Colors.orange.withOpacity(0.1)
                                            : Colors.blue.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                          acc is SavingsAccount
                                              ? Icons.savings
                                              : Icons.account_balance,
                                          color: acc is SavingsAccount
                                              ? Colors.orange
                                              : Colors.blue),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(acc.ownerName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Text(
                                              '${acc.balance} ${acc.currency.symbol}',
                                              style: TextStyle(
                                                  color: acc.balance > 0
                                                      ? Colors.green
                                                      : Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _fromAccount = value),
                      validator: (value) =>
                          value == null ? 'Select source account' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // بحث عن مستفيد
              GlassCard(
                child: Column(
                  children: [
                    const Text('Search Beneficiary',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search by name or username',
                        border: const OutlineInputBorder(),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // قائمة المستفيدين
              GlassCard(
                child: Column(
                  children: [
                    const Text('Select Beneficiary',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _filteredBeneficiaries.isEmpty
                        ? const Center(
                            child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('No beneficiaries found')))
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredBeneficiaries.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final beneficiary = _filteredBeneficiaries[index];
                              final account = beneficiary.accounts.first;
                              final isSelected =
                                  _selectedBeneficiary?.id == beneficiary.id;
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isSelected
                                      ? Colors.green
                                      : Colors.blue.withOpacity(0.1),
                                  child: Text(
                                    beneficiary.username[0].toUpperCase(),
                                    style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.blue),
                                  ),
                                ),
                                title: Text(account.ownerName),
                                subtitle: Text('@${beneficiary.username}'),
                                trailing: Text(
                                  '${account.balance} ${account.currency.symbol}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                selected: isSelected,
                                selectedTileColor: Colors.blue.withOpacity(0.1),
                                onTap: () => setState(
                                    () => _selectedBeneficiary = beneficiary),
                              );
                            },
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // المبلغ
              GlassCard(
                child: Column(
                  children: [
                    const Text('Amount',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.attach_money),
                        suffixText: _fromAccount?.currency.symbol ?? '',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Enter amount';
                        final amt = int.tryParse(value);
                        if (amt == null || amt <= 0) return 'Valid amount';
                        if (_fromAccount != null && amt > _fromAccount!.balance)
                          return 'Insufficient balance';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // معلومات المستفيد المحدد
              if (_selectedBeneficiary != null) ...[
                GlassCard(
                  color: Colors.green.withOpacity(0.1),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.green.withOpacity(0.2),
                        child: Text(
                          _selectedBeneficiary!.username[0].toUpperCase(),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_selectedBeneficiary!.accounts.first.ownerName,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            Text('@${_selectedBeneficiary!.username}'),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(
                                'Will receive in ${_selectedBeneficiary!.accounts.first.currency.symbol}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.green),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // زر التحويل
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _validateAndTransferToBeneficiary,
                  child: const Text('Transfer to Beneficiary',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndTransferToBeneficiary() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBeneficiary == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a beneficiary'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final amount = int.parse(_amountController.text);
    final toAccount = _selectedBeneficiary!.accounts.first;
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);
    final currencyService = CurrencyService();

    int finalAmount = amount;
    String message = '';
    if (_fromAccount!.currency != toAccount.currency) {
      finalAmount = currencyService.convertInt(
          amount, _fromAccount!.currency, toAccount.currency);
      message = 'They will receive: $finalAmount ${toAccount.currency.symbol}';
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Transfer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You are about to transfer:'),
            const SizedBox(height: 16),
            Text('$amount ${_fromAccount!.currency.symbol}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('to ${toAccount.ownerName}'),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(message, style: const TextStyle(color: Colors.green)),
            ],
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Confirm')),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await accountProvider.transfer(toAccount, amount,
        description: 'Transfer to ${toAccount.ownerName}');
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Transfer completed'), backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(accountProvider.error ?? 'Transfer failed'),
          backgroundColor: Colors.red));
    }
  }
}

// ===================== تبويب التحويل عبر البطاقة =====================
class CardTransferTab extends StatefulWidget {
  const CardTransferTab({super.key});

  @override
  State<CardTransferTab> createState() => _CardTransferTabState();
}

class _CardTransferTabState extends State<CardTransferTab> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  AccountEntity? _fromAccount;
  bool _isValidating = false;
  bool _cardValid = false;

  @override
  void dispose() {
    _amountController.dispose();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _validateCard() {
    setState(() => _isValidating = true);
    // محاكاة التحقق من البطاقة (مثلاً من خلال API خارجي)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isValidating = false;
          final cardNumber = _cardNumberController.text.replaceAll(' ', '');
          _cardValid = cardNumber.length == 16;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    if (user == null || user.accounts.isEmpty) {
      return const Center(child: Text('No accounts found'));
    }
    final myAccounts = user.accounts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // من حساب
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('From Account',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<AccountEntity>(
                    value: _fromAccount,
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                    hint: const Text('Select source account'),
                    items: myAccounts
                        .map((acc) => DropdownMenuItem(
                              value: acc,
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: acc is SavingsAccount
                                          ? Colors.orange.withOpacity(0.1)
                                          : Colors.blue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                        acc is SavingsAccount
                                            ? Icons.savings
                                            : Icons.account_balance,
                                        color: acc is SavingsAccount
                                            ? Colors.orange
                                            : Colors.blue),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(acc.ownerName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                            '${acc.balance} ${acc.currency.symbol}',
                                            style: TextStyle(
                                                color: acc.balance > 0
                                                    ? Colors.green
                                                    : Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _fromAccount = value),
                    validator: (value) =>
                        value == null ? 'Select source account' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // معلومات البطاقة
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Card Details',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  // رقم البطاقة (مع تنسيق تلقائي)
                  TextFormField(
                    controller: _cardNumberController,
                    keyboardType: TextInputType.number,
                    maxLength: 19,
                    decoration: InputDecoration(
                      labelText: 'Card Number',
                      prefixIcon: const Icon(Icons.credit_card),
                      suffixIcon: _cardValid
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      final text = value.replaceAll(' ', '');
                      if (text.length > 16) return;
                      final buffer = StringBuffer();
                      for (int i = 0; i < text.length; i++) {
                        if (i > 0 && i % 4 == 0) buffer.write(' ');
                        buffer.write(text[i]);
                      }
                      _cardNumberController.value = TextEditingValue(
                        text: buffer.toString(),
                        selection:
                            TextSelection.collapsed(offset: buffer.length),
                      );
                      if (text.length == 16) {
                        _validateCard();
                      } else {
                        setState(() => _cardValid = false);
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Enter card number';
                      final clean = value.replaceAll(' ', '');
                      if (clean.length != 16)
                        return 'Card number must be 16 digits';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cardHolderController,
                    decoration: const InputDecoration(
                      labelText: 'Card Holder Name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _expiryController,
                          keyboardType: TextInputType.number,
                          maxLength: 5,
                          decoration: const InputDecoration(
                            labelText: 'MM/YY',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            final text = value.replaceAll('/', '');
                            if (text.length > 4) return;
                            if (text.length >= 3) {
                              _expiryController.value = TextEditingValue(
                                text:
                                    '${text.substring(0, 2)}/${text.substring(2)}',
                                selection: TextSelection.collapsed(offset: 5),
                              );
                            }
                          },
                          validator: (value) => value == null || value.isEmpty
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          keyboardType: TextInputType.number,
                          maxLength: 3,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'CVV',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Required';
                            if (value.length != 3) return 'Invalid CVV';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_isValidating) ...[
                    const SizedBox(height: 16),
                    const Center(
                        child: Column(children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Validating card...')
                    ])),
                  ],
                  if (_cardValid) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Row(
                        children: [
                          Icon(Icons.verified, color: Colors.green),
                          SizedBox(width: 8),
                          Expanded(
                              child: Text('Card verified successfully',
                                  style: TextStyle(color: Colors.green))),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // المبلغ
            GlassCard(
              child: Column(
                children: [
                  const Text('Amount',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.attach_money),
                      suffixText: _fromAccount?.currency.symbol ?? '',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter amount';
                      final amt = int.tryParse(value);
                      if (amt == null || amt <= 0) return 'Valid amount';
                      if (_fromAccount != null && amt > _fromAccount!.balance)
                        return 'Insufficient balance';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // تحذير أمني
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.security, color: Colors.orange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'For security reasons, card details are encrypted and we never store your CVV.',
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // زر التحويل
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _cardValid ? _validateAndTransferByCard : null,
                child: const Text('Transfer by Card',
                    style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _validateAndTransferByCard() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_cardValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please verify card first'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final amount = int.parse(_amountController.text);
    final accountProvider =
        Provider.of<AccountProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Card Transfer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You are about to transfer:'),
            const SizedBox(height: 16),
            Text('$amount ${_fromAccount!.currency.symbol}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                'to card ending in ${_cardNumberController.text.substring(_cardNumberController.text.length - 4)}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Confirm')),
        ],
      ),
    );

    if (confirm != true) return;

    // هنا سيتم تنفيذ التحويل عبر البطاقة (يحتاج إلى API خارجي)
    // في هذا المثال نقوم بمحاكاة النجاح
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pop(context); // إغلاق حوار التحميل
    Navigator.pop(context); // العودة للشاشة السابقة

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Transfer by card initiated successfully'),
          backgroundColor: Colors.green),
    );
  }
}
