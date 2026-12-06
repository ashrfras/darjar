import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';

enum GeneralAssemblyKind { ordinary, extraordinary }

enum AssemblyMeeting { first, second }

class GeneralAssembly {
  GeneralAssembly({
    this.id = '',
    required this.kind,
    required this.firstMeeting,
    this.secondMeeting,
    required this.venue,
    required List<String> agenda,
    this.notes = '',
    this.minutes,
  }) : agenda = List.unmodifiable(agenda);

  static const maxAgendaItems = 20;
  static const maxAgendaItemLength = 140;
  static const maxVenueLength = 160;
  static const maxNotesLength = 1000;

  final String id;
  final GeneralAssemblyKind kind;

  // UTC encodes wall-clock components so a printed meeting time is the same
  // on every device. These values represent local times at the residence.
  final DateTime firstMeeting;
  final DateTime? secondMeeting;
  final String venue;
  final List<String> agenda;
  final String notes;
  final GeneralAssemblyMinutes? minutes;

  DateTime? meetingDate(AssemblyMeeting meeting) => switch (meeting) {
    AssemblyMeeting.first => firstMeeting,
    AssemblyMeeting.second => secondMeeting,
  };
}
