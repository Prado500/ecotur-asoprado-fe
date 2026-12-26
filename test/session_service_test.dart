import 'dart:convert';

import 'package:ecotur_app/services/session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Nothing is doubled here: the real SessionService runs over the in-memory
// storage that shared_preferences gives to tests. A second SessionService
// stands for the application starting again over the same storage.

/// A token shaped like the one the API signs, whose payload is [payload].
String tokenWith(Map<String, dynamic> payload) {
  final body = base64Url.encode(utf8.encode(json.encode(payload)));
  return 'header.$body.signature';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SessionService restoring a session', () {
    test('with a stored token it opens the session with the role the token '
        'carries', () async {
      await SessionService().establishSession(tokenWith({'role': 'admin'}));
      final restarted = SessionService();

      final restored = await restarted.checkExistingSession();

      expect(restored, isTrue);
      expect(restarted.isAuthenticated, isTrue);
      expect(restarted.userRole, 'admin');
      expect(restarted.sessionExpired, isFalse);
    });

    test('without a stored token it stays closed', () async {
      final session = SessionService();

      final restored = await session.checkExistingSession();

      expect(restored, isFalse);
      expect(session.isAuthenticated, isFalse);
      expect(session.userRole, 'tourist');
      expect(await session.readToken(), isNull);
    });

    test('a token that is not a JWT opens the session as a tourist', () async {
      await SessionService().establishSession('not-a-token');
      final restarted = SessionService();

      await restarted.checkExistingSession();

      expect(restarted.isAuthenticated, isTrue);
      expect(restarted.userRole, 'tourist');
    });

    test('a token whose payload cannot be decoded gives the tourist '
        'role', () async {
      final session = SessionService();

      await session.establishSession('header.%%%.signature');

      expect(session.userRole, 'tourist');
    });

    test('a token without a role gives the tourist role', () async {
      final session = SessionService();

      await session.establishSession(tokenWith({'sub': 'ana@correo.com'}));

      expect(session.userRole, 'tourist');
    });
  });

  group('SessionService expiring a session', () {
    test('expire closes the session, erases the token and tells whoever '
        'listens', () async {
      final token = tokenWith({'role': 'admin'});
      final session = SessionService();
      await session.establishSession(token);
      expect(await session.readToken(), token);
      var notifications = 0;
      session.addListener(() => notifications++);

      await session.expire();

      expect(notifications, 1);
      expect(session.isAuthenticated, isFalse);
      expect(session.sessionExpired, isTrue);
      expect(session.userRole, 'tourist');
      expect(await session.readToken(), isNull);
      expect(await SessionService().checkExistingSession(), isFalse);
    });

    test('signing in after the session expired lowers the mark', () async {
      final session = SessionService();
      await session.establishSession(tokenWith({'role': 'tourist'}));
      await session.expire();

      await session.establishSession(tokenWith({'role': 'superadmin'}));

      expect(session.sessionExpired, isFalse);
      expect(session.isAuthenticated, isTrue);
      expect(session.userRole, 'superadmin');
    });

    test('acknowledging the expiry lowers the mark and keeps the session '
        'closed', () async {
      final session = SessionService();
      await session.establishSession(tokenWith({'role': 'tourist'}));
      await session.expire();

      session.acknowledgeExpiry();

      expect(session.sessionExpired, isFalse);
      expect(session.isAuthenticated, isFalse);
    });

    test('signing out on purpose raises no mark', () async {
      final session = SessionService();
      await session.establishSession(tokenWith({'role': 'tourist'}));

      await session.destroySession();

      expect(session.isAuthenticated, isFalse);
      expect(session.sessionExpired, isFalse);
      expect(await session.readToken(), isNull);
    });
  });
}
