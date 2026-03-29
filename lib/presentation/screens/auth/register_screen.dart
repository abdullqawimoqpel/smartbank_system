//import 'package:smartbank_system/domain/entities/currency.dart';
//import 'package:flutter/material.dart';
//import 'package:flutter/services.dart';
//import 'package:google_fonts/google_fonts.dart';
//import 'package:provider/provider.dart';
//import '../../providers/user_provider.dart';
//import '../common/premium_scaffold.dart';
//import '../../widgets/gradient_button.dart';
//import '../../widgets/glass_card.dart';
//import '../../theme/app_colors.dart';
//import '../../theme/responsive.dart';
//import '../../../core/localization/app_localizations.dart';
//import 'login_screen.dart';
//
//class RegisterScreen extends StatefulWidget {
//  const RegisterScreen({super.key});
//
//  @override
//  State<RegisterScreen> createState() => _RegisterScreenState();
//}
//
//class _RegisterScreenState extends State<RegisterScreen> {
//  final _formKey = GlobalKey<FormState>();
//  final _usernameCtrl = TextEditingController();
//  final _passwordCtrl = TextEditingController();
//  final _confirmPasswordCtrl = TextEditingController();
//  final _emailCtrl = TextEditingController();
//  final _nameCtrl = TextEditingController();
//  final _balanceCtrl = TextEditingController();
//  final _interestCtrl = TextEditingController(text: '5.0');
//  Currency _currency = Currency.USD;
//  String _accountType = 'checking';
//  bool _isSubmitting = false;
//  bool _obscure = true;
//
//  @override
//  void dispose() {
//    _usernameCtrl.dispose();
//    _passwordCtrl.dispose();
//    _confirmPasswordCtrl.dispose();
//    _emailCtrl.dispose();
//    _nameCtrl.dispose();
//    _balanceCtrl.dispose();
//    _interestCtrl.dispose();
//    super.dispose();
//  }
//
//  Future<void> _register() async {
//    if (!_formKey.currentState!.validate()) return;
//    HapticFeedback.lightImpact();
//    setState(() => _isSubmitting = true);
//
//    final provider = Provider.of<UserProvider>(context, listen: false);
//    final success = await provider.register(
//      username: _usernameCtrl.text.trim(),
//      password: _passwordCtrl.text,
//      email: _emailCtrl.text.trim(),
//      accountOwnerName: _nameCtrl.text.trim(),
//      accountCurrency: _currency,
//      initialBalance: int.tryParse(_balanceCtrl.text) ?? 0,
//      accountType: _accountType,
//      interestRate: double.tryParse(_interestCtrl.text) ?? 5.0,
//    );
//    if (!mounted) return;
//
//    if (success) {
//      ScaffoldMessenger.of(context).showSnackBar(
//        SnackBar(
//          content: Text(
//              AppLocalizations.of(context)!.translate('register_success'),
//              style: GoogleFonts.inter()),
//          backgroundColor: AppColors.success,
//          behavior: SnackBarBehavior.floating,
//          shape:
//              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//        ),
//      );
//      Navigator.pushReplacement(
//        context,
//        MaterialPageRoute(builder: (_) => const LoginScreen()),
//      );
//    } else {
//      setState(() => _isSubmitting = false);
//    }
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//    final isCompact = Responsive.isCompact(context);
//    final hPad = isCompact ? 18.0 : 24.0;
//    final vPad = isCompact ? 12.0 : 16.0;
//    final headerSize =
//        Responsive.scale(context, 20, minFactor: 0.85, maxFactor: 1.0);
//    final cardPadding =
//        Responsive.scale(context, 24, minFactor: 0.85, maxFactor: 1.0);
//
//    return PremiumScaffold(
//      body: SingleChildScrollView(
//        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
//        child: Column(
//          crossAxisAlignment: CrossAxisAlignment.stretch,
//          children: [
//            // Header
//            Row(
//              children: [
//                IconButton(
//                  onPressed: () => Navigator.pop(context),
//                  icon: Icon(Icons.arrow_back_ios_rounded,
//                      color: AppColors.text(isDark)),
//                ),
//                const Spacer(),
//                Text(
//                  AppLocalizations.of(context)!.translate('register'),
//                  style: GoogleFonts.inter(
//                    fontSize: headerSize,
//                    fontWeight: FontWeight.w600,
//                    color: AppColors.text(isDark),
//                  ),
//                  maxLines: 1,
//                  overflow: TextOverflow.ellipsis,
//                ),
//                const Spacer(),
//                const SizedBox(width: 48),
//              ],
//            ),
//            const SizedBox(height: 20),
//
//            GlassCard(
//              padding: EdgeInsets.all(cardPadding),
//              color: isDark
//                  ? AppColors.darkCard.withOpacity(0.7)
//                  : Colors.white.withOpacity(0.85),
//              child: Consumer<UserProvider>(
//                builder: (context, userProvider, _) {
//                  return Form(
//                    key: _formKey,
//                    child: Column(
//                      crossAxisAlignment: CrossAxisAlignment.stretch,
//                      children: [
//                        // Section: personal info
//                        _SectionLabel(
//                            AppLocalizations.of(context)!
//                                .translate('personal_info'),
//                            isDark),
//                        const SizedBox(height: 12),
//                        TextFormField(
//                          controller: _nameCtrl,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('full_name'),
//                            prefixIcon: const Icon(Icons.badge_outlined),
//                          ),
//                          validator: (v) => v == null || v.isEmpty
//                              ? AppLocalizations.of(context)!
//                                  .translate('fill_required_fields')
//                              : null,
//                        ),
//                        const SizedBox(height: 12),
//                        TextFormField(
//                          controller: _emailCtrl,
//                          keyboardType: TextInputType.emailAddress,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('email'),
//                            prefixIcon: const Icon(Icons.email_outlined),
//                          ),
//                          validator: (v) {
//                            if (v == null || v.isEmpty) {
//                              return AppLocalizations.of(context)!
//                                  .translate('fill_required_fields');
//                            }
//                            final emailRegex =
//                                RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//                            if (!emailRegex.hasMatch(v)) {
//                              return AppLocalizations.of(context)!
//                                  .translate('invalid_email');
//                            }
//                            return null;
//                          },
//                        ),
//                        const SizedBox(height: 12),
//                        TextFormField(
//                          controller: _usernameCtrl,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('username'),
//                            prefixIcon:
//                                const Icon(Icons.person_outline_rounded),
//                          ),
//                          validator: (v) {
//                            if (v == null || v.isEmpty) {
//                              return AppLocalizations.of(context)!
//                                  .translate('fill_required_fields');
//                            }
//                            if (v.length < 3)
//                              return AppLocalizations.of(context)!
//                                  .translate('min_3_chars');
//                            return null;
//                          },
//                        ),
//                        const SizedBox(height: 12),
//                        TextFormField(
//                          controller: _passwordCtrl,
//                          obscureText: _obscure,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('password'),
//                            prefixIcon: const Icon(Icons.lock_outline_rounded),
//                            suffixIcon: IconButton(
//                              icon: Icon(_obscure
//                                  ? Icons.visibility_off_rounded
//                                  : Icons.visibility_rounded),
//                              onPressed: () =>
//                                  setState(() => _obscure = !_obscure),
//                            ),
//                          ),
//                          validator: (v) {
//                            if (v == null || v.isEmpty)
//                              return AppLocalizations.of(context)!
//                                  .translate('fill_required_fields');
//                            if (v.length < 8)
//                              return AppLocalizations.of(context)!
//                                  .translate('min_8_chars');
//                            if (!v.contains(RegExp(r'[0-9]')))
//                              return AppLocalizations.of(context)!
//                                  .translate('password_needs_number');
//                            if (!v.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')))
//                              return AppLocalizations.of(context)!
//                                  .translate('password_needs_special');
//                            return null;
//                          },
//                        ),
//                        const SizedBox(height: 12),
//                        TextFormField(
//                          controller: _confirmPasswordCtrl,
//                          obscureText: true,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('confirm_password'),
//                            prefixIcon: const Icon(Icons.lock_outline_rounded),
//                          ),
//                          validator: (v) => v != _passwordCtrl.text
//                              ? AppLocalizations.of(context)!
//                                  .translate('passwords_do_not_match')
//                              : null,
//                        ),
//
//                        const SizedBox(height: 24),
//                        // Section: Account info
//                        _SectionLabel(
//                            AppLocalizations.of(context)!
//                                .translate('account_info'),
//                            isDark),
//                        const SizedBox(height: 12),
//
//                        // Account type
//                        DropdownButtonFormField<String>(
//                          value: _accountType,
//                          isExpanded: true,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('account_type'),
//                            prefixIcon: const Icon(
//                                Icons.account_balance_wallet_outlined),
//                          ),
//                          items: [
//                            DropdownMenuItem(
//                                value: 'checking',
//                                child: Text(
//                                  AppLocalizations.of(context)!
//                                      .translate('checking_account'),
//                                  maxLines: 1,
//                                  overflow: TextOverflow.ellipsis,
//                                )),
//                            DropdownMenuItem(
//                                value: 'savings',
//                                child: Text(
//                                  AppLocalizations.of(context)!
//                                      .translate('savings_account'),
//                                  maxLines: 1,
//                                  overflow: TextOverflow.ellipsis,
//                                )),
//                          ],
//                          onChanged: (v) {
//                            if (v != null) {
//                              setState(() => _accountType = v);
//                            }
//                          },
//                        ),
//                        const SizedBox(height: 12),
//
//                        // Interest rate (savings only)
//                        if (_accountType == 'savings') ...[
//                          TextFormField(
//                            controller: _interestCtrl,
//                            keyboardType: TextInputType.number,
//                            decoration: InputDecoration(
//                              hintText: AppLocalizations.of(context)!
//                                  .translate('annual_interest_rate'),
//                              prefixIcon: const Icon(Icons.percent_rounded),
//                            ),
//                            validator: (v) {
//                              final rate = double.tryParse(v ?? '');
//                              if (rate == null || rate <= 0 || rate > 100) {
//                                return AppLocalizations.of(context)!
//                                    .translate('invalid_rate');
//                              }
//                              return null;
//                            },
//                          ),
//                          const SizedBox(height: 12),
//                        ],
//
//                        // Balance
//                        TextFormField(
//                          controller: _balanceCtrl,
//                          keyboardType: TextInputType.number,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('initial_balance'),
//                            prefixIcon:
//                                const Icon(Icons.account_balance_outlined),
//                          ),
//                          validator: (v) {
//                            final val = int.tryParse(v ?? '');
//                            if (val == null || val <= 0) {
//                              return AppLocalizations.of(context)!
//                                  .translate('positive_integer');
//                            }
//                            return null;
//                          },
//                        ),
//                        const SizedBox(height: 12),
//
//                        // Currency
//                        DropdownButtonFormField<Currency>(
//                          value: _currency,
//                          isExpanded: true,
//                          decoration: InputDecoration(
//                            hintText: AppLocalizations.of(context)!
//                                .translate('currency'),
//                            prefixIcon:
//                                const Icon(Icons.currency_exchange_rounded),
//                          ),
//                          items: Currency.values
//                              .map((c) => DropdownMenuItem(
//                                  value: c,
//                                  child: Text(
//                                    '${c.name} (${c.symbol})',
//                                    maxLines: 1,
//                                    overflow: TextOverflow.ellipsis,
//                                  )))
//                              .toList(),
//                          onChanged: (v) {
//                            if (v != null) {
//                              setState(() => _currency = v);
//                            }
//                          },
//                        ),
//
//                        const SizedBox(height: 20),
//
//                        // Error
//                        if (userProvider.error != null)
//                          Padding(
//                            padding: const EdgeInsets.only(bottom: 14),
//                            child: Container(
//                              padding: const EdgeInsets.all(12),
//                              decoration: BoxDecoration(
//                                color: AppColors.danger.withOpacity(0.08),
//                                borderRadius: BorderRadius.circular(12),
//                              ),
//                              child: Text(
//                                AppLocalizations.of(context)!
//                                    .translate(userProvider.error!),
//                                textAlign: TextAlign.center,
//                                style: GoogleFonts.inter(
//                                  fontSize: 13,
//                                  color: AppColors.danger,
//                                ),
//                              ),
//                            ),
//                          ),
//
//                        GradientButton(
//                          label: AppLocalizations.of(context)!
//                              .translate('create_account'),
//                          icon: Icons.person_add_rounded,
//                          isLoading: _isSubmitting,
//                          onPressed: _register,
//                        ),
//                      ],
//                    ),
//                  );
//                },
//              ),
//            ),
//            const SizedBox(height: 16),
//
//            TextButton(
//              onPressed: () => Navigator.pop(context),
//              child: Text(
//                AppLocalizations.of(context)!.translate('have_account_login'),
//                style: GoogleFonts.inter(
//                  color: AppColors.accent,
//                  fontWeight: FontWeight.w500,
//                ),
//              ),
//            ),
//          ],
//        ),
//      ),
//    );
//  }
//}
//
//class _SectionLabel extends StatelessWidget {
//  final String text;
//  final bool isDark;
//  const _SectionLabel(this.text, this.isDark);
//
//  @override
//  Widget build(BuildContext context) {
//    final fontSize =
//        Responsive.scale(context, 13, minFactor: 0.85, maxFactor: 1.0);
//    return Text(
//      text,
//      style: GoogleFonts.inter(
//        fontSize: fontSize,
//        fontWeight: FontWeight.w600,
//        color: AppColors.accent,
//        letterSpacing: 0.3,
//      ),
//    );
//  }
//}



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/loading_overlay.dart';
import '../../../domain/entities/currency.dart';
import '../../../core/utils/validators.dart';
import '../../../generated/l10n.dart';

