import 'package:darjar/features/assemblies/domain/general_assembly.dart';

enum AssemblyMinutesStatus { draft, completed }

enum AssemblyQuorum { met, notMet }

enum AssemblyVotingMethod { unanimous, detailed, none }

enum AssemblyOutcome { approved, rejected, deferred, discussed }

class AssemblyDeliberation {
  const AssemblyDeliberation({
    required this.title,
    this.summary = '',
    this.method,
    this.outcome,
    this.forVotes,
    this.againstVotes,
    this.abstentions,
  });

  static const maxSummaryLength = 6000;

  final String title;
  final String summary;
  final AssemblyVotingMethod? method;
  final AssemblyOutcome? outcome;
  final int? forVotes;
  final int? againstVotes;
  final int? abstentions;

  static List<AssemblyOutcome> outcomesFor(AssemblyVotingMethod? method) =>
      switch (method) {
        null => const [],
        AssemblyVotingMethod.none => const [
          AssemblyOutcome.deferred,
          AssemblyOutcome.discussed,
        ],
        AssemblyVotingMethod.unanimous ||
        AssemblyVotingMethod.detailed => const [
          AssemblyOutcome.approved,
          AssemblyOutcome.rejected,
          AssemblyOutcome.deferred,
        ],
      };

  int get voteTotal =>
      (forVotes ?? 0) + (againstVotes ?? 0) + (abstentions ?? 0);

  bool isValid({required bool complete, required int? attendance}) {
    if (summary.length > maxSummaryLength ||
        (outcome != null && !outcomesFor(method).contains(outcome))) {
      return false;
    }
    if (complete &&
        (summary.trim().isEmpty || method == null || outcome == null)) {
      return false;
    }
    final votes = [forVotes, againstVotes, abstentions];
    if (method != AssemblyVotingMethod.detailed) {
      return votes.every((count) => count == null);
    }
    return votes.every(
          (count) => count == null ? !complete : isAssemblyCount(count),
        ) &&
        (attendance == null || voteTotal <= attendance);
  }
}

const maxAssemblyCount = 999999;
bool isAssemblyCount(int count) => count >= 0 && count <= maxAssemblyCount;

DateTime assemblyWallClock(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day, value.hour, value.minute);

DateTime assemblyDate(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

class GeneralAssemblyMinutes {
  GeneralAssemblyMinutes({
    required this.revision,
    AssemblyMinutesStatus? status,
    required this.kind,
    required this.meeting,
    required this.scheduledMeeting,
    required this.venue,
    required this.confirmedHeld,
    required this.openingMinute,
    required this.totalOwners,
    required this.attendance,
    required this.quorum,
    required this.chair,
    required this.secretary,
    required List<AssemblyDeliberation> deliberations,
    required this.closingMinute,
    required this.writtenAt,
    required this.writtenOn,
    required this.remarks,
  }) : deliberations = List.unmodifiable(deliberations) {
    _status = status ?? statusForSave(DateTime.now());
  }

  static const maxNameLength = 120;
  static const maxRemarksLength = 3000;

  final int revision;
  late final AssemblyMinutesStatus _status;
  final GeneralAssemblyKind kind;
  final AssemblyMeeting meeting;
  final DateTime scheduledMeeting;
  final String venue;
  final bool confirmedHeld;
  final int openingMinute;
  final int? totalOwners;
  final int? attendance;
  final AssemblyQuorum? quorum;
  final String chair;
  final String secretary;
  final List<AssemblyDeliberation> deliberations;
  final int? closingMinute;
  final String writtenAt;
  final DateTime writtenOn;
  final String remarks;

  AssemblyMinutesStatus get status => _status;
  bool get isCompleted => status == AssemblyMinutesStatus.completed;

  DateTime get openedOn =>
      assemblyDate(scheduledMeeting).add(Duration(minutes: openingMinute));

  DateTime? get closedOn {
    final minute = closingMinute;
    if (minute == null) return null;
    return assemblyDate(
      scheduledMeeting,
    ).add(Duration(minutes: minute + (minute < openingMinute ? 1440 : 0)));
  }

  AssemblyMinutesStatus statusForSave(DateTime now) =>
      _isValid(complete: true, now: now)
      ? AssemblyMinutesStatus.completed
      : AssemblyMinutesStatus.draft;

  bool isValid({DateTime? now}) => _isValid(complete: isCompleted, now: now);

  bool _isValid({required bool complete, DateTime? now}) {
    final closing = closingMinute;
    if (openingMinute < 0 ||
        openingMinute >= 1440 ||
        (closing != null && (closing < 0 || closing >= 1440)) ||
        (totalOwners != null && !isAssemblyCount(totalOwners!)) ||
        (attendance != null && !isAssemblyCount(attendance!)) ||
        (totalOwners != null &&
            attendance != null &&
            attendance! > totalOwners!) ||
        chair.length > maxNameLength ||
        secretary.length > maxNameLength ||
        writtenAt.length > GeneralAssembly.maxVenueLength ||
        remarks.length > maxRemarksLength ||
        deliberations.isEmpty ||
        deliberations.length > GeneralAssembly.maxAgendaItems ||
        !deliberations.every(
          (item) => item.isValid(complete: complete, attendance: attendance),
        )) {
      return false;
    }

    return !complete ||
        (confirmedHeld &&
            totalOwners != null &&
            totalOwners! > 0 &&
            attendance != null &&
            quorum != null &&
            chair.trim().isNotEmpty &&
            secretary.trim().isNotEmpty &&
            writtenAt.trim().isNotEmpty &&
            closedOn != null &&
            !writtenOn.isBefore(assemblyDate(closedOn!)) &&
            (now == null ||
                (!closedOn!.isAfter(assemblyWallClock(now)) &&
                    !writtenOn.isAfter(assemblyDate(now)))));
  }
}
