import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/router/app_router.dart';

void main() {
  String? go(String location, {bool loading = false, bool signedIn = false}) =>
      authRedirect(loading: loading, signedIn: signedIn, location: location);

  test('waits on splash while auth is loading', () {
    expect(go('/dashboard', loading: true), '/splash');
    expect(go('/splash', loading: true), isNull);
  });
  test('signed-out users only reach public pages', () {
    expect(go('/dashboard'), '/login');
    expect(go('/partners/1'), '/login');
    expect(go('/signup'), isNull);
  });
  test('signed-in users skip entry pages', () {
    expect(go('/login', signedIn: true), '/dashboard');
    expect(go('/splash', signedIn: true), '/dashboard');
    expect(go('/events', signedIn: true), isNull);
  });
}
