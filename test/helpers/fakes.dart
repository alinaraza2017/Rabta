import 'package:rabta/core/services/connectivity.dart';
import 'package:rabta/core/services/external_launcher.dart';
import 'package:rabta/features/partners/domain/partner.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

/// Fixed "now" used across tests: Monday 11 May 2026, 10:00.
final testNow = DateTime(2026, 5, 11, 10);

Partner partner(
  String id, {
  String? name,
  PartnerType type = PartnerType.university,
  StageId stage = StageId.toContact,
  String city = 'Lahore',
  String phone = '03001234567',
  String email = 'contact@example.pk',
  List<String> tags = const [],
  DateTime? lastContactAt,
  DateTime? lastReplyAt,
  DateTime? nextFollowUpAt,
}) => Partner(
  id: id,
  name: name ?? 'Partner $id',
  type: type,
  createdAt: DateTime(2026),
  stage: stage,
  city: city,
  phone: phone,
  email: email,
  tags: tags,
  lastContactAt: lastContactAt,
  lastReplyAt: lastReplyAt,
  nextFollowUpAt: nextFollowUpAt,
);

class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.online = true});
  bool online;

  @override
  Future<bool> get isOnline async => online;
}

class FakeLauncher extends ExternalLauncher {
  final List<Uri> opened = [];
  Object? error;

  @override
  Future<void> open(Uri uri) async {
    if (error != null) throw error!;
    opened.add(uri);
  }
}
