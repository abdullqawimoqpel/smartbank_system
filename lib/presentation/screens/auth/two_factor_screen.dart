//import 'package:flutter/material.dart';
//import 'package:provider/provider.dart';
//import '../../providers/user_provider.dart';
//import '../../../core/localization/app_localizations.dart';
//import '../../theme/responsive.dart';
//
//
//class TwoFactorScreen extends StatefulWidget {
//  final String username;
//  final String password;
//
//  const TwoFactorScreen({
//    super.key,
//    required this.username,
//    required this.password,
//  });
//
//  @override
//  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
//}
//
//class _TwoFactorScreenState extends State<TwoFactorScreen> {
//  final TextEditingController _codeController = TextEditingController();
//  final _formKey = GlobalKey<FormState>();
//  bool _isVerifying = false;
//
//  @override
//  void dispose() {
//    _codeController.dispose();
//    super.dispose();
//  }
//
//  Future<void> _verifyCode() async {
//    if (!_formKey.currentState!.validate()) return;
//
//    setState(() => _isVerifying = true);
//
//    final userProvider = Provider.of<UserProvider>(context, listen: false);
//    final success = await userProvider.verifyTwoFactorCode(
//      widget.username,
//      widget.password,
//      _codeController.text.trim(),
//    );
//
//    if (!mounted) return;
//
//    if (success) {
//      Navigator.pushReplacementNamed(context, '/dashboard');
//    } else {
//      setState(() => _isVerifying = false);
//      ScaffoldMessenger.of(context).showSnackBar(
//        SnackBar(content: Text(AppLocalizations.of(context)!.translate('invalid_code'))),
//      );
//    }
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    final isCompact = Responsive.isCompact(context);
//    final pad = isCompact ? 16.0 : 24.0;
//    final iconSize = Responsive.scale(context, 80, minFactor: 0.8, maxFactor: 1.0);
//    final titleSize = Responsive.scale(context, 16, minFactor: 0.85, maxFactor: 1.0);
//    return Scaffold(
//      appBar: AppBar(title: Text(AppLocalizations.of(context)!.translate('two_factor_auth'))),
//      body: SafeArea(
//        child: SingleChildScrollView(
//          padding: EdgeInsets.all(pad),
//          child: Form(
//            key: _formKey,
//            child: Column(
//              crossAxisAlignment: CrossAxisAlignment.stretch,
//              children: [
//                Icon(Icons.lock_clock, size: iconSize, color: Colors.blue),
//                SizedBox(height: isCompact ? 24 : 32),
//                Text(
//                  AppLocalizations.of(context)!.translate('enter_authenticator_code'),
//                  textAlign: TextAlign.center,
//                  style: TextStyle(fontSize: titleSize),
//                ),
//                SizedBox(height: isCompact ? 16 : 24),
//                TextFormField(
//                  controller: _codeController,
//                  decoration: InputDecoration(
//                    labelText: AppLocalizations.of(context)!.translate('verification_code'),
//                    prefixIcon: const Icon(Icons.qr_code),
//                    border: OutlineInputBorder(
//                      borderRadius: BorderRadius.circular(12),
//                    ),
//                  ),
//                  keyboardType: TextInputType.number,
//                  autofocus: true,
//                  validator: (value) {
//                    if (value == null || value.isEmpty) {
//                      return AppLocalizations.of(context)!.translate('enter_code');
//                    }
//                    if (value.length != 6) {
//                      return AppLocalizations.of(context)!.translate('code_must_be_6_digits');
//                    }
//                    return null;
//                  },
//                ),
//                SizedBox(height: isCompact ? 16 : 24),
//                ElevatedButton(
//                  onPressed: _isVerifying ? null : _verifyCode,
//                  style: ElevatedButton.styleFrom(
//                    padding: const EdgeInsets.symmetric(vertical: 16),
//                    shape: RoundedRectangleBorder(
//                      borderRadius: BorderRadius.circular(12),
//                    ),
//                  ),
//                  child: _isVerifying
//                      ? const SizedBox(
//                          height: 20,
//                          width: 20,
//                          child: CircularProgressIndicator(strokeWidth: 2),
//                        )
//                      : Text(
//                          AppLocalizations.of(context)!.translate('verify'),
//                          style: TextStyle(fontSize: titleSize),
//                        ),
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
import '../../widgets/glass_card.dart';
import '../../widgets/loading_overlay.dart';
import '../../../generated/l10n.dart';
import '../../../services/two_factor_auth_service.dart';

/// شاشة المصادقة الثنائية (2FA)
/// تطلب من المستخدم إدخال الرمز المؤقت (TOTP) بعد تسجيل الدخول.
class TwoFactorScreen extends StatefulWidget {
  final String verificationId; // معرف المستخدم أو الجلسة
  final VoidCallback onVerified; // استدعاء عند نجاح التحقق

  const TwoFactorScreen({
    super.key,
    required this.verificationId,
    required this.onVerified,
  });

  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter a 6-digit code'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authService = TwoFactorAuthService();
    final isValid = await authService.verifyCodeForUser(
      widget.verificationId,
      code,
    );

    setState(() => _isLoading = false);

    if (isValid) {
      widget.onVerified();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Invalid code. Please try again.'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return LoadingOverlay(
      isLoading: _isLoading,
      loadingMessage: 'Verifying...',
      child: Scaffold(
        appBar: AppBar(
          title: Text('Two-Factor Authentication'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: GlassCard(
              
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.security, size: 60, color: Colors.blue),
                  const SizedBox(height: 16),
                  const Text(
                    'Enter Verification Code',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please enter the 6-digit code from your authenticator app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: '000000',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _verify,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Verify', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      // TODO: إعادة إرسال الرمز أو استخدام رمز احتياطي
                    },
                    child: const Text('Lost access? Use backup code'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
