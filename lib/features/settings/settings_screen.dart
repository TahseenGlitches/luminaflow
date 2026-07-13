import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../shared/widgets/glass_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(themeProvider).userName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeState = ref.watch(themeProvider);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_ios_rounded, color: textColor),
                    ),
                    Text('Settings', style: AppTypography.displaySmall(textColor)),
                  ],
                ).animate().fadeIn(),
              ),
            ),

            // Profile section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Name', style: AppTypography.titleMedium(secondaryColor)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              style: AppTypography.bodyLarge(textColor),
                              decoration: const InputDecoration(
                                hintText: 'Enter your name',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                filled: false,
                              ),
                              onSubmitted: (v) {
                                ref.read(themeProvider.notifier).setUserName(v.trim());
                                HapticFeedback.lightImpact();
                              },
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              ref.read(themeProvider.notifier).setUserName(_nameController.text.trim());
                              HapticFeedback.lightImpact();
                              FocusScope.of(context).unfocus();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: const Text('Name updated'), behavior: SnackBarBehavior.floating),
                              );
                            },
                            child: Text('Save', style: AppTypography.labelMedium(AppColors.auroraTeal)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms),
              ),
            ),

            // Appearance section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: AppTypography.titleMedium(secondaryColor)),
                      const SizedBox(height: 16),

                      // Theme toggle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                  size: 20, color: AppColors.auroraTeal),
                              const SizedBox(width: 12),
                              Text(isDark ? 'Dark Mode' : 'Light Mode', style: AppTypography.bodyMedium(textColor)),
                            ],
                          ),
                          Switch(
                            value: themeState.themeMode == ThemeMode.dark,
                            onChanged: (_) {
                              HapticFeedback.selectionClick();
                              ref.read(themeProvider.notifier).toggleTheme();
                            },
                            activeColor: AppColors.auroraTeal,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Text('Accent Color', style: AppTypography.labelMedium(secondaryColor)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppColors.auroraTeal,
                          AppColors.lavender,
                          AppColors.roseAccent,
                          AppColors.sageMist,
                          AppColors.goldenAmber,
                          AppColors.skyBlue,
                        ].map((color) => GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref.read(themeProvider.notifier).setSeedColor(color);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: themeState.seedColor.value == color.value
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                              boxShadow: themeState.seedColor.value == color.value
                                  ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)]
                                  : null,
                            ),
                          ),
                        )).toList(),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms),
              ),
            ),

            // Experience section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Experience', style: AppTypography.titleMedium(secondaryColor)),
                      const SizedBox(height: 16),

                      // Clarity mode
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.spa_rounded, size: 20, color: AppColors.sageMist),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Clarity Mode', style: AppTypography.bodyMedium(textColor)),
                                  Text('Ultra-minimal interface', style: AppTypography.bodySmall(secondaryColor)),
                                ],
                              ),
                            ],
                          ),
                          Switch(
                            value: themeState.clarityMode,
                            onChanged: (v) {
                              HapticFeedback.selectionClick();
                              ref.read(themeProvider.notifier).setClarityMode(v);
                            },
                            activeColor: AppColors.sageMist,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Divider(color: secondaryColor.withOpacity(0.15), thickness: 0.5),
                      const SizedBox(height: 16),

                      // Energy level
                      Row(
                        children: [
                          const Icon(Icons.bolt_rounded, size: 20, color: AppColors.goldenAmber),
                          const SizedBox(width: 12),
                          Text('Energy Level', style: AppTypography.bodyMedium(textColor)),
                          const Spacer(),
                          Text(
                            _energyLabel(themeState.energyLevel),
                            style: AppTypography.labelMedium(AppColors.goldenAmber),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                        ),
                        child: Slider(
                          value: themeState.energyLevel,
                          onChanged: (v) {
                            ref.read(themeProvider.notifier).setEnergyLevel(v);
                          },
                          activeColor: AppColors.goldenAmber,
                          inactiveColor: AppColors.goldenAmber.withOpacity(0.2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Rest', style: AppTypography.labelSmall(secondaryColor)),
                            Text('Flow', style: AppTypography.labelSmall(secondaryColor)),
                            Text('Sprint', style: AppTypography.labelSmall(secondaryColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms),
              ),
            ),

            // About section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('About', style: AppTypography.titleMedium(secondaryColor)),
                      const SizedBox(height: 12),
                      _InfoRow(label: 'App', value: 'LuminaFlow', textColor: textColor, secondaryColor: secondaryColor),
                      _InfoRow(label: 'Version', value: AppConstants.appVersion, textColor: textColor, secondaryColor: secondaryColor),
                      _InfoRow(label: 'Tagline', value: AppConstants.appTagline, textColor: textColor, secondaryColor: secondaryColor),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 60)),
          ],
        ),
      ),
    );
  }

  String _energyLabel(double level) {
    if (level < 0.33) return 'Rest Mode';
    if (level < 0.66) return 'Flow Mode';
    return 'Sprint Mode';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;
  final Color secondaryColor;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.textColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall(secondaryColor)),
          Text(value, style: AppTypography.bodySmall(textColor)),
        ],
      ),
    );
  }
}
