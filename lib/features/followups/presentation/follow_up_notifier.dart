import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/clock.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_providers.dart';

/// Observer pattern: watches the partner stream and the clock, and notifies
/// its listeners (navigation badge, dashboard, follow-up screen) whenever the
/// set of due partners changes.
class FollowUpNotifier extends Notifier<List<Partner>> {
  static const _tick = Duration(minutes: 1);

  @override
  List<Partner> build() {
    // Partners can become due while the app stays open past midnight.
    final timer = Timer.periodic(_tick, (_) => _refresh());
    ref.onDispose(timer.cancel);
    return _due(ref.watch(partnersProvider).value ?? const []);
  }

  void _refresh() {
    final due = _due(ref.read(partnersProvider).value ?? const []);
    if (due.length != state.length) state = due;
  }

  /// Most overdue first.
  List<Partner> _due(List<Partner> partners) {
    final now = ref.read(clockProvider)();
    return partners.where((p) => p.isDue(now)).toList()
      ..sort((a, b) => a.nextFollowUpAt!.compareTo(b.nextFollowUpAt!));
  }
}

final followUpNotifierProvider =
    NotifierProvider<FollowUpNotifier, List<Partner>>(FollowUpNotifier.new);
