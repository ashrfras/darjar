import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:darjar/features/assemblies/domain/general_assembly.dart';
import 'package:darjar/features/account/data/account_onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class GeneralAssemblyRepository {
  Stream<List<GeneralAssembly>> watchAll(String residenceId);
  Stream<GeneralAssembly?> watchOne(String residenceId, String id);
  Future<String> save(String residenceId, GeneralAssembly assembly);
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
    );
  }
}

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
