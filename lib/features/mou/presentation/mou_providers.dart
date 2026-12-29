import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/firebase_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../messaging/presentation/ai_providers.dart';
import '../../partners/presentation/partner_providers.dart';
import '../data/firestore_mou_repository.dart';
import '../domain/mou.dart';
import '../domain/mou_repository.dart';
import '../domain/mou_usecases.dart';

final mouRepositoryProvider = Provider<MouRepository>(
  (ref) => FirestoreMouRepository(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
  ),
);

/// Observer pattern: newest MOU first.
final mousProvider = StreamProvider<List<Mou>>(
  (ref) => ref.watch(mouRepositoryProvider).watchAll(),
);

final mouProvider = Provider.autoDispose.family<AsyncValue<Mou>, String>(
  (ref, id) => ref
      .watch(mousProvider)
      .whenData(
        (all) =>
            all.where((m) => m.id == id).firstOrNull ??
            (throw const NotFoundException(
              message: 'This MOU no longer exists.',
            )),
      ),
);

final draftMouTextProvider = Provider(
  (ref) => DraftMouText(
    ref.watch(aiServiceProvider),
    ref.watch(currentProfileProvider),
  ),
);
final saveMouProvider = Provider(
  (ref) => SaveMou(ref.watch(mouRepositoryProvider)),
);
final deleteMouProvider = Provider(
  (ref) => DeleteMou(ref.watch(mouRepositoryProvider)),
);
final setMouStatusProvider = Provider(
  (ref) => SetMouStatus(
    ref.watch(mouRepositoryProvider),
    ref.watch(partnerRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final buildMouPdfProvider = Provider(
  (_) => BuildMouPdf(() async {
    Future<pw.Font> load(String weight) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    return (regular: await load('Regular'), bold: await load('Bold'));
  }),
);

typedef ShareFile = Future<void> Function(String name, Uint8List bytes);

final sharePdfProvider = Provider<ShareFile>(
  (_) => (name, bytes) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
        fileNameOverrides: [name],
      ),
    );
  },
);
