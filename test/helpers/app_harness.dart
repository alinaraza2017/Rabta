import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/app.dart';
import 'package:rabta/core/dev/demo_seeder.dart';
import 'package:rabta/core/services/ai/fake_ai_client.dart';
import 'package:rabta/core/services/clock.dart';
import 'package:rabta/core/services/connectivity.dart';
import 'package:rabta/core/services/external_launcher.dart';
import 'package:rabta/core/services/file_storage.dart';
import 'package:rabta/core/services/firebase_providers.dart';
import 'package:rabta/features/auth/domain/user_profile.dart';
import 'package:rabta/features/messaging/presentation/ai_providers.dart';
import 'package:rabta/features/plans/domain/plan.dart';

import 'fakes.dart';

class FakeStorage implements FileStorage {
  final Map<String, Uint8List> files = {};

  @override
  Future<void> upload(String path, Uint8List bytes, String type) async =>
      files[path] = bytes;
  @override
  Future<Uri> downloadUrl(String path) async =>
      Uri.parse('https://files.example/$path');
  @override
  Future<void> delete(String path) async => files.remove(path);
}

/// The complete app (router, providers, use cases, repositories) running on
/// in-memory Firebase fakes.
class AppHarness {
  AppHarness({bool signedIn = true})
    : auth = MockFirebaseAuth(
        signedIn: signedIn,
        mockUser: MockUser(uid: uid, email: 'me@rabta.pk'),
      );

  static const uid = 'u1';

  final db = FakeFirebaseFirestore();
  final MockFirebaseAuth auth;
  final ai = FakeAiClient();
  final launcher = FakeLauncher();
  final connectivity = FakeConnectivity();
  final storage = FakeStorage();

  /// Added by tests that need to replace one more provider.
  final extraOverrides = <Override>[];

  Future<void> saveProfile({PlanId plan = PlanId.free}) => db
      .doc('users/$uid')
      .set(
        UserProfile(
          uid: uid,
          email: 'me@rabta.pk',
          name: 'Ayesha Malik',
          organisation: 'GDG Lahore',
          plan: plan,
        ).toJson(),
      );

  Future<void> seed() => DemoSeeder(db, uid, () => testNow).seed();

  List<Override> get _overrides => [
    firestoreProvider.overrideWithValue(db),
    firebaseAuthProvider.overrideWithValue(auth),
    aiClientProvider.overrideWithValue(ai),
    externalLauncherProvider.overrideWithValue(launcher),
    connectivityProvider.overrideWithValue(connectivity),
    fileStorageProvider.overrideWithValue(storage),
    clockProvider.overrideWithValue(() => testNow),
    ...extraOverrides,
  ];

  Widget get app => ProviderScope(
    retry: (_, _) => null,
    overrides: _overrides,
    child: const RabtaApp(),
  );

  Future<void> pump(WidgetTester tester, {Size? size}) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }
}

/// Scrolls to [finder] inside the visible page and taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
