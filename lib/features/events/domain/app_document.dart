import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/json_converters.dart';

part 'app_document.freezed.dart';
part 'app_document.g.dart';

enum DocumentOwner { partner, event, mou }

/// Metadata of a file kept in Storage below `users/{uid}/`.
@freezed
abstract class AppDocument with _$AppDocument {
  @EpochConverter()
  const factory AppDocument({
    required String id,
    required String name,
    required DocumentOwner ownerType,
    required String ownerId,
    required String storagePath,
    required int size,
    required DateTime uploadedAt,
  }) = _AppDocument;

  factory AppDocument.fromJson(Map<String, dynamic> json) =>
      _$AppDocumentFromJson(json);
}
