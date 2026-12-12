import 'package:android_dev/screens/auth/auth_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authRedirect', () {
    test('shows splash while the session is loading', () {
      expect(authRedirect(isLoading: true, isLoggedIn: false, location: '/feed'), '/splash');
      expect(authRedirect(isLoading: true, isLoggedIn: false, location: '/splash'), isNull);
    });

    test('sends a guest to the login screen', () {
      expect(authRedirect(isLoading: false, isLoggedIn: false, location: '/post/api-1'), '/login');
      expect(authRedirect(isLoading: false, isLoggedIn: false, location: '/login'), isNull);
    });

    test('sends a logged-in user from login to the feed and leaves other routes alone', () {
      expect(authRedirect(isLoading: false, isLoggedIn: true, location: '/login'), '/feed');
      expect(authRedirect(isLoading: false, isLoggedIn: true, location: '/post/api-1'), isNull);
    });
  });
}
