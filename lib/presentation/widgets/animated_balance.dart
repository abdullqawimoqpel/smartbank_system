import 'package:flutter/material.dart';

/// عرض الرصيد مع حركة عد تدريجية
class AnimatedBalance extends StatefulWidget {
  final int balance;
  final String currencySymbol;
  final Duration duration;
  final TextStyle? style;

  const AnimatedBalance({
    super.key,
    required this.balance,
    required this.currencySymbol,
    this.duration = const Duration(milliseconds: 800),
    this.style,
  });

  @override
  State<AnimatedBalance> createState() => _AnimatedBalanceState();
}

class _AnimatedBalanceState extends State<AnimatedBalance>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _displayBalance = 0;

  @override
  void initState() {
    super.initState();
    _displayBalance = widget.balance;
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad);
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedBalance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.balance != widget.balance) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final delta = (widget.balance - _displayBalance) * _animation.value;
        final currentBalance = _displayBalance + delta.round();
        return Text(
          '$currentBalance ${widget.currencySymbol}',
          style: widget.style ??
              const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        );
      },
    );
  }
}
