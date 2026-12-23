import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum PasswordValidationState { idle, loading, success, error }

/// Displays a circular dot-ring loader matching the reference video that
/// morphs into a checkmark (success) or an X (error) with smooth timing.
class AnimatedPasswordValidationOverlay extends StatefulWidget {
  final PasswordValidationState state;
  final int dotCount;
  final bool isDark;
  final String? errorMessage;

  const AnimatedPasswordValidationOverlay({
    super.key,
    required this.state,
    required this.dotCount,
    required this.isDark,
    this.errorMessage,
  });

  @override
  State<AnimatedPasswordValidationOverlay> createState() =>
      _AnimatedPasswordValidationOverlayState();
}

class _AnimatedPasswordValidationOverlayState
    extends State<AnimatedPasswordValidationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _symbolController;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _symbolController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant AnimatedPasswordValidationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    switch (widget.state) {
      case PasswordValidationState.idle:
        _spinController.stop();
        _symbolController.reset();
        _shakeController.reset();
        break;
      case PasswordValidationState.loading:
        _symbolController.reset();
        _shakeController.reset();
        _spinController.repeat();
        break;
      case PasswordValidationState.success:
        _spinController.stop();
        _symbolController.forward(from: 0);
        break;
      case PasswordValidationState.error:
        _spinController.stop();
        _symbolController.forward(from: 0);
        _shakeController.forward(from: 0);
        break;
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _symbolController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isError = widget.state == PasswordValidationState.error;
    final isSuccess = widget.state == PasswordValidationState.success;

    final ringColor = isError
        ? const Color(0xFFFF4D4F)
        : (widget.isDark ? AppColors.darkLime : AppColors.lime);
    final dotColor = widget.isDark ? AppColors.darkTextPrimary : AppColors.charcoal;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _spinController,
        _symbolController,
        _shakeController,
      ]),
      builder: (context, _) {
        // Horizontal damped shake on error
        final shakeOffset = isError
            ? math.sin(_shakeController.value * math.pi * 4) *
                (1 - _shakeController.value) *
                10
            : 0.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(shakeOffset, 0),
              child: SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _DotRingPainter(
                    state: widget.state,
                    dotCount: widget.dotCount.clamp(6, 16),
                    spinProgress: _spinController.value,
                    symbolProgress:
                        Curves.easeOutBack.transform(_symbolController.value),
                    ringColor: ringColor,
                    dotColor: dotColor,
                    isSuccess: isSuccess,
                    isError: isError,
                  ),
                ),
              ),
            ),
            if (isError && widget.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFF4D4F),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DotRingPainter extends CustomPainter {
  final PasswordValidationState state;
  final int dotCount;
  final double spinProgress;
  final double symbolProgress;
  final Color ringColor;
  final Color dotColor;
  final bool isSuccess;
  final bool isError;

  _DotRingPainter({
    required this.state,
    required this.dotCount,
    required this.spinProgress,
    required this.symbolProgress,
    required this.ringColor,
    required this.dotColor,
    required this.isSuccess,
    required this.isError,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // 1. Outer progress / status ring
    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    if (state == PasswordValidationState.loading) {
      final startAngle = -math.pi / 2 + spinProgress * 2 * math.pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        math.pi * 1.55,
        false,
        ringPaint,
      );

      // Dots arranged along the circular arc (matching the video)
      final dotPaint = Paint()..color = dotColor;
      for (int i = 0; i < dotCount; i++) {
        final t = i / (dotCount - 1);
        final angle = startAngle + t * (math.pi * 1.4);
        final pos = Offset(
          center.dx + math.cos(angle) * (radius - 10),
          center.dy + math.sin(angle) * (radius - 10),
        );
        canvas.drawCircle(pos, 3.6, dotPaint);
      }
    } else if (isSuccess || isError) {
      // Full completed circle
      canvas.drawCircle(center, radius, ringPaint);

      // Bold animated checkmark (✓) or X
      final symbolPaint = Paint()
        ..color = isError ? const Color(0xFFFF4D4F) : ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final p = symbolProgress.clamp(0.0, 1.0);
      if (isSuccess) {
        final path = Path()
          ..moveTo(center.dx - radius * 0.36, center.dy + radius * 0.02)
          ..lineTo(center.dx - radius * 0.08, center.dy + radius * 0.30)
          ..lineTo(center.dx + radius * 0.38, center.dy - radius * 0.24);

        final metrics = path.computeMetrics().first;
        final drawPath = metrics.extractPath(0, metrics.length * p);
        canvas.drawPath(drawPath, symbolPaint);
      } else {
        final half = radius * 0.30 * p;
        canvas.drawLine(
          Offset(center.dx - half, center.dy - half),
          Offset(center.dx + half, center.dy + half),
          symbolPaint,
        );
        canvas.drawLine(
          Offset(center.dx + half, center.dy - half),
          Offset(center.dx - half, center.dy + half),
          symbolPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotRingPainter oldDelegate) => true;
}