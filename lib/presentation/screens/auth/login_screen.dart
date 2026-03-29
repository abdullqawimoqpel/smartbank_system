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
//import 'register_screen.dart';
//
//class LoginScreen extends StatefulWidget {
//  const LoginScreen({super.key});
//
//  @override
//  State<LoginScreen> createState() => _LoginScreenState();
//}
//
//class _LoginScreenState extends State<LoginScreen>
//    with SingleTickerProviderStateMixin {
//  final _formKey = GlobalKey<FormState>();
//  final _usernameController = TextEditingController();
//  final _passwordController = TextEditingController();
//  bool _isSubmitting = false;
//  bool _obscurePassword = true;
//  late AnimationController _fadeCtrl;
//  late Animation<double> _fadeAnim;
//
//  @override
//  void initState() {
//    super.initState();
//    _fadeCtrl = AnimationController(
//      vsync: this,
//      duration: const Duration(milliseconds: 900),
//    );
//    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//    _fadeCtrl.forward();
//    _tryAutoLogin();
//  }
//
//  @override
//  void dispose() {
//    _fadeCtrl.dispose();
//    _usernameController.dispose();
//    _passwordController.dispose();
//    super.dispose();
//  }
//
//  Future<void> _tryAutoLogin() async {
//    final userProvider = Provider.of<UserProvider>(context, listen: false);
//    final success = await userProvider.tryAutoLogin();
//    if (success && mounted) {
//      Navigator.pushReplacementNamed(context, '/dashboard');
//      return;
//    }
//
//    if (userProvider.isBiometricEnabled && mounted) {
//      _biometricLogin();
//    }
//  }
//
//  Future<void> _biometricLogin() async {
//    final userProvider = Provider.of<UserProvider>(context, listen: false);
//    HapticFeedback.mediumImpact();
//    final result = await userProvider.biometricLogin(
//      AppLocalizations.of(context)!.translate('biometric_reason'),
//    );
//
//    if (!mounted) return;
//
//    switch (result) {
//      case LoginStatus.success:
//        Navigator.pushReplacementNamed(context, '/dashboard');
//        break;
//      case LoginStatus.requiresTwoFactor:
//        final creds = await userProvider.getStoredCredentials();
//        if (mounted) {
//          Navigator.pushNamed(context, '/two_factor', arguments: {
//            'username': creds['username'],
//            'password': creds['password'],
//          });
//        }
//        break;
//      case LoginStatus.failure:
//        break;
//    }
//  }
//
//  Future<void> _login() async {
//    if (!_formKey.currentState!.validate()) return;
//    HapticFeedback.lightImpact();
//    setState(() => _isSubmitting = true);
//
//    final userProvider = Provider.of<UserProvider>(context, listen: false);
//    final result = await userProvider.login(
//      _usernameController.text.trim(),
//      _passwordController.text,
//    );
//
//    if (!mounted) return;
//
//    switch (result) {
//      case LoginStatus.success:
//        Navigator.pushReplacementNamed(context, '/dashboard');
//        break;
//      case LoginStatus.requiresTwoFactor:
//        Navigator.pushNamed(context, '/two_factor', arguments: {
//          'username': _usernameController.text.trim(),
//          'password': _passwordController.text,
//        });
//        break;
//      case LoginStatus.failure:
//        setState(() => _isSubmitting = false);
//        break;
//    }
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final isDark = Theme.of(context).brightness == Brightness.dark;
//    final isCompact = Responsive.isCompact(context);
//    final horizontalPadding = isCompact ? 20.0 : 28.0;
//    final logoSize =
//        Responsive.scale(context, 72, minFactor: 0.8, maxFactor: 1.0);
//    final logoIcon =
//        Responsive.scale(context, 34, minFactor: 0.85, maxFactor: 1.0);
//    final titleSize =
//        Responsive.scale(context, 28, minFactor: 0.85, maxFactor: 1.0);
//    final subtitleSize =
//        Responsive.scale(context, 14, minFactor: 0.9, maxFactor: 1.0);
//    final cardPadding =
//        Responsive.scale(context, 24, minFactor: 0.85, maxFactor: 1.0);
//
//    return PremiumScaffold(
//      body: Center(
//        child: SingleChildScrollView(
//          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
//          child: FadeTransition(
//            opacity: _fadeAnim,
//            child: Column(
//              mainAxisSize: MainAxisSize.min,
//              crossAxisAlignment: CrossAxisAlignment.stretch,
//              children: [
//                // Logo
//                Center(
//                  child: Container(
//                    width: logoSize,
//                    height: logoSize,
//                    decoration: BoxDecoration(
//                      gradient: const LinearGradient(
//                        colors: AppColors.accentGradient,
//                      ),
//                      borderRadius: BorderRadius.circular(logoSize * 0.3),
//                      boxShadow: [
//                        BoxShadow(
//                          color: AppColors.accent.withOpacity(0.3),
//                          blurRadius: 24,
//                          offset: const Offset(0, 8),
//                        ),
//                      ],
//                    ),
//                    child: Icon(
//                      Icons.account_balance_rounded,
//                      color: Colors.white,
//                      size: logoIcon,
//                    ),
//                  ),
//                ),
//                SizedBox(height: isCompact ? 20 : 24),
//                Text(
//                  'Smart Bank',
//                  textAlign: TextAlign.center,
//                  style: GoogleFonts.inter(
//                    fontSize: titleSize,
//                    fontWeight: FontWeight.w700,
//                    color: AppColors.text(isDark),
//                    letterSpacing: -0.5,
//                  ),
//                ),
//                const SizedBox(height: 6),
//                Text(
//                  AppLocalizations.of(context)!.translate('welcome_back'),
//                  textAlign: TextAlign.center,
//                  style: GoogleFonts.inter(
//                    fontSize: subtitleSize,
//                    color: AppColors.subtext(isDark),
//                  ),
//                ),
//                SizedBox(height: isCompact ? 28 : 36),
//
//                // Form card
//                GlassCard(
//                  padding: EdgeInsets.all(cardPadding),
//                  color: isDark
//                      ? AppColors.darkCard.withOpacity(0.7)
//                      : Colors.white.withOpacity(0.85),
//                  child: Consumer<UserProvider>(
//                    builder: (context, userProvider, _) {
//                      return Form(
//                        key: _formKey,
//                        child: Column(
//                          crossAxisAlignment: CrossAxisAlignment.stretch,
//                          children: [
//                            // Username
//                            TextFormField(
//                              controller: _usernameController,
//                              decoration: InputDecoration(
//                                hintText: AppLocalizations.of(context)!
//                                    .translate('username'),
//                                prefixIcon: Icon(
//                                  Icons.person_outline_rounded,
//                                  color: AppColors.muted(isDark),
//                                ),
//                              ),
//                              validator: (v) {
//                                if (v == null || v.isEmpty) {
//                                  return AppLocalizations.of(context)!
//                                      .translate('fill_required_fields');
//                                }
//                                return null;
//                              },
//                            ),
//                            const SizedBox(height: 14),
//
//                            // Password
//                            TextFormField(
//                              controller: _passwordController,
//                              obscureText: _obscurePassword,
//                              decoration: InputDecoration(
//                                hintText: AppLocalizations.of(context)!
//                                    .translate('password'),
//                                prefixIcon: Icon(
//                                  Icons.lock_outline_rounded,
//                                  color: AppColors.muted(isDark),
//                                ),
//                                suffixIcon: IconButton(
//                                  icon: Icon(
//                                    _obscurePassword
//                                        ? Icons.visibility_off_rounded
//                                        : Icons.visibility_rounded,
//                                    color: AppColors.muted(isDark),
//                                    size: 20,
//                                  ),
//                                  onPressed: () {
//                                    setState(() =>
//                                        _obscurePassword = !_obscurePassword);
//                                  },
//                                ),
//                              ),
//                              validator: (v) {
//                                if (v == null || v.isEmpty) {
//                                  return AppLocalizations.of(context)!
//                                      .translate('fill_required_fields');
//                                }
//                                return null;
//                              },
//                            ),
//                            const SizedBox(height: 20),
//
//                            // Error
//                            if (userProvider.error != null)
//                              Padding(
//                                padding: const EdgeInsets.only(bottom: 14),
//                                child: Container(
//                                  padding: const EdgeInsets.symmetric(
//                                      horizontal: 14, vertical: 10),
//                                  decoration: BoxDecoration(
//                                    color: AppColors.danger.withOpacity(0.08),
//                                    borderRadius: BorderRadius.circular(12),
//                                    border: Border.all(
//                                      color: AppColors.danger.withOpacity(0.2),
//                                    ),
//                                  ),
//                                  child: Text(
//                                    AppLocalizations.of(context)!
//                                        .translate(userProvider.error!),
//                                    textAlign: TextAlign.center,
//                                    style: GoogleFonts.inter(
//                                      fontSize: 13,
//                                      color: AppColors.danger,
//                                    ),
//                                  ),
//                                ),
//                              ),
//
//                            // Login button
//                            GradientButton(
//                              label: AppLocalizations.of(context)!
//                                  .translate('login'),
//                              icon: Icons.login_rounded,
//                              isLoading: _isSubmitting,
//                              onPressed: _login,
//                            ),
//
//                            // Biometric Login Button
//                            if (userProvider.isBiometricEnabled) ...[
//                              const SizedBox(height: 12),
//                              OutlinedButton.icon(
//                                onPressed:
//                                    _isSubmitting ? null : _biometricLogin,
//                                icon: const Icon(
//                                  Icons.fingerprint_rounded,
//                                  size: 20,
//                                  color: AppColors.accent,
//                                ),
//                                label: Text(
//                                  AppLocalizations.of(context)!
//                                      .translate('biometric_login'),
//                                  style: TextStyle(
//                                    color: AppColors.text(isDark),
//                                    fontWeight: FontWeight.w600,
//                                  ),
//                                ),
//                                style: OutlinedButton.styleFrom(
//                                  padding:
//                                      const EdgeInsets.symmetric(vertical: 12),
//                                  side: BorderSide(
//                                      color: AppColors.accent.withOpacity(0.5)),
//                                  shape: RoundedRectangleBorder(
//                                    borderRadius: BorderRadius.circular(16),
//                                  ),
//                                ),
//                              ),
//                            ],
//                          ],
//                        ),
//                      );
//                    },
//                  ),
//                ),
//                const SizedBox(height: 20),
//
//                // Register link
//                TextButton(
//                  onPressed: () => Navigator.push(
//                    context,
//                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
//                  ),
//                  child: RichText(
//                    text: TextSpan(
//                      style: GoogleFonts.inter(fontSize: 14),
//                      children: [
//                        TextSpan(
//                          text:
//                              '${AppLocalizations.of(context)!.translate('no_account')}  ',
//                          style: TextStyle(color: AppColors.subtext(isDark)),
//                        ),
//                        TextSpan(
//                          text: AppLocalizations.of(context)!
//                              .translate('register'),
//                          style: const TextStyle(
//                            color: AppColors.accent,
//                            fontWeight: FontWeight.w600,
//                          ),
//                        ),
//                      ],
//                    ),
//                  ),
//                ),
//              ],
//            ),
//          ),
//        ),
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
import '../../../core/utils/validators.dart';
import '../../../generated/l10n.dart';
import 'register_screen.dart';

/// شاشة تسجيل الدخول
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.error ?? 'Login failed'),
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
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withOpacity(0.7),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.account_balance,
                            size: 60, color: Colors.blue),
                        const SizedBox(height: 16),
                        Text(
                          s.appTitle,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.login,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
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
                          decoration: InputDecoration(
                            labelText: s.password,
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(_isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                              onPressed: () => setState(() =>
                                  _isPasswordVisible = !_isPasswordVisible),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          obscureText: !_isPasswordVisible,
                          textDirection:
                              isRTL ? TextDirection.rtl : TextDirection.ltr,
                          validator: (value) =>
                              Validators.validatePassword(value),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) => setState(
                                      () => _rememberMe = value ?? false),
                                ),
                                Text(s.rememberMe),
                              ],
                            ),
                            TextButton(
                              onPressed: () {
                                // TODO: تنفيذ نسيت كلمة المرور
                              },
                              child: Text(s.forgotPassword),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(s.login,
                              style: const TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen()),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(s.createAccount,
                              style: const TextStyle(fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
