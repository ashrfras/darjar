import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/assemblies/domain/general_assembly_minutes.dart';
import 'package:flutter/foundation.dart';
import 'package:darjar/features/account/data/account_onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AssemblyMinutesSaveFailure implements Exception { changed, invalid }

abstract interface class GeneralAssemblyRepository {
  Stream<List<GeneralAssembly>> watchAll(String residenceId);
  Stream<GeneralAssembly?> watchOne(String residenceId, String id);
  Future<String> save(String residenceId, GeneralAssembly assembly);
  Future<void> delete(String residenceId, String id);
  Future<void> saveMinutes(
    String residenceId,
    GeneralAssembly assembly,
    GeneralAssemblyMinutes minutes,
  );
}

class FirestoreGeneralAssemblyRepository implements GeneralAssemblyRepository {
  FirestoreGeneralAssemblyRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String residenceId) =>
      _firestore
          .collection('residences')
          .doc(residenceId)
          .collection('generalAssemblies');

  @override
  Stream<List<GeneralAssembly>> watchAll(String residenceId) =>
      _collection(residenceId)
          .orderBy('firstMeeting')
          .snapshots()
          .map((snapshot) => snapshot.docs.map(_assemblyFromDocument).toList());

  @override
  Stream<GeneralAssembly?> watchOne(String residenceId, String id) =>
      _collection(residenceId)
          .doc(id)
          .snapshots()
          .map(
            (document) =>
                document.exists ? _assemblyFromDocument(document) : null,
          );

  @override
  Future<String> save(String residenceId, GeneralAssembly assembly) async {
    final collection = _collection(residenceId);
    final data = {
      'kind': assembly.kind.name,
      'firstMeeting': Timestamp.fromDate(assembly.firstMeeting),
      'secondMeeting': assembly.secondMeeting == null
          ? null
          : Timestamp.fromDate(assembly.secondMeeting!),
      'venue': assembly.venue,
      'agenda': assembly.agenda,
      'notes': assembly.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (assembly.id.isEmpty) {
      final document = await collection.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return document.id;
    }
    await collection.doc(assembly.id).update(data);
    return assembly.id;
  }

  @override
  Future<void> delete(String residenceId, String id) =>
      _collection(residenceId).doc(id).delete();

  @override
  Future<void> saveMinutes(
    String residenceId,
    GeneralAssembly assembly,
    GeneralAssemblyMinutes minutes,
  ) async {
    if (!minutes.isValid(now: DateTime.now()) ||
        minutes.kind != assembly.kind ||
        minutes.venue != assembly.venue ||
        minutes.scheduledMeeting != assembly.meetingDate(minutes.meeting) ||
        !listEquals(
          minutes.deliberations.map((item) => item.title).toList(),
          assembly.agenda,
        )) {
      throw AssemblyMinutesSaveFailure.invalid;
    }
    final reference = _collection(residenceId).doc(assembly.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw AssemblyMinutesSaveFailure.changed;
      final current = _assemblyFromDocument(snapshot);
      if (current.kind != assembly.kind ||
          current.venue != assembly.venue ||
          current.firstMeeting != assembly.firstMeeting ||
          current.secondMeeting != assembly.secondMeeting ||
          !listEquals(current.agenda, assembly.agenda) ||
          minutes.revision != (current.minutes?.revision ?? 0) + 1) {
        throw AssemblyMinutesSaveFailure.changed;
      }
      transaction.update(reference, {
        'minutes': _minutesData(minutes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  GeneralAssembly _assemblyFromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    return GeneralAssembly(
      id: document.id,
      kind: GeneralAssemblyKind.values.byName(data['kind'] as String),
      firstMeeting: (data['firstMeeting'] as Timestamp).toDate().toUtc(),
      secondMeeting: (data['secondMeeting'] as Timestamp?)?.toDate().toUtc(),
      venue: data['venue'] as String,
      agenda: List<String>.from(data['agenda'] as List),
      notes: data['notes'] as String,
      minutes: switch (data['minutes']) {
        final Map<String, dynamic> minutes => _readMinutes(minutes),
        _ => null,
      },
    );
  }
}

Map<String, Object?> _minutesData(GeneralAssemblyMinutes minutes) => {
  'revision': minutes.revision,
  'status': minutes.status.name,
  'kind': minutes.kind.name,
  'meeting': minutes.meeting.name,
  'scheduledMeeting': Timestamp.fromDate(minutes.scheduledMeeting),
  'venue': minutes.venue,
  'confirmedHeld': minutes.confirmedHeld,
  'openingMinute': minutes.openingMinute,
  'totalOwners': minutes.totalOwners,
  'attendance': minutes.attendance,
  'quorum': minutes.quorum?.name,
  'chair': minutes.chair,
  'secretary': minutes.secretary,
  'deliberations': [
    for (final item in minutes.deliberations)
      {
        'title': item.title,
        'summary': item.summary,
        'method': item.method?.name,
        'outcome': item.outcome?.name,
        'forVotes': item.forVotes,
        'againstVotes': item.againstVotes,
        'abstentions': item.abstentions,
      },
  ],
  'closingMinute': minutes.closingMinute,
  'writtenAt': minutes.writtenAt,
  'writtenOn': Timestamp.fromDate(minutes.writtenOn),
  'remarks': minutes.remarks,
};

GeneralAssemblyMinutes _readMinutes(Map<String, dynamic> data) =>
    GeneralAssemblyMinutes(
      revision: data['revision'] as int,
      status: AssemblyMinutesStatus.values.byName(data['status'] as String),
      kind: GeneralAssemblyKind.values.byName(data['kind'] as String),
      meeting: AssemblyMeeting.values.byName(data['meeting'] as String),
      scheduledMeeting: (data['scheduledMeeting'] as Timestamp)
          .toDate()
          .toUtc(),
      venue: data['venue'] as String,
      confirmedHeld: data['confirmedHeld'] as bool,
      openingMinute: data['openingMinute'] as int,
      totalOwners: data['totalOwners'] as int?,
      attendance: data['attendance'] as int?,
      quorum: _readEnum(AssemblyQuorum.values, data['quorum']),
      chair: data['chair'] as String,
      secretary: data['secretary'] as String,
      deliberations: [
        for (final item in (data['deliberations'] as List).cast<Map>())
          AssemblyDeliberation(
            title: item['title'] as String,
            summary: item['summary'] as String,
            method: _readEnum(AssemblyVotingMethod.values, item['method']),
            outcome: _readEnum(AssemblyOutcome.values, item['outcome']),
            forVotes: item['forVotes'] as int?,
            againstVotes: item['againstVotes'] as int?,
            abstentions: item['abstentions'] as int?,
          ),
      ],
      closingMinute: data['closingMinute'] as int?,
      writtenAt: data['writtenAt'] as String,
      writtenOn: (data['writtenOn'] as Timestamp).toDate().toUtc(),
      remarks: data['remarks'] as String,
    );

T? _readEnum<T extends Enum>(List<T> values, Object? name) =>
    name == null ? null : values.byName(name as String);

final generalAssemblyRepositoryProvider = Provider<GeneralAssemblyRepository>(
  (ref) =>
      FirestoreGeneralAssemblyRepository(ref.watch(firebaseFirestoreProvider)),
);

final generalAssembliesProvider = StreamProvider.autoDispose
    .family<List<GeneralAssembly>, String>((ref, residenceId) {
      return ref.watch(generalAssemblyRepositoryProvider).watchAll(residenceId);
    });

final generalAssemblyProvider = StreamProvider.autoDispose
    .family<GeneralAssembly?, ({String residenceId, String id})>((ref, key) {
      return ref
          .watch(generalAssemblyRepositoryProvider)
          .watchOne(key.residenceId, key.id);
    });
