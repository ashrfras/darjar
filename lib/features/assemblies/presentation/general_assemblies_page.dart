import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_documents.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_form.dart';
import 'package:darjar/features/community/presentation/create_post_page.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:darjar/features/residence/presentation/residence_president_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum GeneralAssemblyView { list, create, details, edit, announce }

class GeneralAssembliesPage extends ConsumerWidget {
  const GeneralAssembliesPage({
    this.assemblyId,
    this.view = GeneralAssemblyView.list,
    super.key,
  });

  final String? assemblyId;
  final GeneralAssemblyView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = AssemblyCopy(Localizations.localeOf(context).languageCode);
    final scope = ref.watch(residenceContextProvider);
    final residence = scope.value?.activeResidence;
    if (residence == null || !residence.canManageResidence) {
      return _AssemblyLayout(
        title: copy.assemblies,
        back: AppRoutes.administration,
        body: scope.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Text(copy.unavailable),
      );
    }

    if (view == GeneralAssemblyView.list) {
      return _AssemblyLayout(
        key: const Key('general-assemblies-page'),
        title: copy.assemblies,
        back: AppRoutes.administration,
        description: copy.description,
        action: DarJarButton(
          key: const Key('create-general-assembly-button'),
          label: copy.create,
          icon: Icons.add,
          expanded: MediaQuery.sizeOf(context).width < 600,
          onPressed: () => context.push(AppRoutes.createGeneralAssembly),
        ),
        body: ref
            .watch(generalAssembliesProvider(residence.id))
            .when(
              data: (assemblies) =>
                  _AssemblyList(copy: copy, assemblies: assemblies),
              error: (_, _) => Text(copy.error),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
      );
    }
    if (view == GeneralAssemblyView.create) {
      return GeneralAssemblyForm(
        key: ValueKey(residence.id),
        residenceId: residence.id,
        copy: copy,
        back: AppRoutes.generalAssemblies,
      );
    }

    final id = assemblyId!;
    final detailsPath = AppRoutes.generalAssembly(id);
    final canAnnounce = scope.value!.residences.any(
      (memberResidence) => memberResidence.id == residence.id,
    );
    final assembly = ref.watch(
      generalAssemblyProvider((residenceId: residence.id, id: id)),
    );
    return assembly.when(
      data: (value) {
        if (value == null ||
            (view == GeneralAssemblyView.announce && !canAnnounce)) {
          return _AssemblyLayout(
            title: copy.assemblies,
            back: AppRoutes.generalAssemblies,
            body: Text(copy.unavailable),
          );
        }
        if (view == GeneralAssemblyView.announce) {
          return CreatePostPage(
            key: ValueKey((residence.id, id)),
            returnLocation: detailsPath,
            eventDraft: _announcement(copy, residence, value),
          );
        }
        if (view == GeneralAssemblyView.edit) {
          return GeneralAssemblyForm(
            key: ValueKey((residence.id, id)),
            residenceId: residence.id,
            assembly: value,
            copy: copy,
            back: detailsPath,
          );
        }
        return _AssemblyLayout(
          title: copy.title(value.kind),
          back: AppRoutes.generalAssemblies,
          body: _AssemblyDetails(
            key: ValueKey((residence.id, id)),
            copy: copy,
            residence: residence,
            assembly: value,
            onEdit: () => context.push('$detailsPath/edit'),
            onAnnounce: canAnnounce
                ? () => context.push('$detailsPath/announce')
                : null,
          ),
        );
      },
      error: (_, _) => _AssemblyLayout(
        title: copy.assemblies,
        back: AppRoutes.generalAssemblies,
        body: Text(copy.error),
      ),
      loading: () => _AssemblyLayout(
        title: copy.assemblies,
        back: AppRoutes.generalAssemblies,
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  CommunityEventDraft _announcement(
    AssemblyCopy copy,
    UserResidence residence,
    GeneralAssembly assembly,
  ) {
    final numberedAgenda = [
      for (var index = 0; index < assembly.agenda.length; index++)
        '${index + 1}. ${assembly.agenda[index]}',
    ].join('\n');
    final second = assembly.secondMeeting;
    return CommunityEventDraft(
      residenceId: residence.id,
      generalAssemblyId: assembly.id,
      title: copy.title(assembly.kind),
      date: copy.dateTime(assembly.firstMeeting),
      location: assembly.venue,
      content: [
        copy.t(
          'ندعو الملاك المشتركين إلى حضور الجمع العام.',
          'Co-owners are invited to attend the general assembly.',
        ),
        '${copy.agenda}\n$numberedAgenda',
        if (second != null)
          copy.t(
            'إذا لم يكتمل النصاب، يُعقد الاجتماع الثاني يوم ${copy.dateTime(second)}.',
            'If quorum is not met, the second meeting is scheduled for ${copy.dateTime(second)}.',
          ),
        if (assembly.notes.isNotEmpty) assembly.notes,
      ].join('\n\n'),
    );
  }
}

class _AssemblyLayout extends StatelessWidget {
  const _AssemblyLayout({
    required this.title,
    required this.back,
    required this.body,
    this.action,
    this.description,
    super.key,
  });

  final String title;
  final String back;
  final Widget body;
  final Widget? action;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: action == null
          ? EdgeInsets.all(compact ? AppSpacing.medium : AppSpacing.xLarge)
          : EdgeInsets.fromLTRB(
              compact ? 12 : AppSpacing.xLarge,
              compact ? AppSpacing.small : AppSpacing.xLarge,
              compact ? 12 : AppSpacing.xLarge,
              compact ? 28 : AppSpacing.xxxLarge,
            ),
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: action == null ? 820 : 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DarJarSubpageHeader(
                title: title,
                fallbackLocation: back,
                description: compact ? null : description,
                action: compact ? null : action,
              ),
              if (compact && action != null) ...[
                const SizedBox(height: AppSpacing.medium),
                action!,
              ],
              const SizedBox(height: AppSpacing.large),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

class _AssemblyList extends StatelessWidget {
  const _AssemblyList({required this.copy, required this.assemblies});

  final AssemblyCopy copy;
  final List<GeneralAssembly> assemblies;

  @override
  Widget build(BuildContext context) {
    if (assemblies.isEmpty) {
      return DarJarCard(
        child: Text(
          copy.t('لا توجد جموع عامة بعد.', 'No general assemblies yet.'),
        ),
      );
    }
    final now = DateTime.now();
    final wallClockNow = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    final upcoming = <GeneralAssembly>[];
    final past = <GeneralAssembly>[];
    for (final assembly in assemblies) {
      final last = assembly.secondMeeting ?? assembly.firstMeeting;
      (last.isBefore(wallClockNow) ? past : upcoming).add(assembly);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (upcoming.isNotEmpty)
          _section(context, copy.t('المقبلة', 'Upcoming'), upcoming),
        if (upcoming.isNotEmpty && past.isNotEmpty)
          const SizedBox(height: AppSpacing.large),
        if (past.isNotEmpty)
          _section(context, copy.t('السابقة', 'Past'), past.reversed.toList()),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<GeneralAssembly> entries,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AppSpacing.small),
      DarJarCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(copy.cardTitle(entries[i].kind)),
                subtitle: Text(
                  '${copy.dateTime(entries[i].firstMeeting)}\n${entries[i].venue}',
                ),
                trailing: const Icon(Icons.navigate_next),
                onTap: () =>
                    context.push(AppRoutes.generalAssembly(entries[i].id)),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _AssemblyDetails extends ConsumerWidget {
  const _AssemblyDetails({
    required this.copy,
    required this.residence,
    required this.assembly,
    required this.onAnnounce,
    required this.onEdit,
    super.key,
  });

  final AssemblyCopy copy;
  final UserResidence residence;
  final GeneralAssembly assembly;
  final VoidCallback? onAnnounce;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(residenceDirectoryProvider);
    final data = directory.value;
    final president = data == null
        ? null
        : residencePresidentMember(residence, data);
    final name = president != null && hasAvailablePresidentProfile(president)
        ? president.name
        : null;
    final heading = Theme.of(context).textTheme.titleMedium;
    final second = assembly.secondMeeting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarJarCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(residence.name, style: heading),
              if (residence.address.isNotEmpty) Text(residence.address),
              if (name != null) Text('${copy.president} • $name'),
              const Divider(height: AppSpacing.xLarge),
              _detail(
                copy.meeting(AssemblyMeeting.first),
                copy.dateTime(assembly.firstMeeting),
              ),
              if (second != null)
                _detail(
                  copy.meeting(AssemblyMeeting.second),
                  copy.dateTime(second),
                ),
              _detail(copy.venue, assembly.venue),
              const Divider(height: AppSpacing.xLarge),
              Text(copy.agenda, style: heading),
              const SizedBox(height: AppSpacing.small),
              for (var i = 0; i < assembly.agenda.length; i++)
                _detail('${i + 1}.', assembly.agenda[i]),
              if (assembly.notes.isNotEmpty) ...[
                const Divider(height: AppSpacing.xLarge),
                Text(copy.notes, style: heading),
                Text(assembly.notes),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        GeneralAssemblyDocuments(
          copy: copy,
          residence: residence,
          assembly: assembly,
        ),
        const SizedBox(height: AppSpacing.large),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: onAnnounce == null
                    ? null
                    : DarJarButton(
                        label: copy.announce,
                        icon: Icons.campaign_outlined,
                        onPressed: onAnnounce,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            DarJarButton(
              key: const Key('edit-general-assembly-button'),
              label: AppLocalizations.of(context).edit,
              icon: Icons.edit_outlined,
              variant: DarJarButtonVariant.secondary,
              onPressed: onEdit,
            ),
          ],
        ),
      ],
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xSmall),
    child: Text('$label  $value'),
  );
}
