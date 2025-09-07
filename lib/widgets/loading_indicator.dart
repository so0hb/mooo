import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../utils/colors.dart';

class LoadingIndicator extends StatelessWidget {
  final Color? color;
  final double size;
  final LoadingType type;

  const LoadingIndicator({
    super.key,
    this.color,
    this.size = 50.0,
    this.type = LoadingType.circle,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.primary;

    switch (type) {
      case LoadingType.circle:
        return SpinKitCircle(color: effectiveColor, size: size);
      case LoadingType.dots:
        return SpinKitThreeBounce(color: effectiveColor, size: size * 0.6);
      case LoadingType.wave:
        return SpinKitWave(color: effectiveColor, size: size * 0.8);
      case LoadingType.pulse:
        return SpinKitPulse(color: effectiveColor, size: size);
      case LoadingType.ring:
        return SpinKitRing(color: effectiveColor, size: size);
      case LoadingType.fading:
        return SpinKitFadingCircle(color: effectiveColor, size: size);
    }
  }
}

enum LoadingType { circle, dots, wave, pulse, ring, fading }

class FullScreenLoading extends StatelessWidget {
  final String? message;
  final Color? backgroundColor;
  final LoadingType type;

  const FullScreenLoading({
    super.key,
    this.message,
    this.backgroundColor,
    this.type = LoadingType.circle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor ?? Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingIndicator(type: type),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(
                  message!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
