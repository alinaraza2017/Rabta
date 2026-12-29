import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Clock = DateTime Function();

/// Injectable time source so date logic is testable.
final clockProvider = Provider<Clock>((_) => DateTime.now);
