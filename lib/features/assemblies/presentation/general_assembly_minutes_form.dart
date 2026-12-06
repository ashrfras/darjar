import 'dart:collection';

import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/utils/darjar_date_format.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_documents.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:darjar/features/residence/data/residence_members_repository.dart';
import 'package:darjar/features/residence/presentation/moroccan_cities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeneralAssemblyMinutesForm extends ConsumerStatefulWidget {
  const GeneralAssemblyMinutesForm({
    required this.residence,
    required this.assembly,
    required this.copy,
    required this.back,
    super.key,
  });

  final UserResidence residence;
  final GeneralAssembly assembly;
  final AssemblyCopy copy;
  final String back;

  @override
  ConsumerState<GeneralAssemblyMinutesForm> createState() =>
      _GeneralAssemblyMinutesFormState();
}

class _GeneralAssemblyMinutesFormState
    extends ConsumerState<GeneralAssemblyMinutesForm> {
  final _form = GlobalKey<FormState>();
  late final _assembly = widget.assembly;
  late final _initial = _assembly.minutes;
  late int _revision;

  late var _meeting =
      _assembly.meetingDate(_initial?.meeting ?? AssemblyMeeting.first) == null
      ? AssemblyMeeting.first
      : _initial?.meeting ?? AssemblyMeeting.first;
  DateTime get _scheduled => _assembly.meetingDate(_meeting)!;
  late var _confirmed =
      _initial?.confirmedHeld == true &&
      _initial?.scheduledMeeting == _scheduled;
  late var _opening = _initial?.scheduledMeeting == _scheduled
      ? _initial!.openingMinute
      : _scheduled.hour * 60 + _scheduled.minute;
  late int? _closing = _initial?.closingMinute;
  late var _writtenOn = _initial?.writtenOn ?? assemblyDate(DateTime.now());
  late var _quorum = _initial?.quorum;
  late final _owners = TextEditingController(
    text: _initial?.totalOwners?.toString(),
  );
  late final _attendance = TextEditingController(
    text: _initial?.attendance?.toString(),
  );
  late final _chair = TextEditingController(text: _initial?.chair);
  late final _secretary = TextEditingController(text: _initial?.secretary);
  late final _writtenAt = TextEditingController(
    text:
        _initial?.writtenAt ??
        moroccanCityNameForLocale(widget.residence.city, copy.locale),
  );
  late final _remarks = TextEditingController(text: _initial?.remarks);
  late final _items = _deliberationFields();

  bool _busy = false;
  bool _completing = false;
  AssemblyCopy get copy => widget.copy;

  @override
  void initState() {
    super.initState();
    // Capture this revision before the watched assembly can refresh.
    _revision = _initial?.revision ?? 0;
  }

  List<_DeliberationFields> _deliberationFields() {
    final saved = <String, Queue<AssemblyDeliberation>>{};
    for (final item in _initial?.deliberations ?? <AssemblyDeliberation>[]) {
      saved.putIfAbsent(item.title, Queue.new).add(item);
    }
    return [
      for (final title in _assembly.agenda)
        _DeliberationFields(
          saved[title]?.isNotEmpty == true
              ? saved[title]!.removeFirst()
              : AssemblyDeliberation(title: title),
        ),
    ];
  }

  @override
  void dispose() {
    for (final controller in [
      _owners,
      _attendance,
      _chair,
      _secretary,
      _writtenAt,
      _remarks,
    ]) {
      controller.dispose();
    }
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(residenceDirectoryProvider).value?.members ?? [];
    final compact = MediaQuery.sizeOf(context).width < 600;
    return PopScope(
      canPop: !_busy,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(
          compact ? AppSpacing.medium : AppSpacing.xLarge,
        ),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DarJarSubpageHeader(
                    title: copy.prepareMinutes,
                    fallbackLocation: widget.back,
                    onBack: _busy ? () {} : null,
                  ),
                  const SizedBox(height: AppSpacing.large),
                  _section(copy.meetingAttendance, [
                    if (_assembly.secondMeeting != null)
                      _dropdown(
                        copy.heldMeeting,
                        AssemblyMeeting.values,
                        _meeting,
                        (value) =>
                            '${copy.meeting(value)} • ${copy.dateTime(_assembly.meetingDate(value)!)}',
                        (value) {
                          if (value == null || value == _meeting) return;
                          setState(() {
                            _meeting = value;
                            _opening = _scheduled.hour * 60 + _scheduled.minute;
                            _confirmed = false;
                          });
                        },
                      ),
                    _timeField(
                      label: copy.openingTime,
                      minute: _opening,
                      scheduledMinute: _scheduled.hour * 60 + _scheduled.minute,
                      onChanged: (value) => _opening = value,
                    ),
                    _countField(copy.ownersTotal, _owners, minForCompletion: 1),
                    _countField(
                      copy.attendanceTotal,
                      _attendance,
                      attendance: true,
                    ),
                    _dropdown(
                      copy.quorum,
                      AssemblyQuorum.values,
                      _quorum,
                      copy.quorumValue,
                      (value) => setState(() => _quorum = value),
                    ),
                    FormField<bool>(
                      validator: (_) => _completing && !_confirmed
                          ? copy.requiredField
                          : null,
                      builder: (field) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _confirmed,
                        title: Text(copy.confirmHeld),
                        subtitle: field.errorText == null
                            ? null
                            : Text(
                                field.errorText!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                        onChanged: _busy
                            ? null
                            : (value) {
                                field.didChange(value);
                                setState(() => _confirmed = value!);
                              },
                      ),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.large),
                  _section(copy.officers, [
                    _personField(copy.chair, _chair, members),
                    _personField(copy.secretary, _secretary, members),
                  ]),
                  const SizedBox(height: AppSpacing.large),
                  Text(
                    copy.deliberations,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final item in _items) ...[
                    const SizedBox(height: AppSpacing.medium),
                    _deliberationCard(item),
                  ],
                  const SizedBox(height: AppSpacing.large),
                  _section(copy.closing, [
                    _timeField(
                      label: copy.closingTime,
                      minute: _closing,
                      scheduledMinute: _opening,
                      onChanged: (value) => _closing = value,
                      closing: true,
                    ),
                    _textField(
                      copy.writtenAt,
                      _writtenAt,
                      GeneralAssembly.maxVenueLength,
                    ),
                    _dateField(),
                    _textField(
                      copy.remarks,
                      _remarks,
                      GeneralAssemblyMinutes.maxRemarksLength,
                      multiline: true,
                      required: false,
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.large),
                  if (_busy) const LinearProgressIndicator(),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.small,
                    runSpacing: AppSpacing.small,
                    children: [
                      DarJarButton(
                        label: copy.saveDraft,
                        icon: Icons.save_outlined,
                        expanded: compact,
                        variant: DarJarButtonVariant.secondary,
                        onPressed: _busy ? null : () => _save(complete: false),
                      ),
                      DarJarButton(
                        label: copy.saveAndPreview,
                        icon: Icons.picture_as_pdf_outlined,
                        expanded: compact,
                        onPressed: _busy ? null : () => _save(complete: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> fields) => DarJarCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        for (final field in fields) ...[
          const SizedBox(height: AppSpacing.medium),
          field,
        ],
      ],
    ),
  );

  Widget _deliberationCard(_DeliberationFields item) => _section(item.title, [
    _textField(
      copy.summary,
      item.summary,
      AssemblyDeliberation.maxSummaryLength,
      multiline: true,
    ),
    _dropdown(
      copy.votingMethod,
      AssemblyVotingMethod.values,
      item.method,
      copy.method,
      (value) => setState(() => item.changeMethod(value)),
    ),
    if (item.method == AssemblyVotingMethod.detailed) ...[
      _countField(copy.forVotes, item.forVotes),
      _countField(copy.againstVotes, item.againstVotes),
      _countField(
        copy.abstentions,
        item.abstentions,
        votes: [item.forVotes, item.againstVotes, item.abstentions],
      ),
    ],
    if (item.method != null)
      _dropdown(
        copy.outcome,
        AssemblyDeliberation.outcomesFor(item.method),
        item.outcome,
        copy.outcomeValue,
        (value) => setState(() => item.outcome = value),
        key: ValueKey(item.method),
      ),
  ]);

  Widget _dropdown<T>(
    String label,
    List<T> values,
    T? selected,
    String Function(T) display,
    ValueChanged<T?> onChanged, {
    Key? key,
  }) => DropdownButtonFormField<T>(
    key: key,
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final value in values)
        DropdownMenuItem(
          value: value,
          child: Text(display(value), overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: _busy ? null : onChanged,
    validator: (value) =>
        value == null && _completing ? copy.requiredField : null,
  );

  Widget _textField(
    String label,
    TextEditingController controller,
    int maxLength, {
    bool multiline = false,
    bool required = true,
    Widget? suffix,
  }) => TextFormField(
    controller: controller,
    enabled: !_busy,
    maxLength: maxLength,
    minLines: multiline ? 3 : 1,
    maxLines: multiline ? 7 : 1,
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: multiline,
      counterText: multiline ? null : '',
      suffixIcon: suffix,
    ),
    validator: (value) => required && _completing && value!.trim().isEmpty
        ? copy.requiredField
        : null,
  );

  Widget _personField(
    String label,
    TextEditingController controller,
    List<ResidenceMember> members,
  ) {
    final names = {
      for (final member in members)
        if (member.name.trim().isNotEmpty &&
            member.name.trim().length <= GeneralAssemblyMinutes.maxNameLength)
          member.name.trim(),
    }.toList()..sort();
    return _textField(
      label,
      controller,
      GeneralAssemblyMinutes.maxNameLength,
      suffix: names.isEmpty
          ? null
          : PopupMenuButton<String>(
              enabled: !_busy,
              tooltip: copy.chooseResident,
              icon: const Icon(Icons.person_search_outlined),
              onSelected: (name) => controller.text = name,
              itemBuilder: (_) => [
                for (final name in names)
                  PopupMenuItem(value: name, child: Text(name)),
              ],
            ),
    );
  }

  Widget _countField(
    String label,
    TextEditingController controller, {
    bool attendance = false,
    int minForCompletion = 0,
    List<TextEditingController>? votes,
  }) => TextFormField(
    controller: controller,
    enabled: !_busy,
    maxLength: 6,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (value) {
      final count = _readCount(value!);
      if (value.trim().isEmpty) {
        if (_completing) return copy.requiredField;
      } else if (count == null ||
          !isAssemblyCount(count) ||
          (_completing && count < minForCompletion)) {
        return copy.invalidNumber;
      }
      final owners = _readCount(_owners.text);
      if (attendance && count != null && owners != null && count > owners) {
        return copy.attendanceExceeded;
      }
      final present = _readCount(_attendance.text);
      if (votes != null &&
          present != null &&
          votes.fold<int>(
                0,
                (sum, entry) => sum + (_readCount(entry.text) ?? 0),
              ) >
              present) {
        return copy.votesExceeded;
      }
      return null;
    },
  );

  Widget _timeField({
    required String label,
    required int? minute,
    required int scheduledMinute,
    required ValueChanged<int> onChanged,
    bool closing = false,
  }) => _pickerField(
    label: label,
    icon: Icons.schedule_outlined,
    text: minute == null
        ? copy.chooseTime
        : '${_timeOfDay(minute).format(context)}'
              '${closing && minute < _opening ? ' • ${copy.nextDay}' : ''}',
    validator: () {
      if (!closing || !_completing) return null;
      if (_closing == null) return copy.requiredField;
      final days = _closing! < _opening ? 1 : 0;
      final end = assemblyDate(
        _scheduled,
      ).add(Duration(days: days, minutes: _closing!));
      return end.isAfter(assemblyWallClock(DateTime.now()))
          ? copy.meetingInFuture
          : null;
    },
    onTap: () async {
      final result = await showTimePicker(
        context: context,
        initialTime: _timeOfDay(minute ?? scheduledMinute),
      );
      if (result == null || !mounted) return;
      setState(() => onChanged(result.hour * 60 + result.minute));
    },
  );

  Widget _dateField() => _pickerField(
    label: copy.writtenOn,
    icon: Icons.event_outlined,
    text: DarJarDateFormat.yMMMd(_writtenOn, copy.locale),
    validator: () {
      if (!_completing || _closing == null) return null;
      final day = assemblyDate(
        _scheduled,
      ).add(Duration(days: _closing! < _opening ? 1 : 0));
      return _writtenOn.isBefore(day) ||
              _writtenOn.isAfter(assemblyDate(DateTime.now()))
          ? copy.invalidIssueDate
          : null;
    },
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime(
          _writtenOn.year,
          _writtenOn.month,
          _writtenOn.day,
        ),
        firstDate: DateTime(1900),
        lastDate: DateTime(2200, 12, 31),
      );
      if (picked != null && mounted) {
        setState(() => _writtenOn = assemblyDate(picked));
      }
    },
  );

  Widget _pickerField({
    required String label,
    required IconData icon,
    required String text,
    required String? Function() validator,
    required VoidCallback onTap,
  }) => FormField<void>(
    validator: (_) => validator(),
    builder: (field) => InkWell(
      onTap: _busy ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          enabled: !_busy,
          prefixIcon: Icon(icon),
          errorText: field.errorText,
        ),
        child: Text(text),
      ),
    ),
  );

  bool get _canManage {
    final residence = ref.read(residenceContextProvider).value?.activeResidence;
    return residence?.id == widget.residence.id &&
        residence?.canManageResidence == true;
  }

  Future<void> _save({required bool complete}) async {
    if (_busy || !_canManage) return;
    _completing = complete;
    final errors = _form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      final first = errors.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (first.mounted) {
          Scrollable.ensureVisible(
            first.context,
            alignment: 0.12,
            duration: const Duration(milliseconds: 250),
          );
        }
      });
      return;
    }

    final minutes = GeneralAssemblyMinutes(
      revision: _revision + 1,
      status: complete
          ? AssemblyMinutesStatus.completed
          : AssemblyMinutesStatus.draft,
      kind: _assembly.kind,
      meeting: _meeting,
      scheduledMeeting: _scheduled,
      venue: _assembly.venue,
      confirmedHeld: _confirmed,
      openingMinute: _opening,
      totalOwners: _readCount(_owners.text),
      attendance: _readCount(_attendance.text),
      quorum: _quorum,
      chair: _chair.text.trim(),
      secretary: _secretary.text.trim(),
      deliberations: [for (final item in _items) item.value],
      closingMinute: _closing,
      writtenAt: _writtenAt.text.trim(),
      writtenOn: _writtenOn,
      remarks: _remarks.text.trim(),
    );

    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref
          .read(generalAssemblyRepositoryProvider)
          .saveMinutes(widget.residence.id, _assembly, minutes);
      _revision = minutes.revision;
      if (!mounted || !_canManage) return;
      if (complete) {
        await showGeneralAssemblyMinutesPreview(
          context: context,
          copy: copy,
          residence: widget.residence,
          assembly: _assembly,
          minutes: minutes,
          canOpen: () => mounted && _canManage,
        );
      } else {
        _message(copy.draftSaved);
      }
    } on AssemblyMinutesSaveFailure catch (failure) {
      _message(
        failure == AssemblyMinutesSaveFailure.changed
            ? copy.minutesChanged
            : copy.error,
      );
    } catch (_) {
      _message(copy.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }
}

