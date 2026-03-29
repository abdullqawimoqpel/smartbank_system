import 'package:flutter/material.dart';

class PremiumScaffold extends StatelessWidget {
  final Widget? body;
  final Widget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool extendBodyBehindAppBar;

  const PremiumScaffold({
    super.key,
    this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.extendBodyBehindAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      appBar: appBar != null ? (appBar as PreferredSizeWidget) : null,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF0B1120),
                        const Color(0xFF1E293B),
                        const Color(0xFF0F172A),
                      ]
                    : [
                        const Color(0xFFF8FAFC),
                        const Color(0xFFE2E8F0),
                        const Color(0xFFCBD5E1),
                      ],
              ),
            ),
          ),
          // Subtle Image Overlay (from assets/images)
          Positioned(
            right: -50,
            top: -50,
            child: Opacity(
              opacity: 0.03,
              child: Image.asset(
                'assets/images/WhatsApp Image 2026-03-15 at 5.00.32 PM.jpeg',
                width: 300,
                height: 300,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            left: -100,
            bottom: -100,
            child: Opacity(
              opacity: 0.03,
              child: Image.asset(
                'assets/images/WhatsApp Image 2026-03-15 at 5.00.34 PM.jpeg',
                width: 400,
                height: 400,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Foreground Content
          SafeArea(
            child: body ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
