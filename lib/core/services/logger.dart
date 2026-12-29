import 'package:logger/logger.dart';

/// App-wide logger. `main.dart` raises [Logger.level] in release builds.
final Logger appLogger = Logger(
  filter: ProductionFilter(),
  printer: SimplePrinter(colors: false),
);
