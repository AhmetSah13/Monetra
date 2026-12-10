import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database.dart';
import 'backup_codec.dart';

/// Set with `--dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2`.
const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
const _authPort = 9099;
const _firestorePort = 8085;
const _timeout = Duration(seconds: 20);

/// Firestore documents are limited to 1 MiB; a character is at most 3 bytes.
const _chunkLength = 200000;

/// Optional manual backup. Nothing here runs until the user opens the backup
/// screen, and the app does not depend on it.
class FirebaseBackup {
  FirebaseBackup(this._db, this.codec);
  final AppDatabase _db;
  final BackupCodec codec;

  /// A constant, so release builds drop the code behind it. The only known
  /// configuration is the local emulator, which a release must never reach.
  static const isConfigured = !kReleaseMode && _emulatorHost != '';

  Future<void>? _connecting;
  Future<void> connect() => _connecting ??= _connect();

  Future<void> _connect() async {
    if (!isConfigured) throw StateError('No Firebase configuration');
    // Emulator-only project; these are placeholders, not credentials.
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'demo-key',
        appId: '1:1:android:1',
        messagingSenderId: '1',
        projectId: 'demo-monetra',
      ),
    );
    await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, _authPort);
    // No offline cache: a backup either reaches the server or fails.
    FirebaseFirestore.instance
      ..settings = const Settings(persistenceEnabled: false)
      ..useFirestoreEmulator(_emulatorHost, _firestorePort);
  }

  Stream<String?> get email =>
      FirebaseAuth.instance.authStateChanges().map((u) => u?.email);

  Future<void> signIn(String email, String password, {required bool create}) {
    final auth = FirebaseAuth.instance;
    final request = create
        ? auth.createUserWithEmailAndPassword(email: email, password: password)
        : auth.signInWithEmailAndPassword(email: email, password: password);
    return request.timeout(_timeout);
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  DocumentReference<Map<String, dynamic>> get _latest => FirebaseFirestore
      .instance
      .doc('users/${FirebaseAuth.instance.currentUser!.uid}/backups/latest');

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _chunks() async =>
      (await _latest
              .collection('chunks')
              .get(const GetOptions(source: Source.server))
              .timeout(_timeout))
          .docs;

  /// Replaces the previous backup in one atomic batch.
  Future<void> backUp() async {
    final json = await codec.export();
    final old = await _chunks();
    final count = (json.length / _chunkLength).ceil();
    final batch = FirebaseFirestore.instance.batch()
      ..set(_latest, {
        'createdAt': FieldValue.serverTimestamp(),
        'format': BackupCodec.formatVersion,
        'schema': _db.schemaVersion,
        'length': json.length,
        'chunks': count,
      });
    for (var i = 0; i < count; i++) {
      final end = math.min((i + 1) * _chunkLength, json.length);
      batch.set(_latest.collection('chunks').doc('$i'), {
        'data': json.substring(i * _chunkLength, end),
      });
    }
    for (final doc in old) {
      if (int.parse(doc.id) >= count) batch.delete(doc.reference);
    }
    await batch.commit().timeout(_timeout);
  }

  /// Downloads and validates; null when this account has no backup. Local data
  /// is not touched until [BackupCodec.restore] is called.
  Future<(DateTime, BackupData)?> fetch() async {
    final header = await _latest
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    final data = header.data();
    if (data == null) return null;
    final chunks = {for (final d in await _chunks()) d.id: d.data()['data']};
    final DateTime createdAt;
    final String json;
    try {
      createdAt = (data['createdAt'] as Timestamp).toDate();
      json = [
        for (var i = 0; i < (data['chunks'] as int); i++)
          chunks['$i'] as String,
      ].join();
    } on TypeError catch (e) {
      throw BackupInvalid('$e');
    }
    if (json.length != data['length']) throw const BackupInvalid('length');
    return (createdAt, await codec.parse(json));
  }
}
