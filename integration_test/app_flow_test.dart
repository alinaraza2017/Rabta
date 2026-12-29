import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/app_flow.dart';

/// Same journey on a real device or emulator:
/// `flutter test integration_test/app_flow_test.dart`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  testWidgets('full user journey', runAppFlow);
}
