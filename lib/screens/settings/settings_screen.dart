import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/progress_controller.dart';
import '../../state/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController =
        context.watch<SettingsController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: _SettingsBackground(),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: settingsController.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : _buildContent(
                          context,
                          settingsController,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spaceMD,
        AppSizes.spaceSM,
        AppSizes.spaceLG,
        AppSizes.spaceSM,
      ),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.arrow_back_rounded,
            onTap: () {
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(
            width: AppSizes.spaceMD,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                        color: AppColors.deepPurple,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  'Make RangRekha feel just right',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color:
                            AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    SettingsController settingsController,
  ) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spaceLG,
        AppSizes.spaceMD,
        AppSizes.spaceLG,
        AppSizes.spaceXXXL,
      ),
      children: [
        _SettingsSection(
          title: 'Sound & Feel',
          icon: Icons.tune_rounded,
          children: [
            _SettingsToggleTile(
              icon: Icons.music_note_rounded,
              title: 'Music',
              subtitle:
                  'Background music while playing',
              value:
                  settingsController.musicEnabled,
              color: AppColors.magenta,
              onChanged:
                  settingsController.setMusicEnabled,
            ),
            const _SettingsDivider(),
            _SettingsToggleTile(
              icon: Icons.volume_up_rounded,
              title: 'Sound Effects',
              subtitle:
                  'Game sounds and celebrations',
              value:
                  settingsController.soundEnabled,
              color: AppColors.teal,
              onChanged:
                  settingsController.setSoundEnabled,
            ),
            const _SettingsDivider(),
            _SettingsToggleTile(
              icon: Icons.vibration_rounded,
              title: 'Vibration',
              subtitle:
                  'Gentle haptic feedback while playing',
              value:
                  settingsController.hapticsEnabled,
              color: AppColors.gold,
              onChanged:
                  settingsController.setHapticsEnabled,
            ),
          ],
        ),

        const SizedBox(
          height: AppSizes.spaceLG,
        ),

        _SettingsSection(
          title: 'Game Progress',
          icon: Icons.auto_awesome_rounded,
          children: [
            _ProgressSummary(),
            const _SettingsDivider(),
            _SettingsActionTile(
              icon: Icons.restart_alt_rounded,
              iconColor: AppColors.coral,
              title: 'Reset Progress',
              subtitle:
                  'Start the 100-level journey again',
              onTap: () {
                _showResetProgressDialog(context);
              },
            ),
          ],
        ),

        const SizedBox(
          height: AppSizes.spaceLG,
        ),

        _SettingsSection(
          title: 'About',
          icon: Icons.info_outline_rounded,
          children: [
            _SettingsActionTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: AppColors.primary,
              title: 'Privacy Policy',
              subtitle:
                  'Privacy information for RangRekha',
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Privacy Policy will be added before release.',
                      ),
                    ),
                  );
              },
            ),
            const _SettingsDivider(),
            const _AboutTile(),
          ],
        ),

        const SizedBox(
          height: AppSizes.spaceXL,
        ),

        Center(
          child: Column(
            children: [
              Image.asset(
                'assets/images/branding/rr_logo_mark.png',
                width: 48,
                height: 48,
              ),
              const SizedBox(
                height: AppSizes.spaceXS,
              ),
              Text(
                'RangRekha',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(
                      color: AppColors.deepPurple,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                'Rangoli Puzzle',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showResetProgressDialog(
    BuildContext context,
  ) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.restart_alt_rounded,
            color: AppColors.coral,
            size: 38,
          ),
          title: const Text(
            'Reset Progress?',
          ),
          content: const Text(
            'This will reset your unlocked levels, '
            'stars and coins. Your sound and music '
            'settings will stay unchanged.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment:
              MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'CANCEL',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: AppColors.white,
              ),
              child: const Text(
                'RESET',
              ),
            ),
          ],
        );
      },
    );

    if (shouldReset != true || !context.mounted) {
      return;
    }

    await context
        .read<ProgressController>()
        .resetProgress();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Progress reset. Your Rangoli journey starts again at Level 1.',
          ),
        ),
      );
  }
}

class _ProgressSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final progress =
        context.watch<ProgressController>();

    return Padding(
      padding: const EdgeInsets.all(
        AppSizes.spaceMD,
      ),
      child: Row(
        children: [
          Expanded(
            child: _MiniStat(
              icon: Icons.flag_rounded,
              value: '${progress.currentLevel}',
              label: 'LEVEL',
              color: AppColors.primary,
            ),
          ),
          Expanded(
            child: _MiniStat(
              icon: Icons.star_rounded,
              value: '${progress.totalStars}',
              label: 'STARS',
              color: AppColors.gold,
            ),
          ),
          Expanded(
            child: _MiniStat(
              icon: Icons.monetization_on_rounded,
              value: '${progress.totalCoins}',
              label: 'COINS',
              color: AppColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: AppSizes.iconMD,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(
          AppSizes.radiusLG,
        ),
        border: Border.all(
          color: AppColors.divider,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppColors.deepPurple.withValues(
              alpha: 0.07,
            ),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.spaceMD,
              AppSizes.spaceMD,
              AppSizes.spaceMD,
              AppSizes.spaceXS,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    gradient:
                        AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(
                  width: AppSizes.spaceSM,
                ),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                        color: AppColors.deepPurple,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsToggleTile
    extends StatelessWidget {
  const _SettingsToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMD,
        vertical: AppSizes.spaceXS,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(
                AppSizes.radiusMD,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: AppSizes.iconMD,
            ),
          ),
          const SizedBox(
            width: AppSizes.spaceSM,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color:
                            AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor:
                AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingsActionTile
    extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(
            AppSizes.spaceMD,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(
                    alpha: 0.11,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    AppSizes.radiusMD,
                  ),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                ),
              ),
              const SizedBox(
                width: AppSizes.spaceSM,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(
                            fontWeight:
                                FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: AppColors
                                .textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(
        AppSizes.spaceMD,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(
                alpha: 0.11,
              ),
              borderRadius: BorderRadius.circular(
                AppSizes.radiusMD,
              ),
            ),
            child: const Icon(
              Icons.palette_outlined,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(
            width: AppSizes.spaceSM,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'RangRekha: Rangoli Puzzle',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Version 1.0.0',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color:
                            AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMD,
      ),
      child: Divider(
        height: 1,
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor:
          AppColors.deepPurple.withValues(
        alpha: 0.15,
      ),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSizes.iconButtonSize,
          height: AppSizes.iconButtonSize,
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _SettingsBackground extends StatelessWidget {
  const _SettingsBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SettingsBackgroundPainter(),
    );
  }
}

class _SettingsBackgroundPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final paint = Paint()
      ..color =
          AppColors.primary.withValues(
        alpha: 0.035,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final dotPaint = Paint()
      ..color = AppColors.gold.withValues(
        alpha: 0.14,
      );

    canvas.drawCircle(
      Offset(
        size.width * 0.05,
        size.height * 0.20,
      ),
      68,
      paint,
    );

    canvas.drawCircle(
      Offset(
        size.width * 0.95,
        size.height * 0.75,
      ),
      95,
      paint,
    );

    const dots = [
      Offset(0.08, 0.10),
      Offset(0.91, 0.18),
      Offset(0.13, 0.49),
      Offset(0.86, 0.56),
      Offset(0.17, 0.87),
      Offset(0.80, 0.93),
    ];

    for (final dot in dots) {
      canvas.drawCircle(
        Offset(
          dot.dx * size.width,
          dot.dy * size.height,
        ),
        3,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}
