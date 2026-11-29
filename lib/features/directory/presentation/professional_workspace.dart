import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/app/theme/app_colors.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/widgets/darjar_badge.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/core/widgets/darjar_phone_number.dart';
import 'package:darjar/features/auth/data/auth_repository.dart';
import 'package:darjar/features/directory/data/directory_repository.dart';
import 'package:darjar/features/directory/data/professional_profile_repository.dart';
import 'package:darjar/features/directory/data/service_categories_repository.dart';
import 'package:darjar/features/directory/presentation/create_service_page.dart';
import 'package:darjar/features/directory/presentation/directory_entry_image.dart';
import 'package:darjar/features/directory/presentation/directory_profile_page.dart';
import 'package:darjar/features/directory/presentation/professional_share_card.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/presentation/moroccan_cities.dart';
import 'package:darjar/features/shell/presentation/darjar_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

enum ProfessionalWorkspaceView { manage, edit, preview }

class ProfessionalWorkspace extends ConsumerWidget {
  const ProfessionalWorkspace({
    this.view = ProfessionalWorkspaceView.manage,
    super.key,
  });

  final ProfessionalWorkspaceView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spaces = ref.watch(residenceContextProvider);
    if (spaces.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (spaces.hasError) {
      return Scaffold(
        body: Center(
          child: DarJarButton(
            label: l10n.accountResolutionRetry,
            onPressed: () => ref.invalidate(residenceContextProvider),
          ),
        ),
      );
    }
    final selection = spaces.requireValue;
    final id = selection.activeProfessionalId;
    if (id == null) {
      final destination = selection.activeResidence == null
          ? AppRoutes.residenceSetup
          : AppRoutes.community;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final router = GoRouter.of(context);
        final path = router.routeInformationProvider.value.uri.path;
        if (path == AppRoutes.professional ||
            path == AppRoutes.editProfessional ||
            path == AppRoutes.previewProfessional) {
          router.go(destination);
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final entry = ref.watch(directoryEntryProvider(id));
    final user = ref.watch(authRepositoryProvider).currentUser;
    return DarJarProfessionalShell(
      key: const Key('professional-workspace'),
      residenceContext: selection,
      child: entry.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: DarJarButton(
            label: l10n.accountResolutionRetry,
            onPressed: () => ref.invalidate(directoryEntryProvider(id)),
          ),
        ),
        data: (listing) {
          if (listing == null || !listing.isOwnedBy(user?.uid)) {
            return Center(child: Text(l10n.professionalProfileUnavailable));
          }
          if (view == ProfessionalWorkspaceView.edit) {
            return CreateServicePage(
              key: ValueKey(id),
              entryId: id,
              professional: true,
            );
          }
          final recommendations = ref.watch(
            directoryEntryRecommendationsProvider(id),
          );
          return recommendations.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: DarJarButton(
                label: l10n.accountResolutionRetry,
                onPressed: () =>
                    ref.invalidate(directoryEntryRecommendationsProvider(id)),
              ),
            ),
            data: (recommendations) {
              final profile = mergeDirectoryRecommendations(
                listing,
                recommendations,
              );
              return view == ProfessionalWorkspaceView.preview
                  ? DirectoryProfilePage(entryId: id, preview: profile)
                  : _WorkspaceContent(entry: profile);
            },
          );
        },
      ),
    );
  }
}

enum _ServiceAction { pause, resume, delete }

class _WorkspaceContent extends ConsumerStatefulWidget {
  const _WorkspaceContent({required this.entry});

  final DirectoryEntry entry;

  @override
  ConsumerState<_WorkspaceContent> createState() => _WorkspaceContentState();
}

