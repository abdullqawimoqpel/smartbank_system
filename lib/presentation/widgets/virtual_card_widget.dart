import 'package:flutter/material.dart';
import '../../domain/entities/virtual_card.dart';
import 'package:google_fonts/google_fonts.dart';

class VirtualCardWidget extends StatelessWidget {
  final VirtualCard card;
  final VoidCallback? onTap;

  const VirtualCardWidget({
    super.key,
    required this.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFrozen = card.isFrozen;
    
    // Gradient styles based on colorIndex
    final List<List<Color>> gradients = [
      [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)], // Midnight
      [const Color(0xFF833ab4), const Color(0xFFfd1d1d), const Color(0xFFfcb045)], // Sunset
      [const Color(0xFF00b09b), const Color(0xFF96c93d)], // Emerald
      [const Color(0xFF4e54c8), const Color(0xFF8f94fb)], // Royal Blue
      [const Color(0xFFFF512F), const Color(0xFFDD2476)], // Crimson
    ];

    final currentGradient = gradients[card.colorIndex % gradients.length];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final isCompact = maxWidth < 340;
        final cardHeight = isCompact ? 180.0 : 200.0;
        final padding = isCompact ? 18.0 : 24.0;
        final titleFont = isCompact ? 12.0 : 14.0;
        final numberFont = isCompact ? 18.0 : 22.0;
        final metaLabelFont = isCompact ? 9.0 : 10.0;
        final metaValueFont = isCompact ? 12.0 : 14.0;
        final wifiSize = isCompact ? 18.0 : 20.0;
        final frozenIconSize = isCompact ? 14.0 : 16.0;

        return GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: cardHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isFrozen
                    ? [Colors.grey.shade800, Colors.grey.shade600]
                    : currentGradient,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isFrozen ? Colors.black : currentGradient.first).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Abstract patterns
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Virtual Card',
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                                fontSize: titleFont,
                              ),
                            ),
                            Icon(Icons.wifi_rounded, color: Colors.white54, size: wifiSize),
                          ],
                        ),
                        const Spacer(),

                        // Card Number
                        Text(
                          _formatCardNumber(card.cardNumber),
                          style: GoogleFonts.shareTechMono(
                            color: Colors.white,
                            fontSize: numberFont,
                            letterSpacing: isCompact ? 1.2 : 2,
                          ),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const Spacer(),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CARD HOLDER',
                                  style: GoogleFonts.inter(
                                    color: Colors.white54,
                                    fontSize: metaLabelFont,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: maxWidth * 0.55,
                                  child: Text(
                                    card.cardHolderName,
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: metaValueFont,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'EXPIRES',
                                  style: GoogleFonts.inter(
                                    color: Colors.white54,
                                    fontSize: metaLabelFont,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  card.expiryDate,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: metaValueFont,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (isFrozen)
                    Container(
                      color: Colors.black26,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.ac_unit, color: Colors.white, size: frozenIconSize),
                              const SizedBox(width: 8),
                              Text(
                                'FROZEN',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: isCompact ? 1.2 : 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatCardNumber(String number) {
    if (number.length < 16) return number;
    return '${number.substring(0, 4)}   ${number.substring(4, 8)}   ${number.substring(8, 12)}   ${number.substring(12, 16)}';
  }
}
