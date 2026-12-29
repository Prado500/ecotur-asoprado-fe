import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/view_models/shell_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The session is not doubled: the ViewModel runs over the real
// SessionService, on the in-memory storage that shared_preferences gives to
// tests. A double of the session would not tell its listeners, and that is
// half of what the ViewModel does. What opens an address is doubled: it is
// the one thing here that leaves the process.

void main() {
  late SessionService session;
  late MockUrlOpenerService urlOpener;
  late ShellViewModel viewModel;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    session = SessionService();
    urlOpener = MockUrlOpenerService();
    viewModel = ShellViewModel(session, urlOpener);
  });

  tearDown(() => viewModel.dispose());

  group('what the frame offers', () {
    test('without a session: the sign-in and no administrator home', () {
      expect(viewModel.isSignedIn, isFalse);
      expect(viewModel.canOpenAdminPanel, isFalse);
    });

    test('to a tourist: the account and no administrator home', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));

      expect(viewModel.isSignedIn, isTrue);
      expect(viewModel.canOpenAdminPanel, isFalse);
    });

    test('to an administrator: the account and the administrator '
        'home', () async {
      await session.establishSession(tokenWith({'role': 'admin'}));

      expect(viewModel.isSignedIn, isTrue);
      expect(viewModel.canOpenAdminPanel, isTrue);
    });

    test('to a superadministrator: the account and the administrator '
        'home', () async {
      await session.establishSession(tokenWith({'role': 'superadmin'}));

      expect(viewModel.isSignedIn, isTrue);
      expect(viewModel.canOpenAdminPanel, isTrue);
    });
  });

  test('tells its listeners when someone signs in', () async {
    var notifications = 0;
    viewModel.addListener(() => notifications++);

    await session.establishSession(tokenWith({'role': 'tourist'}));

    expect(notifications, 1);
  });

  group('signOut', () {
    test('destroys the session and tells its listeners', () async {
      await session.establishSession(tokenWith({'role': 'admin'}));
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await viewModel.signOut();

      expect(viewModel.isSignedIn, isFalse);
      expect(viewModel.canOpenAdminPanel, isFalse);
      expect(notifications, 1);
      // The token is gone from the storage, not only from memory.
      expect(await SessionService().checkExistingSession(), isFalse);
    });
  });

  group('the links of the frame', () {
    test('an e-mail address opens the mail program with that exact '
        'address', () async {
      when(urlOpener.openContact(any)).thenAnswer((_) async => true);

      final opened = await viewModel.openEmail('asoprado2008@yahoo.es');

      expect(opened, isTrue);
      verify(urlOpener.openContact('mailto:asoprado2008@yahoo.es')).called(1);
      verifyNoMoreInteractions(urlOpener);
    });

    test('a phone opens the dialer with its ten digits, without the spaces '
        'it is shown with', () async {
      when(urlOpener.openContact(any)).thenAnswer((_) async => true);

      final opened = await viewModel.openPhone('318 390 25 25');

      expect(opened, isTrue);
      verify(urlOpener.openContact('tel:3183902525')).called(1);
      verifyNoMoreInteractions(urlOpener);
    });

    test('when nothing can open the address it answers false and tells '
        'nobody', () async {
      when(urlOpener.openContact(any)).thenAnswer((_) async => false);
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      expect(await viewModel.openEmail('asoprado2008@yahoo.es'), isFalse);
      expect(await viewModel.openPhone('318 415 20 37'), isFalse);

      // Nothing of the frame changes: the address is still there to read.
      expect(notifications, 0);
    });
  });
}
