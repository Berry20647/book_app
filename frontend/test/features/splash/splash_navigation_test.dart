import 'package:flutter_test/flutter_test.dart';
import 'package:book_haven/app/shared_pref/token_shared_pref.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('TokenSharedPref', () {
    test('hasToken returns false when no token stored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tokenPref = TokenSharedPref(prefs);
      expect(tokenPref.hasToken(), false);
    });

    test('hasToken returns true after saving token', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final tokenPref = TokenSharedPref(prefs);
      await tokenPref.saveToken('test_token');
      expect(tokenPref.hasToken(), true);
      expect(tokenPref.getToken(), 'test_token');
    });

    test('clear removes token', () async {
      SharedPreferences.setMockInitialValues({'jwt_token': 'old_token'});
      final prefs = await SharedPreferences.getInstance();
      final tokenPref = TokenSharedPref(prefs);
      expect(tokenPref.hasToken(), true);
      await tokenPref.clear();
      expect(tokenPref.hasToken(), false);
    });
  });
}