TimeOfDay _timeOfDay(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

int? _readCount(String value) {
  const digits = '٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹';
  final normalized = value.trim().replaceAllMapped(
    RegExp('[$digits]'),
    (match) => (digits.indexOf(match[0]!) % 10).toString(),
  );
  return RegExp(r'^\d+$').hasMatch(normalized)
      ? int.tryParse(normalized)
      : null;
}

class _DeliberationFields {
  _DeliberationFields(AssemblyDeliberation item)
    : title = item.title,
      method = item.method,
      outcome = item.outcome,
      summary = TextEditingController(text: item.summary),
      forVotes = TextEditingController(text: item.forVotes?.toString()),
      againstVotes = TextEditingController(text: item.againstVotes?.toString()),
      abstentions = TextEditingController(text: item.abstentions?.toString());

  final String title;
  AssemblyVotingMethod? method;
  AssemblyOutcome? outcome;
  final TextEditingController summary;
  final TextEditingController forVotes;
  final TextEditingController againstVotes;
  final TextEditingController abstentions;

  void changeMethod(AssemblyVotingMethod? value) {
    method = value;
    if (!AssemblyDeliberation.outcomesFor(value).contains(outcome)) {
      outcome = null;
    }
  }

  AssemblyDeliberation get value {
    final detailed = method == AssemblyVotingMethod.detailed;
    return AssemblyDeliberation(
      title: title,
      summary: summary.text.trim(),
      method: method,
      outcome: outcome,
      forVotes: detailed ? _readCount(forVotes.text) : null,
      againstVotes: detailed ? _readCount(againstVotes.text) : null,
      abstentions: detailed ? _readCount(abstentions.text) : null,
    );
  }

  void dispose() {
    for (final controller in [summary, forVotes, againstVotes, abstentions]) {
      controller.dispose();
    }
  }
}