class _WorkspaceContentState extends ConsumerState<_WorkspaceContent> {
  bool _updating = false;
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final categories = ref.watch(serviceCategoriesProvider);
    final category = categories.value
        ?.where((category) => category.id == entry.categoryId)
        .firstOrNull;
    final specialty = category?.localizedLongName(language) ?? '';
    final services = [
      for (final service
          in category?.subcategories ?? const <ServiceSubcategory>[])
        if (entry.subcategoryIds.contains(service.id))
          service.localizedName(language),
    ];
    final localizedCity = moroccanCityNameForLocale(
      entry.city,
      l10n.localeName,
    );
    final city = localizedCity.isEmpty ? entry.city : localizedCity;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xLarge),
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DarJarPageHeader(
                title: l10n.professionalWorkspaceTitle,
                description: l10n.professionalWorkspaceDescription,
              ),
              const SizedBox(height: AppSpacing.large),
              DarJarCard(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DirectoryEntryImage(entry: entry, radius: 28),
                        const SizedBox(width: AppSpacing.medium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.name, style: textTheme.headlineSmall),
                              if (specialty.isNotEmpty)
                                Text(
                                  specialty,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              if (entry.isPaused) ...[
                                const SizedBox(height: AppSpacing.xSmall),
                                DarJarBadge(
                                  label: l10n.professionalActivityPaused,
                                  tone: DarJarBadgeTone.warning,
                                ),
                              ],
                            ],
                          ),
                        ),
                        PopupMenuButton<_ServiceAction>(
                          key: const Key('professional-service-options'),
                          tooltip: l10n.professionalServiceOptions,
                          icon: _updating
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.more_vert_rounded),
                          enabled: !_updating,
                          onSelected: _applyAction,
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              key: const Key(
                                'professional-service-availability',
                              ),
                              value: entry.isPaused
                                  ? _ServiceAction.resume
                                  : _ServiceAction.pause,
                              child: Text(
                                entry.isPaused
                                    ? l10n.professionalResumeActivity
                                    : l10n.professionalPauseActivity,
                              ),
                            ),
                            if (!entry.hasFeedback)
                              PopupMenuItem(
                                key: const Key(
                                  'delete-professional-service-button',
                                ),
                                value: _ServiceAction.delete,
                                child: Text(l10n.professionalDeleteService),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Wrap(
                      spacing: AppSpacing.large,
                      runSpacing: AppSpacing.xSmall,
                      children: [
                        if (city.isNotEmpty)
                          _ProfileDetail(
                            icon: Icons.location_on_outlined,
                            child: Text(city, style: textTheme.bodyMedium),
                          ),
                        _ProfileDetail(
                          icon: Icons.phone_outlined,
                          child: DarJarPhoneNumber(entry.phone),
                        ),
                      ],
                    ),
                    if (entry.profession.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.medium),
                      Text(entry.profession, style: textTheme.bodyLarge),
                    ],
                    if (services.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.small),
                      Wrap(
                        spacing: AppSpacing.small,
                        runSpacing: AppSpacing.xSmall,
                        children: [
                          for (final service in services)
                            Chip(label: Text(service)),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.large),
                    Wrap(
                      spacing: AppSpacing.medium,
                      runSpacing: AppSpacing.small,
                      children: [
                        DarJarButton(
                          label: l10n.editService,
                          icon: Icons.edit_outlined,
                          onPressed: _updating
                              ? null
                              : () => context.push(AppRoutes.editProfessional),
                        ),
                        Builder(
                          builder: (buttonContext) => DarJarButton(
                            key: const Key('share-professional-card-button'),
                            label: _sharing
                                ? l10n.professionalCardPreparing
                                : l10n.professionalShareCard,
                            icon: Icons.share_outlined,
                            variant: DarJarButtonVariant.secondary,
                            onPressed:
                                _updating ||
                                    _sharing ||
                                    entry.isPaused ||
                                    categories.isLoading
                                ? null
                                : () => _shareCard(
                                    buttonContext,
                                    specialty: specialty,
                                    city: city,
                                    services: services,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.small),
                    DarJarButton(
                      label: l10n.professionalPreview,
                      icon: Icons.visibility_outlined,
                      variant: DarJarButtonVariant.tertiary,
                      onPressed: _updating
                          ? null
                          : () => context.push(AppRoutes.previewProfessional),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.large),
              DarJarCard(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.professionalReputation,
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    Wrap(
                      spacing: AppSpacing.large,
                      runSpacing: AppSpacing.small,
                      children: [
                        _ReputationMetric(
                          icon: Icons.thumb_up_alt_outlined,
                          label: l10n.recommendations,
                          value: '${entry.recommendationCount}',
                        ),
                        _ReputationMetric(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: l10n.professionalReviews,
                          value: '${entry.reviews.length}',
                        ),
                        if (entry.score > 0)
                          _ReputationMetric(
                            icon: Icons.star_border_rounded,
                            label: l10n.recommendationScore,
                            value: '${entry.score}',
                          ),
                      ],
                    ),
                    if (entry.recommendationCount == 0 ||
                        entry.reviews.isEmpty) ...[
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        entry.recommendationCount == 0
                            ? l10n.professionalReputationEmpty
                            : l10n.noReviewsYet,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                    for (final review in entry.reviews) ...[
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(review.author),
                        subtitle: Text(review.comment),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareCard(
    BuildContext buttonContext, {
    required String specialty,
    required String city,
    required List<String> services,
  }) async {
    final entry = widget.entry;
    if (_sharing || _updating || entry.isPaused) return;
    final l10n = AppLocalizations.of(context);
    final box = buttonContext.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final url = AppRoutes.directoryProfileUrl(entry.id);
    setState(() => _sharing = true);
    try {
      final png = await ProfessionalShareCard.render(
        name: entry.name,
        specialty: specialty.isEmpty ? entry.profession : specialty,
        city: city,
        categoryId: entry.categoryId,
        services: services,
        recommendationCount: entry.recommendationCount,
        url: url,
        locale: Localizations.localeOf(context),
        direction: Directionality.of(context),
      );
      if (!mounted || widget.entry.id != entry.id || widget.entry.isPaused) {
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(png, mimeType: 'image/png')],
          fileNameOverrides: const ['بطاقة_مهنية.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.professionalCardShareFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _applyAction(_ServiceAction action) async {
    if (_updating) return;
    final entry = widget.entry;
    final l10n = AppLocalizations.of(context);
    final deleting = action == _ServiceAction.delete;
    if (action != _ServiceAction.resume) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            deleting
                ? l10n.professionalDeleteTitle
                : l10n.professionalPauseTitle,
          ),
          content: Text(
            deleting
                ? l10n.professionalDeleteDescription(entry.name)
                : l10n.professionalPauseDescription,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: Key(
                deleting
                    ? 'confirm-delete-professional-service-button'
                    : 'confirm-pause-professional-service-button',
              ),
              style: deleting
                  ? FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                deleting ? l10n.delete : l10n.professionalPauseActivity,
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted || _updating) return;
    }

    final auth = ref.read(authRepositoryProvider);
    final user = auth.currentUser;
    if (user == null || !entry.isOwnedBy(user.uid)) return;

    // The listing may disappear from its stream before the delete response.
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final repository = container.read(professionalProfileRepositoryProvider);
    setState(() => _updating = true);
    try {
      if (deleting) {
        await repository.delete(user, entry.id);
      } else {
        await repository.setPaused(
          user,
          entry.id,
          paused: action == _ServiceAction.pause,
        );
      }
      if (!messenger.mounted || auth.currentUser?.uid != user.uid) return;
      if (deleting) refreshProfessionalSpace(container, user);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (action) {
            _ServiceAction.delete => l10n.professionalServiceDeleted,
            _ServiceAction.pause => l10n.professionalServicePaused,
            _ServiceAction.resume => l10n.professionalServiceResumed,
          }),
        ),
      );
    } catch (error) {
      if (!messenger.mounted || auth.currentUser?.uid != user.uid) return;
      final hasFeedback =
          error is DirectoryFailure && error.code == 'service-has-feedback';
      if (hasFeedback) {
        container.invalidate(directoryEntryRecommendationsProvider(entry.id));
      }
      if (deleting && !mounted) refreshProfessionalSpace(container, user);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            hasFeedback
                ? l10n.professionalServiceHasFeedback
                : deleting
                ? l10n.professionalServiceDeleteFailed
                : l10n.professionalAvailabilityUpdateFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.inkMuted),
        const SizedBox(width: AppSpacing.xSmall),
        Flexible(child: child),
      ],
    );
  }
}

class _ReputationMetric extends StatelessWidget {
  const _ReputationMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _ProfileDetail(
      icon: icon,
      child: Text.rich(
        TextSpan(
          style: textTheme.bodyMedium,
          children: [
            TextSpan(text: value, style: textTheme.titleMedium),
            TextSpan(text: '  $label'),
          ],
        ),
      ),
    );
  }
}