/// شاشة إنشاء حساب جديد
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _initialBalanceController = TextEditingController();

  Currency _selectedCurrency = Currency.USD;
  bool _isSavings = false;
  double _interestRate = 0.0;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      currency: _selectedCurrency,
      initialBalance: int.tryParse(_initialBalanceController.text) ?? 0,
      isSavings: _isSavings,
      interestRate: _isSavings ? _interestRate : null,
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.error ?? 'Registration failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final isRTL = settings.isRTL();

    return LoadingOverlay(
      isLoading: authProvider.isLoading,
      loadingMessage: s.loading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.register),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GlassCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: s.username,
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) =>
                            Validators.validateUsername(value),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: s.email,
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) => Validators.validateEmail(value),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: s.password,
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) =>
                            Validators.validatePassword(value),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: s.confirmPassword,
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) => Validators.validatePasswordMatch(
                            value, _passwordController.text),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _fullNameController,
                        decoration: InputDecoration(
                          labelText: s.fullName,
                          prefixIcon: const Icon(Icons.badge),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) => value == null || value.isEmpty
                            ? s.fieldRequired
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    children: [
                      DropdownButtonFormField<Currency>(
                        value: _selectedCurrency,
                        decoration: InputDecoration(
                          labelText: s.currency,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: Currency.values.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text('${c.name} (${c.symbol})'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null)
                            setState(() => _selectedCurrency = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _initialBalanceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: s.initialBalance,
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                        validator: (value) => Validators.validateAmount(value,
                            maxAmount: 1000000),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: Text(
                            _isSavings ? 'Savings Account' : 'Checking Account'),
                        subtitle: Text(_isSavings
                            ? 'With interest'
                            : 'Standard current account'),
                        value: _isSavings,
                        onChanged: (value) {
                          setState(() {
                            _isSavings = value;
                          });
                        },
                      ),
                      if (_isSavings) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: _interestRate.toString(),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Interest Rate (%)',
                            prefixIcon: const Icon(Icons.percent),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) {
                            _interestRate = double.tryParse(value) ?? 0;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(s.createAccount,
                        style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
