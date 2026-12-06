import 'dart:typed_data';

import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_pdf.dart';
import 'package:darjar/features/auth/data/auth_repository.dart';
import 'package:darjar/features/documents/data/residence_documents_repository.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:darjar/features/residence/presentation/residence_president_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class GeneralAssemblyPreparation extends ConsumerStatefulWidget {
  const GeneralAssemblyPreparation({
    required this.copy,
    required this.residence,
    required this.assembly,
    required this.onAnnounce,
    super.key,
  });

  final AssemblyCopy copy;
  final UserResidence residence;
  final GeneralAssembly assembly;
  final VoidCallback? onAnnounce;

  @override
  ConsumerState<GeneralAssemblyPreparation> createState() =>
      _GeneralAssemblyPreparationState();
}

class _GeneralAssemblyPreparationState
    extends ConsumerState<GeneralAssemblyPreparation> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    return AssemblyActionSection(
      title: copy.preparation,
      busy: _busy,
      actions: [
        _documentTile(
          AssemblyDocumentKind.invitation,
          Icons.mail_outline,
          copy.invitationHint,
        ),
        _documentTile(
          AssemblyDocumentKind.attendance,
          Icons.list_alt_outlined,
          copy.attendanceHint,
        ),
        ListTile(
          enabled: !_busy && widget.onAnnounce != null,
          leading: const Icon(Icons.campaign_outlined),
          title: Text(copy.notify),
          subtitle: Text(copy.notifyHint),
          trailing: const Icon(Icons.navigate_next),
          onTap: _busy ? null : widget.onAnnounce,
        ),
      ],
    );
  }

  Widget _documentTile(AssemblyDocumentKind kind, IconData icon, String hint) =>
      ListTile(
        enabled: !_busy,
        leading: Icon(icon),
        title: Text(widget.copy.document(kind)),
        subtitle: Text(hint),
        trailing: const Icon(Icons.picture_as_pdf_outlined),
        onTap: _busy ? null : () => _generate(kind),
      );

  Future<void> _generate(AssemblyDocumentKind kind) async {
    if (_busy) return;
    final copy = widget.copy;
    final assembly = widget.assembly;
    final residence = widget.residence;
    final isAttendance = kind == AssemblyDocumentKind.attendance;
    final meeting = isAttendance && assembly.secondMeeting != null
        ? await showDialog<AssemblyMeeting>(
            context: context,
            builder: (_) => _AttendanceMeetingDialog(copy: copy),
          )
        : AssemblyMeeting.first;
    if (meeting == null || !mounted || !_canOpen(residence.id)) return;

    setState(() => _busy = true);
    try {
      final directory = await ref.refresh(residenceDirectoryProvider.future);
      if (!mounted || !_canOpen(residence.id)) return;
      final president = residencePresidentMember(residence, directory);
      final bytes = await buildGeneralAssemblyPdf(
        assembly: assembly,
        residence: residence,
        directory: directory,
        copy: copy,
        kind: kind,
        attendanceMeeting: meeting,
        presidentName:
            president != null && hasAvailablePresidentProfile(president)
            ? president.name
            : null,
      );
      if (!mounted || !_canOpen(residence.id)) return;
      await _showAssemblyPreview(
        context: context,
        copy: copy,
        residence: residence,
        kind: kind,
        date: assembly.meetingDate(meeting)!,
        bytes: bytes,
        meeting: isAttendance ? meeting : null,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(copy.error)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _canOpen(String id) {
    final residence = ref.read(residenceContextProvider).value?.activeResidence;
    return residence?.id == id && residence?.canManageResidence == true;
  }
}

class AssemblyActionSection extends StatelessWidget {
  const AssemblyActionSection({
    required this.title,
    required this.actions,
    this.busy = false,
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final bool busy;

  @override
  Widget build(BuildContext context) => DarJarCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.small,
          ),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (busy) const LinearProgressIndicator(),
        for (var index = 0; index < actions.length; index++) ...[
          if (index > 0) const Divider(height: 1),
          actions[index],
        ],
      ],
    ),
  );
}

Future<void> showGeneralAssemblyMinutesPreview({
  required BuildContext context,
  required AssemblyCopy copy,
  required UserResidence residence,
  required GeneralAssembly assembly,
  required GeneralAssemblyMinutes minutes,
  required bool Function() canOpen,
}) async {
  if (!canOpen()) return;
  final bytes = await buildGeneralAssemblyPdf(
    assembly: assembly,
    residence: residence,
    directory: ResidenceMembersData.empty,
    copy: copy,
    kind: AssemblyDocumentKind.minutes,
    minutes: minutes,
  );
  if (!context.mounted || !canOpen()) return;
  await _showAssemblyPreview(
    context: context,
    copy: copy,
    residence: residence,
    kind: AssemblyDocumentKind.minutes,
    date: minutes.scheduledMeeting,
    bytes: bytes,
  );
}

