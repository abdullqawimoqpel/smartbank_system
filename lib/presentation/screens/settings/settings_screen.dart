import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import '../main/currency_conversion_screen.dart';
import '../../../core/localization/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('settings'),
            style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance section
            _SectionTitle(AppLocalizations.of(context)!.translate('appearance'), isDark),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.dark_mode_rounded,
                    label: AppLocalizations.of(context)!.translate('dark_mode'),
                    isDark: isDark,
                    trailing: Switch.adaptive(
                      value: isDark,
                      activeColor: AppColors.accent,
                      onChanged: (_) {
                        HapticFeedback.lightImpact();
                        themeProvider.toggleTheme();
                      },
                    ),
                  ),
                  Divider(color: AppColors.border(isDark), height: 1, indent: 56),
                  _SettingRow(
                    icon: Icons.language_rounded,
                    label: AppLocalizations.of(context)!.translate('language'),
                    isDark: isDark,
                    trailing: DropdownButton<String>(
                      value: localeProvider.locale.languageCode,
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: AppColors.card(isDark),
                      icon: Icon(Icons.expand_more_rounded, color: AppColors.muted(isDark)),
                      items: [
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(
                            AppLocalizations.of(context)!.translate('english'),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 14, color: AppColors.text(isDark)),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'ar',
                          child: Text(
                            AppLocalizations.of(context)!.translate('arabic'),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 14, color: AppColors.text(isDark)),
                          ),
                        ),
                      ],
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          HapticFeedback.lightImpact();
                          localeProvider.setLocale(Locale(newValue));
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Security section
            _SectionTitle(AppLocalizations.of(context)!.translate('biometric_auth'), isDark),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              child: Consumer<UserProvider>(
                builder: (context, userProvider, _) {
                  return _SettingRow(
                    icon: Icons.fingerprint_rounded,
                    label: AppLocalizations.of(context)!.translate('enable_biometric'),
                    isDark: isDark,
                    trailing: Switch.adaptive(
                      value: userProvider.isBiometricEnabled,
                      activeColor: AppColors.accent,
                      onChanged: (value) async {
                        HapticFeedback.mediumImpact();
                        if (value) {
                          _showPasswordConfirmDialog(context, userProvider);
                        } else {
                          await userProvider.setBiometricEnabled(false, '');
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Tools section
            _SectionTitle(AppLocalizations.of(context)!.translate('tools'), isDark),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.currency_exchange_rounded,
                    label: AppLocalizations.of(context)!.translate('currency_converter'),
                    isDark: isDark,
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: AppColors.muted(isDark), size: 20),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CurrencyConversionScreen(),
                        ),
                      );
                    },
                  ),
                  Consumer<UserProvider>(
                    builder: (context, userProvider, _) {
                      if (!userProvider.isAdmin) return const SizedBox();
                      return Column(
                        children: [
                          Divider(color: AppColors.border(isDark), height: 1, indent: 56),
                          _SettingRow(
                            icon: Icons.admin_panel_settings_rounded,
                            label: 'Admin Dashboard',
                            isDark: isDark,
                            trailing: Icon(Icons.chevron_right_rounded,
                                color: AppColors.muted(isDark), size: 20),
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              Navigator.pushNamed(context, '/admin_dashboard');
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // About section
            _SectionTitle(AppLocalizations.of(context)!.translate('about'), isDark),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card(isDark),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border(isDark)),
              ),
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.info_outline_rounded,
                    label: AppLocalizations.of(context)!.translate('about_app'),
                    isDark: isDark,
                    trailing: Text(
                      'v1.0.0',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.muted(isDark),
                      ),
                    ),
                  ),
                  Divider(
                      color: AppColors.border(isDark), height: 1, indent: 56),
                  _SettingRow(
                    icon: Icons.code_rounded,
                    label: 'Flutter + Dart',
                    isDark: isDark,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Material 3',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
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

  void _showPasswordConfirmDialog(BuildContext context, UserProvider userProvider) {
    final controller = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card(isDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(ctx)!.translate('biometric_auth'),
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(ctx)!.translate('biometric_reason'),
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.subtext(isDark))),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(ctx)!.translate('password'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx)!.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await userProvider.setBiometricEnabled(true, controller.text);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppLocalizations.of(context)!.translate('invalid_credentials'))),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(AppLocalizations.of(ctx)!.translate('confirm')),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionTitle(this.text, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.accent,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final trailingMaxWidth = constraints.maxWidth * 0.4;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(isDark ? 0.12 : 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppColors.accent, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text(isDark),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: trailingMaxWidth),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: trailing,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
