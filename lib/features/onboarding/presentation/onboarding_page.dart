import 'dart:async';

import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/app/theme/app_colors.dart';
import 'package:darjar/app/theme/app_radius.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/responsive/responsive_builder.dart';
import 'package:darjar/core/responsive/window_size_class.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/features/onboarding/presentation/app_store_launcher.dart';
import 'package:darjar/features/onboarding/presentation/web_landing_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    this.showWebLanding,
    this.openStore = openDarjarStore,
    super.key,
  });

  /// A test seam for verifying both platform presentations in widget tests.
  /// Production callers leave this null and use the compiled platform.
  final bool? showWebLanding;

  /// Keeps the store handoff testable without opening an external application.
  final Future<bool> Function(Uri) openStore;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isWebLanding = showWebLanding ?? kIsWeb;

    if (isWebLanding) {
      void onStart() {
        // Keep both links available even when a browser silently blocks a launch.
        context.push(AppRoutes.install);
        final store = darjarStoreForPlatform(defaultTargetPlatform);
        if (store != null) {
          unawaited(openStore(store));
        }
      }

      return WebLandingPage(
        heroBuilder: (onLearnMore) => _OnboardingHero(
          localizations: localizations,
          allowInternalScroll: false,
          actionLabel: localizations.landingLearnMore,
          actionIcon: Icons.keyboard_arrow_down_rounded,
          onAction: onLearnMore,
        ),
        onStart: onStart,
      );
    }

    return Scaffold(
      key: const Key('onboarding-page'),
      body: SafeArea(child: _OnboardingHero(localizations: localizations)),
    );
  }
}

class _OnboardingHero extends StatelessWidget {
  const _OnboardingHero({
    required this.localizations,
    this.allowInternalScroll = true,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final AppLocalizations localizations;
  final bool allowInternalScroll;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizeClass) {
        final expanded = sizeClass == WindowSizeClass.expanded;
        final welcome = _WelcomeContent(
          localizations,
          actionLabel: actionLabel,
          actionIcon: actionIcon,
          onAction: onAction,
        );
        final content = expanded
            ? Row(
                children: [
                  Expanded(child: welcome),
                  const SizedBox(width: AppSpacing.xxxLarge),
                  const Expanded(child: _OnboardingVisual()),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _OnboardingVisual(compact: true),
                  const SizedBox(height: AppSpacing.xxLarge),
                  welcome,
                ],
              );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xLarge),
              child: allowInternalScroll
                  ? SingleChildScrollView(child: content)
                  : content,
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent(
    this.localizations, {
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final AppLocalizations localizations;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localizations.onboardingHeadline,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.large),
        Text(
          localizations.onboardingDescription,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.xLarge),
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          children: [
            _Pillar(
              icon: Icons.people_rounded,
              label: localizations.community,
              color: AppColors.community,
            ),
            _Pillar(
              icon: Icons.location_on_rounded,
              label: localizations.directory,
              color: AppColors.directory,
            ),
            _Pillar(
              icon: Icons.home_rounded,
              label: localizations.residence,
              color: AppColors.residence,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxLarge),
        DarJarButton(
          key: onAction == null
              ? const Key('start-button')
              : const Key('landing-learn-more-button'),
          label: actionLabel ?? localizations.getStarted,
          icon: actionIcon ?? Icons.arrow_forward_rounded,
          iconAtEnd: true,
          expanded: true,
          onPressed: onAction ?? () => context.go(AppRoutes.accountResolution),
        ),
        if (onAction == null) ...[
          const SizedBox(height: AppSpacing.large),
          Row(
            key: const Key('onboarding-intro-items'),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.small,
            children: [
              Expanded(
                child: _IntroItem(
                  icon: Icons.apartment_outlined,
                  label: localizations.onboardingCreateResidence,
                ),
              ),
              Expanded(
                child: _IntroItem(
                  icon: Icons.people_outline_rounded,
                  label: localizations.onboardingJoinResidence,
                ),
              ),
              Expanded(
                child: _IntroItem(
                  icon: Icons.handyman_outlined,
                  label: localizations.onboardingOfferServices,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _IntroItem extends StatelessWidget {
  const _IntroItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        CircleAvatar(
          radius: AppSpacing.large,
          backgroundColor: dark
              ? colors.surfaceContainerHigh
              : colors.primary.withValues(alpha: 0.10),
          foregroundColor: colors.primary,
          child: Icon(icon, size: 20),
        ),
        const SizedBox(height: AppSpacing.xSmall),
        Text(
          label,
          style: theme.textTheme.labelLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.large,
        vertical: AppSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: dark
            ? theme.colorScheme.surfaceContainerHigh
            : color.withValues(alpha: 0.10),
        border: dark
            ? Border.all(color: theme.colorScheme.outlineVariant)
            : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: dark ? theme.colorScheme.primary : color, size: 20),
          const SizedBox(width: AppSpacing.small),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _OnboardingVisual extends StatelessWidget {
  const _OnboardingVisual({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: compact ? 220 : 520,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: dark
              ? const [Color(0xFF24413E), Color(0xFF172C2A)]
              : const [Color(0xFF16988D), Color(0xFF0A5F59)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            top: compact ? 24 : 72,
            start: compact ? 28 : 68,
            child: const _FloatingIcon(icon: Icons.chat_bubble_outline_rounded),
          ),
          PositionedDirectional(
            bottom: compact ? 24 : 72,
            end: compact ? 28 : 68,
            child: const _FloatingIcon(icon: Icons.handyman_outlined),
          ),
          Container(
            width: compact ? 112 : 180,
            height: compact ? 112 : 180,
            decoration: BoxDecoration(
              color: dark ? const Color(0xFFE4EAE8) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.apartment_rounded,
              size: compact ? 58 : 92,
              color: AppColors.directory,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingIcon extends StatelessWidget {
  const _FloatingIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xFFE4EAE8).withValues(alpha: 0.94)
            : Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.primary),
    );
  }
}