Future<void> _showAssemblyPreview({
  required BuildContext context,
  required AssemblyCopy copy,
  required UserResidence residence,
  required AssemblyDocumentKind kind,
  required DateTime date,
  required Uint8List bytes,
  AssemblyMeeting? meeting,
}) {
  final datePart = date.toIso8601String().substring(0, 10);
  return showDialog<void>(
    context: context,
    builder: (_) => _DocumentPreview(
      copy: copy,
      residenceId: residence.id,
      title: [
        copy.document(kind),
        if (meeting != null) copy.meeting(meeting),
        datePart,
      ].join(' • '),
      filename: [
        'darjar-assembly',
        kind.name,
        if (meeting != null) meeting.name,
        '$datePart.pdf',
      ].join('-'),
      bytes: bytes,
    ),
  );
}

class _AttendanceMeetingDialog extends StatefulWidget {
  const _AttendanceMeetingDialog({required this.copy});

  final AssemblyCopy copy;

  @override
  State<_AttendanceMeetingDialog> createState() =>
      _AttendanceMeetingDialogState();
}

class _AttendanceMeetingDialogState extends State<_AttendanceMeetingDialog> {
  var _meeting = AssemblyMeeting.first;

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(copy.document(AssemblyDocumentKind.attendance)),
      content: DropdownButtonFormField<AssemblyMeeting>(
        initialValue: _meeting,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: copy.t('الاجتماع', 'Meeting', 'ⴰⴳⵔⴰⵡ'),
        ),
        items: [
          for (final meeting in AssemblyMeeting.values)
            DropdownMenuItem(
              value: meeting,
              child: Text(copy.meeting(meeting)),
            ),
        ],
        onChanged: (value) => setState(() => _meeting = value!),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_meeting),
          child: Text(
            copy.t('توليد ومعاينة', 'Generate and preview', 'ⵙⵙⵓⴼⵖ ⴷ ⵙⵙⴽⵏ'),
          ),
        ),
      ],
    );
  }
}

class _DocumentPreview extends ConsumerStatefulWidget {
  const _DocumentPreview({
    required this.copy,
    required this.residenceId,
    required this.title,
    required this.filename,
    required this.bytes,
  });

  final AssemblyCopy copy;
  final String residenceId;
  final String title;
  final String filename;
  final Uint8List bytes;

  @override
  ConsumerState<_DocumentPreview> createState() => _DocumentPreviewState();
}

class _DocumentPreviewState extends ConsumerState<_DocumentPreview> {
  bool _busy = false;
  bool _saved = false;
  String? _message;
  final _shareButton = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final l10n = AppLocalizations.of(context);
    final residence = ref
        .watch(residenceContextProvider)
        .value
        ?.activeResidence;
    if (residence?.id != widget.residenceId ||
        residence?.canManageResidence != true) {
      return AlertDialog(
        content: Text(copy.unavailable),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final actionStyle = FilledButton.styleFrom(
      minimumSize: const Size.square(40),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.xSmall,
      ),
      textStyle: theme.textTheme.labelMedium,
      iconSize: 18,
    );
    return Dialog.fullscreen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: theme.colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.small,
                  vertical: AppSpacing.xSmall,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FilledButton.icon(
                              onPressed: _busy || _saved
                                  ? null
                                  : () => _run(_saveToDocuments),
                              style: actionStyle,
                              icon: Icon(
                                _saved ? Icons.check : Icons.folder_outlined,
                              ),
                              label: Text(
                                _saved
                                    ? l10n.documentUploaded
                                    : copy.saveInDocuments,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xSmall),
                          Tooltip(
                            message: copy.share,
                            child: FilledButton.tonal(
                              key: _shareButton,
                              onPressed: _busy ? null : () => _run(_share),
                              style: actionStyle.copyWith(
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.zero,
                                ),
                              ),
                              child: const Icon(Icons.ios_share_rounded),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const CloseButton(),
                  ],
                ),
              ),
            ),
            const Divider(),
            if (_busy) const LinearProgressIndicator(),
            if (_message case final String message)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.small),
                child: Semantics(liveRegion: true, child: Text(message)),
              ),
            Expanded(
              child: PdfPreview(
                build: (_) => widget.bytes,
                initialPageFormat: PdfPageFormat.a4,
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                allowPrinting: false,
                allowSharing: false,
                useActions: false,
                maxPageWidth: 760,
                previewPageMargin: const EdgeInsets.fromLTRB(
                  AppSpacing.medium,
                  AppSpacing.xSmall,
                  AppSpacing.medium,
                  AppSpacing.small,
                ),
                onError: (_, _) => Center(child: Text(copy.error)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share() async {
    final box = _shareButton.currentContext?.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(widget.bytes, mimeType: 'application/pdf')],
        fileNameOverrides: [widget.filename],
        subject: widget.title,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) setState(() => _message = widget.copy.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveToDocuments() async {
    final residence = ref.read(residenceContextProvider).value?.activeResidence;
    final userId = ref.read(authRepositoryProvider).currentUser?.uid;
    if (residence?.id != widget.residenceId ||
        residence?.canManageResidence != true ||
        userId == null) {
      throw StateError('Missing document permissions');
    }
    await ref
        .read(residenceDocumentsRepositoryProvider)
        .upload(
          residenceId: widget.residenceId,
          uploadedBy: userId,
          upload: ResidenceDocumentUpload(
            title: widget.title,
            originalFileName: widget.filename,
            contentType: 'application/pdf',
            bytes: widget.bytes,
          ),
        );
    if (mounted) setState(() => _saved = true);
  }
}
