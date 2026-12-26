import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/view_models/shell_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session_service_test.dart' show tokenWith;

// Nothing is doubled here: the ViewModel runs over the real SessionService,
// on the in-memory storage that shared_preferences gives to tests. A double
// of the session would not tell its listeners, and that is half of what the
// ViewModel does.

void main() {
  late SessionService session;
  late ShellViewModel viewModel;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    session = SessionService();
    viewModel = ShellViewModel(session);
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
}
