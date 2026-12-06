/// Modal bottom sheet "Tentang Wall o' Pay" ([AboutWallOPaySheet]) yang menampilkan
/// informasi versi, filosofi desain Misty Pine (Hybrid Mix), fitur utama, dan tautan repositori.
library;

import 'package:flutter/material.dart';

import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/update_checker.dart';
import 'app_changelog.dart';

/// Menampilkan modal bottom sheet berisi informasi aplikasi, filosofi brand, dan lore Wall o' Pay.
void showAboutWallOPaySheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const AboutWallOPaySheet(),
  );
}

class AboutWallOPaySheet extends StatelessWidget {
  const AboutWallOPaySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final isIndonesian = AppLocale.code == 'id';
    final colors = context.themeColors;
    final mutedColor = colors.textMuted;
    final borderColor = colors.borderOutline;
    final sectionGold = colors.isDark ? AppColors.mistyDockActive : colors.primary;
    final sectionAccent = colors.isDark
        ? AppColors.mistyDockActive
        : colors.accentSecondary;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return GlassSheetContainer(
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Drag handle
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.textMuted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),

              // Title Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('About Wall o\' Pay'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textPrimary,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: context.tr('Close'),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: colors.borderOutline.withValues(alpha: 0.5),
              ),

              // Scrollable Body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  children: [
                    // Brand Header Card
                    Container(
                      width: double.infinity,
                      padding: colors.isDark
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 20,
                            ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.mistyHeroStart,
                            AppColors.mistyHeroEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.mistyDockActive.withValues(
                            alpha: 0.24,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: colors.isDark
                                    ? colors.borderOutline.withValues(
                                        alpha: 0.85,
                                      )
                                    : Colors.white.withValues(alpha: 0.25),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primary.withValues(alpha: 0.20),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Wall o' Pay",
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: AppColors.mistyOnPrimary,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mistyPrimary.withValues(
                                alpha: 0.35,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.mistyDockActive.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Text(
                              'v${UpdateCheckerService.currentVersion} • Release',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.mistyDockActive,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.tr('Clearer cashflow, calmer days.'),
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.isDark
                                  ? mutedColor
                                  : Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Lore Quote Highlight Card
                    AppCard(
                      featured: true,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/new_asset/expression/expression_01.png',
                            width: 28,
                            height: 28,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              context.tr(
                                'Quiet clarity, steady rhythm, and calm control over every move.',
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Brand Lore & Philosophy
                    Text(
                      context.tr('Brand Lore & Philosophy'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: sectionGold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        'Wall o\' Pay was built with a singular vision: managing personal finances should feel calm, effortless, and crystal clear—never cluttered or intimidating. Here is the meaning behind our identity:',
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: mutedColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Official Wendy Mascot Card
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.mistyHeroStart,
                            AppColors.mistyHeroEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.mistyDockActive.withValues(
                            alpha: 0.32,
                          ),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.mistyCanopyTop.withValues(
                              alpha: 0.22,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              colors.heroBgAsset,
                              fit: BoxFit.cover,
                              opacity: const AlwaysStoppedAnimation(0.24),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/new_asset/expression/expression_10.png',
                                  width: 72,
                                  height: 90,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/logo.png',
                                            height: 18,
                                            width: 18,
                                            fit: BoxFit.contain,
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            "Wall o' Pay",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.2,
                                              color: AppColors.mistyOnPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.mistyDockActive
                                                  .withValues(alpha: 0.18),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: AppColors.mistyDockActive
                                                    .withValues(alpha: 0.40),
                                              ),
                                            ),
                                            child: const Text(
                                              'Mascot',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.mistyDockActive,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        context.tr(
                                          'Wendy · Official Mascot Companion',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        context.tr(
                                          'Meet Wendy, your calm companion navigating daily cashflow with Misty Pine clarity and ease.',
                                        ),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4 Lore Pillars
                    _LoreCard(
                      icon: Icons.shield_outlined,
                      title: context.tr('The Protective Wall'),
                      description: context.tr(
                        'A steadfast financial barrier that shields you from overspending and safeguards your privacy with offline-first data sovereignty.',
                      ),
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 10),
                    _LoreCard(
                      icon: Icons.savings_outlined,
                      title: context.tr('Pay Yourself First'),
                      description: context.tr(
                        'Reframing "Pay" into "Pay yourself first"—every rupiah budgeted and saved fuels your momentum toward bigger goals.',
                      ),
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 10),
                    _LoreCard(
                      icon: Icons.eco_outlined,
                      title: context.tr('Calm Horizon'),
                      description: context.tr(
                        'The steady satisfaction of hitting savings goals, clearing debts, and building lasting financial peace.',
                      ),
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 10),
                    _LoreCard(
                      icon: Icons.park_outlined,
                      title: context.tr('Misty Pine'),
                      description: context.tr(
                        'A serene alpine pine canopy paired with low-glare river-mist surfaces, replacing noisy neon dashboards with quiet clarity.',
                      ),
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 24),

                    // Section: Core Principles
                    Text(
                      context.tr('Core Principles'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: sectionGold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PrincipleRow(
                      icon: Icons.offline_bolt_outlined,
                      title: context.tr('Offline-First Architecture'),
                      subtitle: context.tr(
                        'Fast SQLite storage with zero latency and complete local privacy.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _PrincipleRow(
                      icon: Icons.cloud_done_outlined,
                      title: context.tr('Seamless Cloud Sync'),
                      subtitle: context.tr(
                        'Optional real-time backup to Firebase for multi-device continuity.',
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: App Information & Actions
                    Text(
                      context.tr('App Information'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: sectionAccent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _MetaRow(
                            label: context.tr('Developer'),
                            value: 'Hyenavia',
                          ),
                          Divider(
                            height: 16,
                            color: colors.borderOutline.withValues(alpha: 0.45),
                          ),
                          _MetaRow(
                            label: context.tr('License'),
                            value: 'MIT License (Open Source)',
                          ),
                          Divider(
                            height: 16,
                            color: colors.borderOutline.withValues(alpha: 0.45),
                          ),
                          _MetaRow(
                            label: context.tr('Source Code'),
                            value: 'GitHub Repository',
                            isLink: true,
                            onTap: () {
                              UpdateCheckerService.openExternalLink(
                                'https://github.com/hyenavia/wall-o-pay',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: sectionAccent,
                              side: BorderSide(
                                color: sectionAccent.withValues(alpha: 0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(
                              Icons.history_edu_rounded,
                              size: 18,
                            ),
                            label: Text(
                              context.tr('Version Changelog'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              showAppChangelogSheet(context);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.isDark
                                  ? AppColors.mistyHeroBg
                                  : colors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: colors.isDark
                                      ? AppColors.mistyDockActive.withValues(
                                          alpha: 0.35,
                                        )
                                      : colors.primary,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.feedback_outlined, size: 18),
                            label: Text(
                              context.tr('Send Feedback'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              final url = isIndonesian
                                  ? 'https://forms.gle/jzhTG5HmxA96xCsX8'
                                  : 'https://forms.gle/W5MNr8eeZcmiiPbp9';
                              UpdateCheckerService.openExternalLink(url);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoreCard extends StatelessWidget {
  const _LoreCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.borderColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final iconAccent = colors.isDark ? AppColors.mistyDockActive : colors.primary;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconAccent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: iconAccent.withValues(alpha: 0.35),
                width: 0.8,
              ),
            ),
            child: Center(
              child: phosphorForIcon(icon) != null
                  ? AppDuotoneIcon(
                      phosphorForIcon(icon)!,
                      color: iconAccent,
                      size: 20,
                    )
                  : Icon(icon, color: iconAccent, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textMuted,
                    height: 1.35,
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

class _PrincipleRow extends StatelessWidget {
  const _PrincipleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final iconAccent = colors.isDark ? AppColors.mistyDockActive : colors.primary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: iconAccent.withValues(alpha: 0.25),
              width: 0.8,
            ),
          ),
          child: Center(
            child: phosphorForIcon(icon) != null
                ? AppDuotoneIcon(
                    phosphorForIcon(icon)!,
                    color: iconAccent,
                    size: 18,
                  )
                : Icon(icon, color: iconAccent, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.textMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.isLink = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool isLink;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final linkAccent = colors.isDark
        ? AppColors.mistyDockActive
        : colors.accentSecondary;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: colors.textMuted)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isLink ? linkAccent : colors.textPrimary,
              ),
            ),
            if (isLink) ...[
              const SizedBox(width: 4),
              Icon(Icons.open_in_new_rounded, size: 14, color: linkAccent),
            ],
          ],
        ),
      ],
    );

    if (isLink && onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: content,
      );
    }
    return content;
  }
}
