import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

/// LuminaFlow App Shell with premium bottom navigation
class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/tasks')) return 1;
    if (location.startsWith('/focus')) return 2;
    if (location.startsWith('/habits')) return 3;
    if (location.startsWith('/calendar')) return 4;
    if (location.startsWith('/notes')) return 4;
    if (location.startsWith('/insights')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: child,
      bottomNavigationBar: _LuminaBottomNav(
        currentIndex: currentIndex,
        isDark: isDark,
      ),
    );
  }
}

class _LuminaBottomNav extends StatefulWidget {
  final int currentIndex;
  final bool isDark;

  const _LuminaBottomNav({
    required this.currentIndex,
    required this.isDark,
  });

  @override
  State<_LuminaBottomNav> createState() => _LuminaBottomNavState();
}

class _LuminaBottomNavState extends State<_LuminaBottomNav>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      5,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
        value: i == widget.currentIndex ? 1.0 : 0.0,
      ),
    );
  }

  @override
  void didUpdateWidget(_LuminaBottomNav old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _controllers[old.currentIndex].reverse();
      _controllers[widget.currentIndex].forward();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onTap(BuildContext context, int index) {
    HapticFeedback.lightImpact();
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/tasks');
        break;
      case 2:
        context.go('/focus');
        break;
      case 3:
        context.go('/habits');
        break;
      case 4:
        context.go('/calendar');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 85 + MediaQuery.of(context).padding.bottom,
          decoration: BoxDecoration(
            color: widget.isDark
                ? AppColors.darkSurface.withOpacity(0.85)
                : AppColors.lightSurface.withOpacity(0.85),
            border: Border(
              top: BorderSide(
                color: widget.isDark
                    ? AppColors.darkBorder.withOpacity(0.3)
                    : AppColors.lightBorder.withOpacity(0.5),
                width: 0.5,
              ),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                index: 0,
                currentIndex: widget.currentIndex,
                controller: _controllers[0],
                onTap: () => _onTap(context, 0),
                isDark: widget.isDark,
              ),
              _NavItem(
                icon: Icons.task_alt_rounded,
                label: 'Tasks',
                index: 1,
                currentIndex: widget.currentIndex,
                controller: _controllers[1],
                onTap: () => _onTap(context, 1),
                isDark: widget.isDark,
              ),
              // Center Focus button (special)
              _FocusNavButton(
                isSelected: widget.currentIndex == 2,
                onTap: () => _onTap(context, 2),
                controller: _controllers[2],
              ),
              _NavItem(
                icon: Icons.local_florist_rounded,
                label: 'Habits',
                index: 3,
                currentIndex: widget.currentIndex,
                controller: _controllers[3],
                onTap: () => _onTap(context, 3),
                isDark: widget.isDark,
              ),
              _NavItem(
                icon: Icons.calendar_today_rounded,
                label: 'Calendar',
                index: 4,
                currentIndex: widget.currentIndex,
                controller: _controllers[4],
                onTap: () => _onTap(context, 4),
                isDark: widget.isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final AnimationController controller;
  final VoidCallback onTap;
  final bool isDark;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.controller,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    final activeColor = AppColors.auroraTeal;
    final inactiveColor = isDark
        ? AppColors.darkTextTertiary
        : AppColors.lightTextTertiary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? activeColor.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: Color.lerp(inactiveColor, activeColor, controller.value),
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color:
                        Color.lerp(inactiveColor, activeColor, controller.value),
                  ),
                  child: Text(label),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FocusNavButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final AnimationController controller;

  const _FocusNavButton({
    required this.isSelected,
    required this.onTap,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isSelected
                          ? const [
                              AppColors.auroraTeal,
                              AppColors.deepTeal,
                            ]
                          : [
                              AppColors.lavender.withOpacity(0.5),
                              AppColors.lavender.withOpacity(0.3),
                            ],
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.auroraTeal.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    Icons.timer_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                )
                    .animate(target: isSelected ? 1 : 0)
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.05, 1.05),
                      curve: Curves.easeOut,
                      duration: 200.ms,
                    ),
                const SizedBox(height: 4),
                Text(
                  'Focus',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.auroraTeal
                        : AppColors.darkTextTertiary,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
