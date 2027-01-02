import 'dart:async';

import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/screens/admin_dashboard_screen.dart';
import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:ecotur_app/screens/checkout_screen.dart';
import 'package:ecotur_app/screens/details_screen.dart';
import 'package:ecotur_app/screens/reservation_detail_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/widgets/common/app_button.dart';
import 'package:ecotur_app/widgets/common/app_footer.dart';
import 'package:ecotur_app/widgets/common/app_logo.dart';
import 'package:ecotur_app/widgets/common/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_viewmodel_test.dart' show packageWith;
import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'payment_viewmodel_test.dart' show listedReservation;
import 'profile_viewmodel_test.dart' show cedula, profileJson;
import 'reservation_detail_viewmodel_test.dart' show reservationOn;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The whole application is mounted, with its theme and its real route
// table. The services are doubled; the session is a real one that belongs
// to each test, closed or signed in as the test says.

void main() {
  /// The package to book, which has no photos: a widget test downloads
  /// none.
  const packageId = 8;

  /// Size of the window every test opens: a desktop.
  const window = Size(1280, 800);

  /// A day the package can be booked for: ten days from now, as a calendar
  /// day.
  final today = DateTime.now();
  final day = DateTime(today.year, today.month, today.day + 10);

  late SessionService session;
  late MockAuthService auth;
  late MockCatalogService catalog;
  late MockUserService users;
  late MockReservationService reservations;
  late MockUrlOpenerService urlOpener;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    session = SessionService();
    auth = MockAuthService();
    catalog = MockCatalogService();
    users = MockUserService();
    reservations = MockReservationService();
    urlOpener = MockUrlOpenerService();

    when(catalog.fetchServices()).thenAnswer(
      (_) async => [packageWith(id: packageId, category: 'agroturismo')],
    );
    when(
      catalog.fetchAvailability(any, any, any),
    ).thenAnswer((_) async => [day]);
    // What the administrator home asks for when it opens.
    when(
      users.fetchMyProfile(),
    ).thenAnswer((_) async => answered({'first_name': 'Admin'}));
  });

  /// Mounts the application at [address], on a window of [size], a desktop
  /// unless another is given, with its doubles and the session of the test:
  /// closed, or signed in with [role].
  Future<void> openAt(
    WidgetTester tester,
    String address, {
    String? role,
    Size size = window,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    if (role != null) await session.establishSession(tokenWith({'role': role}));

    await tester.pumpWidget(
      EcoturApp(
        services: AppServices(
          session: session,
          authService: auth,
          catalogService: catalog,
          userService: users,
          reservationService: reservations,
          urlOpenerService: urlOpener,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Brings [control] into the window, taps it and lets the page come to
  /// rest.
  Future<void> tapOn(WidgetTester tester, Finder control) async {
    await tester.ensureVisible(control);
    // The page is laid out again where it scrolled to before it is tapped.
    await tester.pump();
    await tester.tap(control);
    await tester.pumpAndSettle();
  }

  /// Taps the control with [key] and lets the page come to rest.
  Future<void> tap(WidgetTester tester, String key) =>
      tapOn(tester, find.byKey(Key(key)));

  /// The address the router is at.
  String address(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(Navigator).first),
  ).state.uri.toString();

  /// Whether the button with [key] takes a tap.
  bool isEnabled(WidgetTester tester, String key) =>
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.bySubtype<ButtonStyleButton>(),
            ),
          )
          .onPressed !=
      null;

  final signIn = find.byKey(const Key('login_submit'));

  /// The account of the bar without a session, on a desktop: a button that
  /// leads to the sign-in.
  final barSignIn = find.descendant(
    of: find.byType(AppTopBar),
    matching: find.byType(AppButton),
  );

  /// Types an address and a password and sends the sign-in.
  Future<void> sendSignIn(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ana@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'Secreta123',
    );
    await tap(tester, 'login_submit');
  }

  /// Makes the API accept the sign-in of an account with [role].
  void signInAccepts(String role) {
    when(auth.login(any, any)).thenAnswer(
      (_) async => answered({
        'access_token': tokenWith({'role': role}),
      }),
    );
  }

  group('signing in to book', () {
    /// Opens the page of the package without a session, chooses the day and
    /// presses "Reservar".
    Future<void> pressBook(WidgetTester tester) async {
      await openAt(tester, AppRoutes.package(packageId));
      await tapOn(tester, find.byKey(ValueKey<DateTime>(day)));
      await tap(tester, 'booking_submit');
    }

    testWidgets('without a session, "Reservar" opens the sign-in over the '
        'page of the package', (tester) async {
      await pressBook(tester);

      expect(signIn, findsOneWidget);
      expect(find.byKey(const Key('login_close')), findsOneWidget);
      // The page the person was on is still painted, below the sign-in.
      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(find.byType(CheckoutScreen), findsNothing);
      verifyNever(auth.login(any, any));
    });

    testWidgets('a password the API rejects is said next to the form, and '
        'the sign-in stays open', (tester) async {
      when(auth.login(any, any)).thenAnswer(
        (_) async => rejected('Credenciales inválidas.', statusCode: 401),
      );
      await pressBook(tester);

      await sendSignIn(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('login_error')),
          matching: find.text('Credenciales inválidas.'),
        ),
        findsOneWidget,
      );
      expect(signIn, findsOneWidget);
      expect(isEnabled(tester, 'login_submit'), isTrue);
      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(session.isAuthenticated, isFalse);
    });

    testWidgets('a sign-in the API accepts closes it and opens the '
        'confirmation of the chosen day', (tester) async {
      signInAccepts('tourist');
      await pressBook(tester);

      await sendSignIn(tester);

      expect(signIn, findsNothing);
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(address(tester), AppRoutes.packageCheckout(packageId, day));
      expect(session.isAuthenticated, isTrue);
      verify(auth.login('ana@correo.com', 'Secreta123')).called(1);
      // Signing in books nothing by itself.
      verifyNever(reservations.createReservation(any, any));
    });

    testWidgets('closing it with the cross leaves the page of the package, '
        'with its day chosen, and opens no confirmation', (tester) async {
      await pressBook(tester);

      await tap(tester, 'login_close');

      expect(signIn, findsNothing);
      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(address(tester), AppRoutes.package(packageId));
      // "Reservar" only takes a tap while a day is chosen.
      expect(isEnabled(tester, 'booking_submit'), isTrue);
      expect(session.isAuthenticated, isFalse);
    });

    testWidgets('Escape closes it, and so does a tap outside it; neither '
        'opens the confirmation', (tester) async {
      await pressBook(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(signIn, findsNothing);
      expect(find.byType(DetailsScreen), findsOneWidget);

      await tap(tester, 'booking_submit');
      expect(signIn, findsOneWidget);
      // Next to the left edge of the window, which the dialog does not
      // reach.
      await tester.tapAt(Offset(1, window.height / 2));
      await tester.pumpAndSettle();

      expect(signIn, findsNothing);
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(address(tester), AppRoutes.package(packageId));
    });

    testWidgets('an administrator who signs in there is taken to the '
        'administrator home, not to a confirmation', (tester) async {
      signInAccepts('admin');
      await pressBook(tester);

      await sendSignIn(tester);

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(address(tester), AppRoutes.admin);
    });
  });

  group('the sign-in opened from the bar', () {
    testWidgets('stands over the page of the package, and closing it leaves '
        'that page, not the cover', (tester) async {
      await openAt(tester, AppRoutes.package(packageId));

      await tapOn(tester, barSignIn);

      expect(signIn, findsOneWidget);
      // The page the person was on is still painted, below the sign-in.
      expect(find.byType(DetailsScreen), findsOneWidget);

      await tap(tester, 'login_close');

      expect(signIn, findsNothing);
      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(address(tester), AppRoutes.package(packageId));
      expect(session.isAuthenticated, isFalse);
    });
  });

  group('the sign-in opened by its address', () {
    testWidgets('stands over the cover, and closing it leaves the '
        'cover', (tester) async {
      await openAt(tester, AppRoutes.login);

      expect(signIn, findsOneWidget);
      expect(find.byType(CatalogScreen), findsOneWidget);

      await tap(tester, 'login_close');

      expect(signIn, findsNothing);
      expect(find.byType(CatalogScreen), findsOneWidget);
      expect(address(tester), AppRoutes.home);
    });
  });

  group('the page of a reservation', () {
    /// The id of the reservation, and its address as the payment page comes
    /// back to it.
    const id = 77;
    final back = '${AppRoutes.reservation(id)}?id=1234-1-1&env=test';

    final needsSignIn = find.byKey(const Key('reservation_needs_sign_in'));
    final detail = find.byKey(const Key('reservation_detail'));

    setUp(() {
      when(
        reservations.fetchOneOfMine(any),
      ).thenAnswer((_) async => listedReservation('confirmed'));
    });

    testWidgets('opened without a session asks for one, and signing in there '
        'shows that same reservation', (tester) async {
      signInAccepts('tourist');
      await openAt(tester, back);

      expect(needsSignIn, findsOneWidget);
      expect(address(tester), back);
      verifyNever(reservations.fetchOneOfMine(any));

      await tap(tester, 'reservation_sign_in');
      expect(signIn, findsOneWidget);
      await sendSignIn(tester);

      expect(signIn, findsNothing);
      expect(needsSignIn, findsNothing);
      expect(detail, findsOneWidget);
      expect(address(tester), back);
      verify(reservations.fetchOneOfMine(id)).called(1);
    });

    testWidgets('takes an administrator who signs in there to the '
        'administrator home', (tester) async {
      signInAccepts('admin');
      await openAt(tester, back);

      await tap(tester, 'reservation_sign_in');
      await sendSignIn(tester);

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(ReservationDetailScreen), findsNothing);
      expect(address(tester), AppRoutes.admin);
    });

    testWidgets('stays open when the API ends the session, asks for another '
        'and shows nothing of the reservation', (tester) async {
      await openAt(tester, back, role: 'tourist');
      expect(detail, findsOneWidget);

      // What the HTTP client does when the API answers 401 to the token.
      await session.expire();
      await tester.pumpAndSettle();

      expect(find.byType(ReservationDetailScreen), findsOneWidget);
      expect(address(tester), back);
      expect(needsSignIn, findsOneWidget);
      expect(detail, findsNothing);
      // The mark is lowered: no page tells it again later.
      expect(session.sessionExpired, isFalse);
    });

    testWidgets('without a session, the back button of the device leads to '
        'the cover and not to the list', (tester) async {
      await openAt(tester, back);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(address(tester), AppRoutes.home);
      expect(find.byType(ReservationDetailScreen), findsNothing);
      verifyNever(
        reservations.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      );
    });
  });

  group('the page that verifies the e-mail address', () {
    const link =
        '${AppRoutes.emailVerification}?${AppRoutes.tokenParameter}=token';

    final confirm = find.byKey(const Key('verification_submit'));
    final askForAnother = find.byKey(const Key('verification_resend'));

    /// Opens the link of the e-mail and sends its token, which gets
    /// [answer].
    Future<void> sendToken(
      WidgetTester tester,
      Map<String, dynamic> answer,
    ) async {
      when(auth.verifyEmail(any)).thenAnswer((_) async => answer);
      await openAt(tester, link);
      await tapOn(tester, confirm);
    }

    /// Checks that the page says [message] as the reason of the failure.
    void expectReason(String message) {
      expect(
        find.descendant(
          of: find.byKey(const Key('verification_error')),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
    }

    testWidgets('has only the logo in its bar, also with a session open, and '
        'the logo leads to the cover', (tester) async {
      // Everything in the bar that takes a tap.
      final barTargets = find.descendant(
        of: find.byType(AppTopBar),
        matching: find.byType(InkWell),
      );
      final barLogo = find.descendant(
        of: find.byType(AppTopBar),
        matching: find.byType(AppLogo),
      );
      await openAt(tester, link, role: 'tourist');

      expect(confirm, findsOneWidget);
      expect(barLogo, findsOneWidget);
      expect(barTargets, findsOneWidget);

      await tapOn(tester, barTargets);

      expect(address(tester), AppRoutes.home);
      // The bar of any other page keeps "Experiencias" and the account.
      expect(barTargets, findsNWidgets(3));
    });

    testWidgets('without an answer says why and keeps the button, with no '
        'form for another link', (tester) async {
      await sendToken(tester, rejected('No recibimos respuesta.'));

      expectReason('No recibimos respuesta.');
      expect(confirm, findsOneWidget);
      expect(isEnabled(tester, 'verification_submit'), isTrue);
      expect(askForAnother, findsNothing);
    });

    testWidgets('with a link the API rejects says why and leaves only the '
        'form for another one', (tester) async {
      await sendToken(
        tester,
        rejected('El enlace ha expirado.', statusCode: 400),
      );

      expectReason('El enlace ha expirado.');
      expect(askForAnother, findsOneWidget);
      expect(confirm, findsNothing);
    });
  });

  group('recovering a password', () {
    const email = 'ana@correo.com';
    final emailField = find.byKey(const Key('recovery_email'));

    /// The text typed in [field].
    String typedIn(WidgetTester tester, Finder field) => tester
        .widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .controller
        .text;

    testWidgets('starts at the sign-in, with the address already typed there, '
        'which does not go in the address of the page', (tester) async {
      await openAt(tester, AppRoutes.login);
      await tester.enterText(find.byKey(const Key('login_email')), email);

      await tap(tester, 'login_forgot_password');

      expect(typedIn(tester, emailField), email);
      expect(address(tester), AppRoutes.passwordRecovery);
    });

    testWidgets('sends no address that is not one; with a good one shows what '
        'the API answers and can ask again', (tester) async {
      when(auth.requestPasswordReset(any)).thenAnswer(
        (_) async => answered({'message': 'Revise su buzón de correo.'}),
      );
      await openAt(tester, AppRoutes.passwordRecovery);

      await tester.enterText(emailField, 'ana.correo.com');
      await tap(tester, 'recovery_submit');

      verifyNever(auth.requestPasswordReset(any));

      await tester.enterText(emailField, email);
      await tap(tester, 'recovery_submit');

      expect(
        find.descendant(
          of: find.byKey(const Key('recovery_message')),
          matching: find.text('Revise su buzón de correo.'),
        ),
        findsOneWidget,
      );

      await tap(tester, 'recovery_submit');

      verify(auth.requestPasswordReset(email)).called(2);
    });
  });

  group('the page that sets a new password', () {
    const link = '${AppRoutes.passwordReset}?${AppRoutes.tokenParameter}=token';
    const password = 'Secreta123';

    final passwordField = find.byKey(const Key('reset_password'));
    final confirmationField = find.byKey(const Key('reset_confirmation'));
    final askForAnother = find.byKey(const Key('recovery_submit'));

    /// The text field inside [field].
    EditableText editable(WidgetTester tester, Finder field) => tester.widget(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );

    /// Types the new password twice and sends it, which gets [answer].
    Future<void> sendPassword(
      WidgetTester tester,
      Map<String, dynamic> answer,
    ) async {
      when(
        auth.resetPassword(
          token: anyNamed('token'),
          newPassword: anyNamed('newPassword'),
        ),
      ).thenAnswer((_) async => answer);
      await tester.enterText(passwordField, password);
      await tester.enterText(confirmationField, password);
      // On a phone the page scrolls to the field that is being typed in.
      await tester.pumpAndSettle();
      await tap(tester, 'reset_submit');
    }

    /// Checks that the page says [message] as the reason of the failure.
    void expectReason(String message) {
      expect(
        find.descendant(
          of: find.byKey(const Key('reset_error')),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
    }

    for (final role in [null, 'tourist']) {
      testWidgets('opens ${role == null ? 'without' : 'with'} a session, with '
          'only the logo in its bar, and asks for it twice', (tester) async {
        await openAt(tester, link, role: role);

        expect(address(tester), link);
        expect(passwordField, findsOneWidget);
        expect(confirmationField, findsOneWidget);
        // Everything in the bar that takes a tap: the logo.
        expect(
          find.descendant(
            of: find.byType(AppTopBar),
            matching: find.byType(InkWell),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('without a token gives its place to the one that asks for a '
        'link', (tester) async {
      await openAt(tester, AppRoutes.passwordReset);

      expect(address(tester), AppRoutes.passwordRecovery);
      expect(askForAnother, findsOneWidget);
      expect(passwordField, findsNothing);
    });

    testWidgets('once it changes closes the session without telling that it '
        'ended, and leads to the sign-in, with no token left in the '
        'address', (tester) async {
      await openAt(tester, link, role: 'tourist');

      await sendPassword(
        tester,
        answered({'message': 'Su contraseña fue cambiada.'}),
      );

      expect(find.text('Su contraseña fue cambiada.'), findsOneWidget);
      expect(passwordField, findsNothing);
      expect(session.isAuthenticated, isFalse);

      await tap(tester, 'reset_login');

      expect(address(tester), AppRoutes.login);
      expect(signIn, findsOneWidget);
      expect(find.byKey(const Key('session_ended_notice')), findsNothing);
    });

    testWidgets('with a link the API rejects says why, leaves only the form '
        'for another one, from its start, and keeps the session', (
      tester,
    ) async {
      when(
        auth.requestPasswordReset(any),
      ).thenAnswer((_) async => answered({'message': 'Revise su buzón.'}));
      await openAt(tester, link, role: 'tourist', size: const Size(375, 667));

      await sendPassword(
        tester,
        rejected('El enlace venció.', statusCode: 400),
      );

      expectReason('El enlace venció.');
      expect(passwordField, findsNothing);
      expect(session.isAuthenticated, isTrue);
      // The page is at its very start, its top margin included.
      final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(page.position.pixels, 0);

      await tester.enterText(
        find.byKey(const Key('recovery_email')),
        'ana@correo.com',
      );
      await tester.pumpAndSettle();
      await tapOn(tester, askForAnother);

      expect(find.text('Revise su buzón.'), findsOneWidget);
      verify(auth.requestPasswordReset('ana@correo.com')).called(1);
    });

    testWidgets('with a password the API rejects says the whole reason under '
        'it on a phone, takes the cursor there and does not send it '
        'again', (tester) async {
      // The longest message the API has for a password.
      const reason =
          'La contraseña es demasiado larga. Use 72 caracteres como máximo; '
          'si lleva tildes, eñes o emojis, menos.';
      await openAt(tester, link, size: const Size(375, 667));

      await sendPassword(tester, {
        ...rejected(reason, statusCode: 422),
        'field': 'new_password',
      });

      final message = find.descendant(
        of: passwordField,
        matching: find.text(reason),
      );
      expect(message, findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(message).didExceedMaxLines,
        isFalse,
      );
      expect(editable(tester, passwordField).focusNode.hasFocus, isTrue);
      expect(askForAnother, findsNothing);

      await tap(tester, 'reset_submit');

      verify(
        auth.resetPassword(token: 'token', newPassword: password),
      ).called(1);
    });

    testWidgets('without an answer says why, keeps what was typed and can try '
        'again, with no form for another link', (tester) async {
      await openAt(tester, link);

      await sendPassword(tester, rejected('No recibimos respuesta.'));

      expectReason('No recibimos respuesta.');
      expect(editable(tester, passwordField).controller.text, password);
      expect(editable(tester, confirmationField).controller.text, password);
      expect(askForAnother, findsNothing);

      await tap(tester, 'reset_submit');

      verify(
        auth.resetPassword(token: 'token', newPassword: password),
      ).called(2);
    });

    testWidgets('starts over when another link is opened in the same '
        'tab', (tester) async {
      await openAt(tester, link);
      await sendPassword(
        tester,
        rejected('El enlace venció.', statusCode: 400),
      );
      expect(passwordField, findsNothing);

      GoRouter.of(
        tester.element(find.byType(AppTopBar)),
      ).go('${AppRoutes.passwordReset}?${AppRoutes.tokenParameter}=another');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reset_error')), findsNothing);
      expect(editable(tester, passwordField).controller.text, isEmpty);

      await sendPassword(tester, answered({'message': 'Listo.'}));

      verify(
        auth.resetPassword(token: 'another', newPassword: password),
      ).called(1);
    });
  });

  group('the e-mail address of the profile', () {
    final contact = find.byKey(const Key('profile_email_contact'));

    /// The address of the account, as the API gives it.
    const accountEmail = 'ana@correo.com';

    /// Opens the profile of an account with [role].
    Future<void> openProfile(WidgetTester tester, String role) async {
      when(
        users.fetchMyProfile(),
      ).thenAnswer((_) async => answered(profileJson({'role': role})));
      await openAt(tester, AppRoutes.profile, role: role);
    }

    /// Checks that the address is read in the page and is in no field.
    void expectOnlyRead() {
      expect(find.text(accountEmail), findsOneWidget);
      // The form is there: the fields are looked into, not missing.
      expect(find.byKey(const Key('profile_firstName')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TextField),
          matching: find.text(accountEmail),
        ),
        findsNothing,
      );
    }

    testWidgets('is only read by a tourist, whose link opens a message to '
        'ASOPRADO', (tester) async {
      when(urlOpener.openContact(any)).thenAnswer((_) async => true);
      await openProfile(tester, 'tourist');

      expectOnlyRead();

      await tapOn(tester, contact);

      verify(
        urlOpener.openContact('mailto:${AppFooter.contactEmail}'),
      ).called(1);
    });

    testWidgets('is only read by an administrator, who is not told to write '
        'to ASOPRADO', (tester) async {
      await openProfile(tester, 'admin');

      expectOnlyRead();
      expect(contact, findsNothing);
    });
  });

  group('deleting the account', () {
    /// The question that deletes the account.
    final deletes = find.byKey(const Key('profile_delete_confirm'));

    /// Opens the profile of a tourist whose active reservations are
    /// [active], and presses the button that deletes the account.
    Future<void> pressDelete(
      WidgetTester tester,
      List<Reservation> active,
    ) async {
      when(
        users.fetchMyProfile(),
      ).thenAnswer((_) async => answered(profileJson()));
      when(reservations.fetchMine()).thenAnswer((_) async => active);
      await openAt(tester, AppRoutes.profile, role: 'tourist');
      await tap(tester, 'profile_delete');
    }

    testWidgets('with a reservation ahead asks to cancel it first, leads to '
        'it and deletes nothing', (tester) async {
      final ahead = reservationOn(day, id: 41);
      when(reservations.fetchOneOfMine(any)).thenAnswer((_) async => ahead);

      await pressDelete(tester, [ahead]);

      expect(find.byKey(const Key('profile_cancel_first')), findsOneWidget);
      expect(deletes, findsNothing);

      await tap(tester, 'profile_cancel_first_open');

      expect(address(tester), AppRoutes.reservation(41));
      expect(find.byType(ReservationDetailScreen), findsOneWidget);
      verifyNever(users.deleteUser(any));
    });

    testWidgets('with several ahead says that the paid ones count too, and '
        'leads to the list', (tester) async {
      await pressDelete(tester, [
        reservationOn(day, id: 41),
        reservationOn(day, id: 42, status: 'pending'),
      ]);

      // The text is what is asked for: "active" alone was read as unpaid.
      expect(
        find.descendant(
          of: find.byKey(const Key('profile_cancel_first')),
          matching: find.textContaining('pagadas o por pagar'),
        ),
        findsOneWidget,
      );
      expect(deletes, findsNothing);

      await tap(tester, 'profile_cancel_first_open');

      expect(address(tester), AppRoutes.myReservations);
      verifyNever(users.deleteUser(any));
    });

    testWidgets('says why when the reservations cannot be read, and neither '
        'asks nor deletes', (tester) async {
      when(
        users.fetchMyProfile(),
      ).thenAnswer((_) async => answered(profileJson()));
      when(
        reservations.fetchMine(),
      ).thenThrow(Exception('No recibimos respuesta.'));
      await openAt(tester, AppRoutes.profile, role: 'tourist');

      await tap(tester, 'profile_delete');

      expect(find.text('No recibimos respuesta.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(isEnabled(tester, 'profile_delete'), isTrue);
      verifyNever(users.deleteUser(any));
    });

    testWidgets('with only one for today says to wait, offers no way to '
        'cancel it and deletes nothing', (tester) async {
      await pressDelete(tester, [reservationOn(todayInColombia())]);

      expect(
        find.byKey(const Key('profile_reservation_today')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('profile_cancel_first')), findsNothing);
      expect(deletes, findsNothing);

      await tap(tester, 'profile_reservation_today_close');

      expect(address(tester), AppRoutes.profile);
      expect(isEnabled(tester, 'profile_delete'), isTrue);
      verifyNever(users.deleteUser(any));
    });

    testWidgets('without any asks as always, and a yes deletes it and closes '
        'the session', (tester) async {
      when(users.deleteUser(any)).thenAnswer(
        (_) async => answered({'message': 'Usuario eliminado correctamente.'}),
      );

      await pressDelete(tester, []);

      expect(deletes, findsOneWidget);
      verifyNever(users.deleteUser(any));

      await tap(tester, 'profile_delete_confirm');

      verify(users.deleteUser(cedula)).called(1);
      expect(session.isAuthenticated, isFalse);
      expect(address(tester), AppRoutes.home);
    });
  });

  group('the foot of the cover', () {
    testWidgets('opens the two legal texts without a session, and says why '
        'when one does not arrive, with a way to try again', (tester) async {
      const terms = 'Texto de los términos.';
      const policy = 'Texto de la política.';
      final text = find.byKey(const Key('legal_text'));
      final error = find.byKey(const Key('legal_text_error'));
      when(users.fetchTerms()).thenAnswer(
        (_) async => answered({'version': 'version-2', 'text': terms}),
      );
      await openAt(tester, AppRoutes.home);
      // The foot is only built once the page is scrolled down to it.
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -5000),
        9000,
      );
      await tester.pumpAndSettle();

      await tap(tester, 'foot_terms');

      expect(text, findsOneWidget);
      expect(find.text(terms), findsOneWidget);
      // The version is not for the person to read.
      expect(find.textContaining('version-2'), findsNothing);

      Navigator.of(tester.element(text)).pop();
      await tester.pumpAndSettle();
      expect(text, findsNothing);

      final late = Completer<Map<String, dynamic>>();
      when(users.fetchPrivacyPolicy()).thenAnswer((_) => late.future);
      await tap(tester, 'foot_privacyPolicy');

      expect(find.byKey(const Key('legal_text_loading')), findsOneWidget);

      late.complete(rejected('Sin respuesta.'));
      await tester.pumpAndSettle();

      expect(find.text('Sin respuesta.'), findsOneWidget);
      expect(text, findsNothing);

      when(users.fetchPrivacyPolicy()).thenAnswer(
        (_) async => answered({'version': 'version-3', 'text': policy}),
      );
      await tapOn(
        tester,
        find.descendant(
          of: error,
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );

      expect(find.text(policy), findsOneWidget);
      expect(error, findsNothing);
    });
  });

  group('a session the API ends', () {
    final notice = find.byKey(const Key('session_ended_notice'));

    testWidgets('takes a tourist from a page that asks for the session to '
        'the cover, which says so in view and offers the sign-in', (
      tester,
    ) async {
      await openAt(
        tester,
        AppRoutes.packageCheckout(packageId, day),
        role: 'tourist',
      );
      expect(find.byType(CheckoutScreen), findsOneWidget);

      // What the HTTP client does when the API answers 401 to the token.
      await session.expire();
      await tester.pumpAndSettle();

      expect(find.byType(CheckoutScreen), findsNothing);
      expect(find.byType(CatalogScreen), findsOneWidget);
      expect(address(tester), AppRoutes.home);
      expect(notice, findsOneWidget);
      // Seen without scrolling: the catalog starts further down.
      expect(tester.getRect(notice).bottom, lessThan(window.height));
      // The mark is lowered, so the person is told once.
      expect(session.sessionExpired, isFalse);

      // Without a session the account of the bar is a button, and it leads
      // to the sign-in.
      await tapOn(tester, barSignIn);
      expect(signIn, findsOneWidget);
    });

    testWidgets('the cover says nothing to whoever opens it without having '
        'lost a session', (tester) async {
      await openAt(tester, AppRoutes.home);

      expect(find.byType(CatalogScreen), findsOneWidget);
      expect(notice, findsNothing);
    });
  });
}
