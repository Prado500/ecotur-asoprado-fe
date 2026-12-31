import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/view_models/profile_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'reservation_detail_viewmodel_test.dart' show reservationOn;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The services of the accounts and of the reservations are doubled. The
// session is a real one over empty storage: that saving leaves it open and
// deleting closes it is part of what is checked.

/// The cédula of the account of [profileJson].
const String cedula = '1234567890';

/// An account as `GET /usuarios/mi-perfil` gives it, with what [changes]
/// puts over it.
Map<String, dynamic> profileJson([Map<String, dynamic> changes = const {}]) => {
  'id': 5,
  'cedula': cedula,
  'email': 'ana@correo.com',
  'first_name': 'Ana',
  'last_name': 'Rojas',
  'phone': '3001234567',
  'role': 'tourist',
  'is_active': true,
  'created_at': '2026-12-01T10:00:00Z',
  ...changes,
};

void main() {
  late MockUserService userService;
  late MockReservationService reservationService;
  late SessionService session;
  late ProfileViewModel viewModel;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    userService = MockUserService();
    reservationService = MockReservationService();
    session = SessionService();
    await session.establishSession(tokenWith({'role': 'tourist'}));
    viewModel = ProfileViewModel(userService, reservationService, session);
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API give [account] as the account of whoever is signed in,
  /// and loads it.
  Future<void> loadAccount([Map<String, dynamic>? account]) async {
    when(
      userService.fetchMyProfile(),
    ).thenAnswer((_) async => answered(account ?? profileJson()));
    await viewModel.loadProfile();
  }

  /// Makes the API answer [result] to a change of the account.
  void savingAnswers(Map<String, dynamic> result) {
    when(userService.updateUser(any, any)).thenAnswer((_) async => result);
  }

  /// Saves the values of [profileJson] with the ones passed typed over
  /// them.
  Future<ProfileSaveResult> saveWith({
    String firstName = 'Ana',
    String lastName = 'Rojas',
    String phone = '3001234567',
  }) {
    return viewModel.save(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
  }

  group('loading the account', () {
    test('leaves the account the API gives', () async {
      await loadAccount();

      expect(viewModel.user?.cedula, cedula);
      expect(viewModel.user?.email, 'ana@correo.com');
      expect(viewModel.user?.firstName, 'Ana');
      expect(viewModel.user?.phone, '3001234567');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.loadErrorMessage, isNull);
    });

    test('that fails says what the API said, leaves no account, and trying '
        'again loads it', () async {
      when(
        userService.fetchMyProfile(),
      ).thenAnswer((_) async => rejected('No pudimos cargar tu perfil.'));

      await viewModel.loadProfile();

      expect(viewModel.user, isNull);
      expect(viewModel.loadErrorMessage, 'No pudimos cargar tu perfil.');
      expect(viewModel.isLoading, isFalse);

      await loadAccount();

      expect(viewModel.user?.cedula, cedula);
      expect(viewModel.loadErrorMessage, isNull);
    });
  });

  group('saving', () {
    test('sends only the values that changed, without the spaces around '
        'them, and keeps the account the API answers', () async {
      await loadAccount();
      savingAnswers(
        answered(profileJson({'first_name': 'Ana María', 'phone': null})),
      );

      final result = await saveWith(firstName: ' Ana María ', phone: '');

      expect(result, ProfileSaveResult.saved);
      expect(viewModel.saveResult, ProfileSaveResult.saved);
      expect(viewModel.user?.firstName, 'Ana María');
      expect(viewModel.user?.phone, isNull);
      expect(viewModel.isSaving, isFalse);
      // A phone that was emptied goes as the API gives an account without
      // one.
      verify(
        userService.updateUser(cedula, {
          'first_name': 'Ana María',
          'phone': null,
        }),
      ).called(1);
      // Saving never closes the session.
      expect(session.isAuthenticated, isTrue);
    });

    test('calls nothing when no value changed', () async {
      await loadAccount();

      final result = await saveWith(lastName: ' Rojas ');

      expect(result, ProfileSaveResult.unchanged);
      verifyNever(userService.updateUser(any, any));
    });

    test('calls nothing when a value does not pass its rule', () async {
      await loadAccount();

      final result = await saveWith(phone: '123');

      expect(result, ProfileSaveResult.notSent);
      verifyNever(userService.updateUser(any, any));
    });

    test('leaves the message of a 422 on the value it names, until that '
        'value is edited', () async {
      await loadAccount();
      savingAnswers({
        ...rejected('Ese celular ya está registrado.', statusCode: 422),
        'field': 'phone',
      });

      final result = await saveWith(phone: '3109876543');

      expect(result, ProfileSaveResult.failed);
      expect(
        viewModel.rejectionOf(ProfileField.phone),
        'Ese celular ya está registrado.',
      );
      expect(viewModel.rejectionOf(ProfileField.firstName), isNull);
      expect(viewModel.saveErrorMessage, isNull);
      expect(viewModel.isSaving, isFalse);

      viewModel.onFieldEdited(ProfileField.phone);

      expect(viewModel.rejectionOf(ProfileField.phone), isNull);
    });

    test('says what the API said when the failure names no value, and '
        'leaves the account as it was', () async {
      await loadAccount();
      savingAnswers(rejected('No recibimos respuesta del servidor.'));

      final result = await saveWith(firstName: 'Mariana');

      expect(result, ProfileSaveResult.failed);
      expect(
        viewModel.saveErrorMessage,
        'No recibimos respuesta del servidor.',
      );
      expect(viewModel.rejectionOf(ProfileField.firstName), isNull);
      expect(viewModel.user?.firstName, 'Ana');
      expect(session.isAuthenticated, isTrue);
    });
  });

  group('the active reservations', () {
    test('are the ones the API lists without a group, and only those after '
        'today can still be cancelled', () async {
      final today = todayInColombia();
      final forToday = reservationOn(today, id: 41);
      final forTomorrow = reservationOn(
        DateTime(today.year, today.month, today.day + 1),
        id: 42,
      );
      when(
        reservationService.fetchMine(),
      ).thenAnswer((_) async => [forToday, forTomorrow]);

      final asking = viewModel.fetchActiveReservations();
      expect(viewModel.isCheckingReservations, isTrue);
      final active = await asking;

      expect(active, [forToday, forTomorrow]);
      expect(viewModel.cancellableAmong(active!), [forTomorrow]);
      expect(viewModel.isCheckingReservations, isFalse);
      expect(viewModel.deleteErrorMessage, isNull);
    });

    test('that could not be read are null and not an empty list, and it says '
        'why until they are read', () async {
      when(
        reservationService.fetchMine(),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      expect(await viewModel.fetchActiveReservations(), isNull);

      expect(viewModel.deleteErrorMessage, 'Sin respuesta.');
      expect(viewModel.isCheckingReservations, isFalse);

      when(reservationService.fetchMine()).thenAnswer((_) async => []);

      expect(await viewModel.fetchActiveReservations(), isEmpty);
      expect(viewModel.deleteErrorMessage, isNull);
    });
  });

  group('deleting the account', () {
    test('closes the session and gives back what the API said', () async {
      await loadAccount();
      when(userService.deleteUser(any)).thenAnswer(
        (_) async => answered({
          'success': true,
          'message': 'Usuario eliminado correctamente.',
        }),
      );

      final message = await viewModel.deleteAccount();

      expect(message, 'Usuario eliminado correctamente.');
      expect(session.isAuthenticated, isFalse);
      expect(await session.readToken(), isNull);
      verify(userService.deleteUser(cedula)).called(1);
    });

    test('that fails leaves the session open and says why', () async {
      await loadAccount();
      when(userService.deleteUser(any)).thenAnswer(
        (_) async =>
            rejected('No pudimos eliminar la cuenta.', statusCode: 500),
      );

      final message = await viewModel.deleteAccount();

      expect(message, isNull);
      expect(viewModel.deleteErrorMessage, 'No pudimos eliminar la cuenta.');
      expect(viewModel.isDeleting, isFalse);
      expect(session.isAuthenticated, isTrue);
    });

    test('is offered to a tourist and not to an administrator, for whom '
        'asking for it calls nothing', () async {
      await loadAccount();
      expect(viewModel.canDeleteAccount, isTrue);

      await loadAccount(profileJson({'role': 'admin'}));
      expect(viewModel.canDeleteAccount, isFalse);

      final message = await viewModel.deleteAccount();

      expect(message, isNull);
      verifyNever(userService.deleteUser(any));
      expect(session.isAuthenticated, isTrue);
    });
  });

  test('signing out closes the session', () async {
    await loadAccount();

    await viewModel.signOut();

    expect(session.isAuthenticated, isFalse);
    expect(await session.readToken(), isNull);
  });
}
