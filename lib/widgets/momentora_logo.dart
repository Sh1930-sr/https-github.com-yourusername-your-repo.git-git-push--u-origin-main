import 'package:flutter/material.dart';
import '../app_theme.dart';

class MomentoraLogo extends StatefulWidget {
  final double size;
  final bool animate;

  const MomentoraLogo({super.key, this.size = 64, this.animate = false});

  @override
  State<MomentoraLogo> createState() => _MomentoraLogoState();
}

class _MomentoraLogoState extends State<MomentoraLogo> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    if (widget.animate) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final rotation = _ctrl.value * 2 * 3.1415926535; // 0 to 2pi
        final pulse = 1.0 + (0.05 * (0.5 - (0.5 - _ctrl.value).abs())); // slight breathing

        return Transform.scale(
          scale: widget.animate ? pulse : 1.0,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kGold, Color(0xFF996515)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(widget.size * 0.25),
              boxShadow: [
                BoxShadow(
                  color: kGold.withValues(alpha: 0.5), 
                  blurRadius: widget.size * (widget.animate ? 0.4 : 0.3), 
                  spreadRadius: widget.animate ? (pulse - 1.0) * 10 : 0,
                  offset: Offset(0, widget.size * 0.1)
                ),
              ]
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer Lens ring
                Container(
                  width: widget.size * 0.65,
                  height: widget.size * 0.65,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kNavyDark,
                    border: Border.all(color: kNavyLight, width: widget.size * 0.04),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
                  ),
                ),
                // Inner rotating lens ring
                Transform.rotate(
                  angle: rotation,
                  child: Container(
                    width: widget.size * 0.4,
                    height: widget.size * 0.4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: kNavyMid,
                      border: Border.all(color: Colors.black54, width: widget.size * 0.02),
                      gradient: const SweepGradient(
                        colors: [kNavyMid, kNavyLight, kNavyMid],
                        stops: [0.0, 0.5, 1.0],
                      )
                    ),
                  ),
                ),
                // Lens reflection rotating oppositely
                Transform.rotate(
                  angle: -rotation * 2,
                  child: Stack(
                    children: [
                      Positioned(
                        top: widget.size * 0.28,
                        right: widget.size * 0.28,
                        child: Container(
                          width: widget.size * 0.15,
                          height: widget.size * 0.15,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ]
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }
}
