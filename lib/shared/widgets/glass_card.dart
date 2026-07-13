import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Premium glassmorphic card widget
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double blur;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final List<BoxShadow>? shadows;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.blur = 8.0,
    this.onTap,
    this.width,
    this.height,
  }) : shadows = null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = backgroundColor ??
        (isDark ? AppColors.glassLight : Colors.white.withOpacity(0.7));
    final border = borderColor ??
        (isDark
            ? AppColors.glassBorder
            : AppColors.lightBorder.withOpacity(0.5));
    final radius = borderRadius ?? AppTheme.cardBorderRadius;

    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border, width: 0.5),
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: card,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: card,
    );
  }
}

/// Premium gradient button
class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final List<Color> gradient;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final TextStyle? textStyle;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.gradient = const [Color(0xFF4ECDC4), Color(0xFF38B2A8)],
    this.icon,
    this.width,
    this.height = 52,
    this.borderRadius = 100,
    this.textStyle,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.onPressed != null
                  ? widget.gradient
                  : [Colors.grey.withOpacity(0.3), Colors.grey.withOpacity(0.2)],
            ),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.onPressed != null
                ? [
                    BoxShadow(
                      color: widget.gradient.first.withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: widget.textStyle ??
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmer loading placeholder
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 60,
    this.borderRadius = 12,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value, 0),
              colors: isDark
                  ? [
                      AppColors.darkCard,
                      AppColors.elevatedNavy,
                      AppColors.darkCard,
                    ]
                  : [
                      AppColors.lightCard,
                      AppColors.lightBorder.withOpacity(0.5),
                      AppColors.lightCard,
                    ],
            ),
          ),
        );
      },
    );
  }
}

/// Priority orb widget
class PriorityOrb extends StatelessWidget {
  final String priority;
  final double size;

  const PriorityOrb({
    super.key,
    required this.priority,
    this.size = 12,
  });

  Color get _color {
    switch (priority) {
      case 'high':
        return AppColors.priorityHigh;
      case 'low':
        return AppColors.priorityLow;
      default:
        return AppColors.priorityMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _color,
        boxShadow: [
          BoxShadow(
            color: _color.withOpacity(0.6),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

/// Animated flow circle showing today's balance
class FlowCircleWidget extends StatefulWidget {
  final double taskProgress;
  final double habitProgress;
  final double focusProgress;
  final double size;

  const FlowCircleWidget({
    super.key,
    required this.taskProgress,
    required this.habitProgress,
    required this.focusProgress,
    this.size = 200,
  });

  @override
  State<FlowCircleWidget> createState() => _FlowCircleWidgetState();
}

class _FlowCircleWidgetState extends State<FlowCircleWidget>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _rotateController;
  late Animation<double> _breathAnimation;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _breathAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overallProgress =
        (widget.taskProgress + widget.habitProgress + widget.focusProgress) /
            3;

    return AnimatedBuilder(
      animation: Listenable.merge([_breathAnimation, _rotateController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _breathAnimation.value,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _FlowCirclePainter(
                taskProgress: widget.taskProgress,
                habitProgress: widget.habitProgress,
                focusProgress: widget.focusProgress,
                rotationValue: _rotateController.value,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(overallProgress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: widget.size * 0.18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Flow',
                      style: TextStyle(
                        fontSize: widget.size * 0.08,
                        color: Colors.white.withOpacity(0.7),
                        fontWeight: FontWeight.w400,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FlowCirclePainter extends CustomPainter {
  final double taskProgress;
  final double habitProgress;
  final double focusProgress;
  final double rotationValue;

  _FlowCirclePainter({
    required this.taskProgress,
    required this.habitProgress,
    required this.focusProgress,
    required this.rotationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.06;

    // Background circle
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Draw three arcs for task, habit, focus
    _drawArc(canvas, center, radius - strokeWidth / 2, strokeWidth,
        0, taskProgress * 2 * 3.14159, AppColors.auroraTeal);
    _drawArc(canvas, center, radius - strokeWidth * 2.2, strokeWidth * 0.7,
        0.3, habitProgress * 2 * 3.14159, AppColors.success);
    _drawArc(canvas, center, radius - strokeWidth * 3.2, strokeWidth * 0.5,
        -0.2, focusProgress * 2 * 3.14159, AppColors.lavender);

    // Glow effect
    final glowPaint = Paint()
      ..color = AppColors.auroraTeal.withOpacity(0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, radius * 0.5, glowPaint);

    // Inner circle background
    final innerPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.58, innerPaint);
  }

  void _drawArc(Canvas canvas, Offset center, double radius, double strokeWidth,
      double startOffset, double sweepAngle, Color color) {
    if (sweepAngle <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = -3.14159 / 2 + startOffset + rotationValue * 0.5;

    canvas.drawArc(rect, startAngle, sweepAngle.clamp(0, 2 * 3.14159), false, paint);
  }

  @override
  bool shouldRepaint(_FlowCirclePainter old) =>
      old.taskProgress != taskProgress ||
      old.habitProgress != habitProgress ||
      old.focusProgress != focusProgress ||
      old.rotationValue != rotationValue;
}
