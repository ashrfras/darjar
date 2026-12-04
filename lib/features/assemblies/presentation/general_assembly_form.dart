import 'package:darjar/app/routing/app_router.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:darjar/core/widgets/darjar_card.dart';
import 'package:darjar/core/widgets/darjar_page_header.dart';
import 'package:darjar/core/widgets/darjar_sticky_save_bar.dart';
import 'package:darjar/features/assemblies/data/general_assembly_repository.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/presentation/general_assembly_copy.dart';
import 'package:darjar/features/residence/data/residence_context_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class GeneralAssemblyForm extends ConsumerStatefulWidget {
  const GeneralAssemblyForm({
    required this.residenceId,
    required this.copy,
    required this.back,
    this.assembly,
    super.key,
  });

  final String residenceId;
  final AssemblyCopy copy;
  final String back;
  final GeneralAssembly? assembly;

  @override
  ConsumerState<GeneralAssemblyForm> createState() =>
      _GeneralAssemblyFormState();
}

class _GeneralAssemblyFormState extends ConsumerState<GeneralAssemblyForm> {
  final _form = GlobalKey<FormState>();
  late final _venue = TextEditingController(text: widget.assembly?.venue);
  late final _notes = TextEditingController(text: widget.assembly?.notes);
  late final _agenda = [
    for (final item in widget.assembly?.agenda ?? [''])
      TextEditingController(text: item),
  ];
  late var _kind = widget.assembly?.kind ?? GeneralAssemblyKind.ordinary;
  late var _first = widget.assembly?.firstMeeting;
  late var _second = widget.assembly?.secondMeeting;
  bool _saving = false;

  @override
  void dispose() {
    _venue.dispose();
    _notes.dispose();
    for (final controller in _agenda) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              compact ? AppSpacing.medium : AppSpacing.xLarge,
            ),
            child: Align(
              alignment: AlignmentDirectional.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: _buildForm(context, copy),
              ),
            ),
          ),
        ),
        if (_saving) const LinearProgressIndicator(),
        DarJarStickySaveBar(
          buttonKey: const Key('save-general-assembly-button'),
          onSave: _saving ? null : _save,
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, AssemblyCopy copy) {
    final theme = Theme.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DarJarSubpageHeader(
            title: widget.assembly == null ? copy.create : copy.edit,
            fallbackLocation: widget.back,
          ),
          const SizedBox(height: AppSpacing.large),
          DarJarCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<GeneralAssemblyKind>(
                  initialValue: _kind,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: copy.t('نوع الجمع العام', 'Assembly type'),
                  ),
                  items: [
                    for (final kind in GeneralAssemblyKind.values)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(copy.kind(kind)),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _kind = value!),
                ),
                const SizedBox(height: AppSpacing.medium),
                _meetingField(AssemblyMeeting.first),
                const SizedBox(height: AppSpacing.medium),
                _meetingField(AssemblyMeeting.second),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _venue,
                  enabled: !_saving,
                  maxLength: GeneralAssembly.maxVenueLength,
                  validator: _required,
                  decoration: InputDecoration(
                    labelText: copy.venue,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _notes,
                  enabled: !_saving,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: GeneralAssembly.maxNotesLength,
                  decoration: InputDecoration(
                    labelText: copy.t(
                      'معلومات إضافية (اختياري)',
                      'Additional information (optional)',
                    ),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          DarJarCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(copy.agenda, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.medium),
                for (var i = 0; i < _agenda.length; i++) _agendaItem(i),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DarJarButton(
                    label: copy.t('إضافة بند', 'Add agenda item'),
                    icon: Icons.add,
                    variant: DarJarButtonVariant.secondary,
                    onPressed:
                        _saving ||
                            _agenda.length >= GeneralAssembly.maxAgendaItems
                        ? null
                        : () => setState(
                            () => _agenda.add(TextEditingController()),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _meetingField(AssemblyMeeting meeting) {
    final copy = widget.copy;
    final first = meeting == AssemblyMeeting.first;
    final value = first ? _first : _second;
    final label = copy.meeting(meeting);
    return FormField<DateTime>(
      validator: (_) {
        if (first && _first == null) {
          return copy.t(
            'حدد تاريخ الاجتماع الأول وساعته.',
            'Set the date and time of the first meeting.',
          );
        }
        if (!first &&
            _first != null &&
            _second != null &&
            !_second!.isAfter(_first!)) {
          return copy.t(
            'حدد موعدًا بعد الاجتماع الأول.',
            'Choose a time after the first meeting.',
          );
        }
        return null;
      },
      builder: (field) => InkWell(
        onTap: _saving ? null : () => _pickMeeting(meeting, field),
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          isEmpty: false,
          decoration: InputDecoration(
            enabled: !_saving,
            labelText: first
                ? label
                : copy.t('$label (اختياري)', '$label (optional)'),
            prefixIcon: const Icon(Icons.event_outlined),
            errorText: field.errorText,
            suffixIcon: !first && value != null
                ? IconButton(
                    tooltip: copy.t(
                      'إزالة موعد الاجتماع الثاني',
                      'Remove second meeting',
                    ),
                    onPressed: _saving
                        ? null
                        : () {
                            setState(() => _second = null);
                            field.didChange(null);
                          },
                    icon: const Icon(Icons.clear),
                  )
                : null,
          ),
          child: Text(
            value == null
                ? copy.t('اختر التاريخ والساعة', 'Choose date and time')
                : copy.dateTime(value),
          ),
        ),
      ),
    );
  }

  Widget _agendaItem(int index) {
    final copy = widget.copy;
    final controller = _agenda[index];
    return Padding(
      key: ObjectKey(controller),
      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: controller,
            enabled: !_saving,
            minLines: 1,
            maxLines: 3,
            maxLength: GeneralAssembly.maxAgendaItemLength,
            validator: _required,
            decoration: InputDecoration(
              labelText: copy.t('البند ${index + 1}', 'Item ${index + 1}'),
              counterText: '',
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: copy.t('نقل البند لأعلى', 'Move item up'),
                onPressed: _saving || index == 0
                    ? null
                    : () => _moveItem(index, index - 1),
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: copy.t('نقل البند لأسفل', 'Move item down'),
                onPressed: _saving || index == _agenda.length - 1
                    ? null
                    : () => _moveItem(index, index + 1),
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton(
                tooltip: copy.t('حذف البند', 'Remove item'),
                onPressed: _saving || _agenda.length == 1
                    ? null
                    : () {
                        setState(() => _agenda.removeAt(index));
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => controller.dispose(),
                        );
                      },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _moveItem(int from, int to) {
    setState(() => _agenda.insert(to, _agenda.removeAt(from)));
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? widget.copy.t('هذا الحقل مطلوب.', 'This field is required.')
      : null;

  Future<void> _pickMeeting(
    AssemblyMeeting meeting,
    FormFieldState<DateTime> field,
  ) async {
    final existing = meeting == AssemblyMeeting.first ? _first : _second;
    final now = DateTime.now();
    final initial =
        existing ?? _first ?? DateTime.utc(now.year, now.month, now.day, 18);
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted || !field.mounted) return;
    final value = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (meeting == AssemblyMeeting.first) {
        _first = value;
      } else {
        _second = value;
      }
    });
    field.didChange(value);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final residence = ref.read(residenceContextProvider).value?.activeResidence;
    if (residence?.canManageResidence != true ||
        residence!.id != widget.residenceId) {
      return;
    }
    final current = widget.assembly;
    setState(() => _saving = true);
    try {
      final id = await ref
          .read(generalAssemblyRepositoryProvider)
          .save(
            widget.residenceId,
            GeneralAssembly(
              id: current?.id ?? '',
              kind: _kind,
              firstMeeting: _first!,
              secondMeeting: _second,
              venue: _venue.text.trim(),
              agenda: [
                for (final controller in _agenda)
                  controller.text.trim().replaceAll(RegExp(r'\s+'), ' '),
              ],
              notes: _notes.text.trim(),
            ),
          );
      if (!mounted) return;
      final target = AppRoutes.generalAssembly(id);
      if (!context.canPop()) {
        context.go(target);
      } else if (current == null) {
        context.pushReplacement(target);
      } else {
        context.pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(widget.copy.error)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
