import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// What [AppRoutes.redirect] answers for [location] and a kind of session.
String? redirectFor(
  String location, {
  bool signedIn = false,
  String role = 'tourist',
}) {
  return AppRoutes.redirect(
    Uri.parse(location),
    isAuthenticated: signedIn,
    role: role,
  );
}

/// Whether the route table of [router] has a route for [location]. It asks
/// the table itself, so no screen is mounted.
bool hasRoute(GoRouter router, String location) {
  return !router.configuration.findMatch(Uri.parse(location)).isError;
}

void main() {
  group('AppRoutes.redirect', () {
    // The entry is the public cover: nobody is sent away from it.
    group('the entry', () {
      test('stays for a visitor without a session', () {
        expect(redirectFor(AppRoutes.home), isNull);
      });

      test('stays for a tourist', () {
        expect(redirectFor(AppRoutes.home, signedIn: true), isNull);
      });

      test('stays for an administrator', () {
        expect(
          redirectFor(AppRoutes.home, signedIn: true, role: 'admin'),
          isNull,
        );
      });

      test('stays for a superadministrator', () {
        expect(
          redirectFor(AppRoutes.home, signedIn: true, role: 'superadmin'),
          isNull,
        );
      });
    });

    group('the verification link', () {
      test('stays when it carries a token', () {
        expect(redirectFor('${AppRoutes.emailVerification}?token=abc'), isNull);
      });

      test('opens the entry when the token is missing', () {
        expect(redirectFor(AppRoutes.emailVerification), AppRoutes.home);
      });

      test('opens the entry when the token is empty', () {
        expect(
          redirectFor('${AppRoutes.emailVerification}?token='),
          AppRoutes.home,
        );
      });
    });

    group('the link that recovers a password', () {
      const link = '${AppRoutes.passwordReset}?token=abc';

      test('stays when it carries a token, with and without a session', () {
        expect(redirectFor(link), isNull);
        expect(redirectFor(link, signedIn: true), isNull);
        expect(redirectFor(link, signedIn: true, role: 'admin'), isNull);
      });

      test('opens the page that asks for a link when the token is missing or '
          'empty', () {
        expect(
          redirectFor(AppRoutes.passwordReset),
          AppRoutes.passwordRecovery,
        );
        expect(
          redirectFor('${AppRoutes.passwordReset}?token=', signedIn: true),
          AppRoutes.passwordRecovery,
        );
      });
    });

    group('the profile', () {
      test('opens the entry without a session', () {
        expect(redirectFor(AppRoutes.profile), AppRoutes.home);
      });

      test('stays with a session', () {
        expect(redirectFor(AppRoutes.profile, signedIn: true), isNull);
      });
    });

    // Only a tourist has reservations of their own to list.
    group('the reservations of a tourist', () {
      test('stay for a tourist who is signed in', () {
        expect(redirectFor(AppRoutes.myReservations, signedIn: true), isNull);
      });

      test('open the entry without a session', () {
        expect(redirectFor(AppRoutes.myReservations), AppRoutes.home);
      });

      test('open the entry for an administrator and for a '
          'superadministrator', () {
        expect(
          redirectFor(AppRoutes.myReservations, signedIn: true, role: 'admin'),
          AppRoutes.home,
        );
        expect(
          redirectFor(
            AppRoutes.myReservations,
            signedIn: true,
            role: 'superadmin',
          ),
          AppRoutes.home,
        );
      });

      test('stay, one of them, for a tourist who is signed in', () {
        expect(redirectFor('/mis-reservas/41', signedIn: true), isNull);
      });

      // The payment page comes back to it, maybe without a session: the page
      // asks for one itself (ADR-0010).
      test('stay, one of them, without a session, with the transaction of a '
          'payment and without it', () {
        expect(redirectFor('/mis-reservas/41'), isNull);
        expect(redirectFor('/mis-reservas/41?id=1234-1-1&env=test'), isNull);
      });

      test('open the entry, one of them, for an administrator and for a '
          'superadministrator', () {
        expect(
          redirectFor('/mis-reservas/41', signedIn: true, role: 'admin'),
          AppRoutes.home,
        );
        expect(
          redirectFor('/mis-reservas/41', signedIn: true, role: 'superadmin'),
          AppRoutes.home,
        );
      });
    });

    group('the administration', () {
      test('opens the entry for a tourist', () {
        expect(redirectFor(AppRoutes.admin, signedIn: true), AppRoutes.home);
        expect(
          redirectFor(AppRoutes.adminUsers, signedIn: true),
          AppRoutes.home,
        );
      });

      test('opens the entry without a session', () {
        expect(redirectFor(AppRoutes.admin), AppRoutes.home);
        expect(redirectFor(AppRoutes.adminPackages), AppRoutes.home);
      });

      test('stays for an administrator', () {
        expect(
          redirectFor(AppRoutes.admin, signedIn: true, role: 'admin'),
          isNull,
        );
        expect(
          redirectFor(AppRoutes.adminUsers, signedIn: true, role: 'admin'),
          isNull,
        );
      });

      // Each phase that registers an address of the administration adds it
      // here.
      for (final address in [
        AppRoutes.adminAudit,
        AppRoutes.adminReservations,
        AppRoutes.adminReservation(41),
      ]) {
        test('opens $address only for an administrator and for a '
            'superadministrator', () {
          expect(redirectFor(address, signedIn: true, role: 'admin'), isNull);
          expect(
            redirectFor(address, signedIn: true, role: 'superadmin'),
            isNull,
          );
          expect(redirectFor(address, signedIn: true), AppRoutes.home);
          expect(redirectFor(address), AppRoutes.home);
        });
      }
    });

    test('leaves alone an address that asks for nothing', () {
      expect(redirectFor(AppRoutes.login), isNull);
      expect(redirectFor(AppRoutes.passwordRecovery), isNull);
    });

    // A package is as public as the cover that lists it.
    group('the page of a package', () {
      test('stays for a visitor without a session', () {
        expect(redirectFor('/paquetes/8'), isNull);
      });

      test('stays, with its photos, for a visitor without a session', () {
        expect(redirectFor('/paquetes/8/fotos'), isNull);
      });

      test('stays, on one of its photos, for a visitor without a '
          'session', () {
        expect(redirectFor('/paquetes/8/fotos/3'), isNull);
      });
    });

    // Booking is only for a tourist who is signed in, and it takes a day.
    group('the page that confirms a reservation', () {
      const checkout = '/paquetes/8/reservar?fecha=2027-01-15';

      test('stays for a tourist who is signed in', () {
        expect(redirectFor(checkout, signedIn: true), isNull);
      });

      test('opens the entry without a session', () {
        expect(redirectFor(checkout), AppRoutes.home);
      });

      test('opens the entry for an administrator and for a '
          'superadministrator', () {
        expect(
          redirectFor(checkout, signedIn: true, role: 'admin'),
          AppRoutes.home,
        );
        expect(
          redirectFor(checkout, signedIn: true, role: 'superadmin'),
          AppRoutes.home,
        );
      });

      test('opens the page of its package when the address carries no '
          'day', () {
        expect(
          redirectFor('/paquetes/8/reservar', signedIn: true),
          '/paquetes/8',
        );
        expect(
          redirectFor('/paquetes/8/reservar?fecha=', signedIn: true),
          '/paquetes/8',
        );
      });

      test('opens the page of its package when what the address carries is '
          'not a calendar day', () {
        for (final text in [
          'manana',
          '15-01-2027',
          '2027-1-5',
          '2027-02-30',
          '2027-01-15T10:00:00',
        ]) {
          expect(
            redirectFor('/paquetes/8/reservar?fecha=$text', signedIn: true),
            '/paquetes/8',
            reason: text,
          );
        }
      });

      test('opens the entry, not the package, when there is neither a '
          'session nor a day', () {
        expect(redirectFor('/paquetes/8/reservar'), AppRoutes.home);
      });
    });
  });

  group('AppRoutes.allowsBooking', () {
    /// Whether a session with [role], signed in or not, may book.
    bool allows(String role, {required bool signedIn}) =>
        AppRoutes.allowsBooking(isAuthenticated: signedIn, role: role);

    test('is true only for a tourist who is signed in', () {
      expect(allows('tourist', signedIn: true), isTrue);
      expect(allows('tourist', signedIn: false), isFalse);
      expect(allows('admin', signedIn: true), isFalse);
      expect(allows('superadmin', signedIn: true), isFalse);
    });
  });

  group('the addresses of a package', () {
    test('carry its id', () {
      expect(AppRoutes.package(8), '/paquetes/8');
      expect(AppRoutes.packagePhotos(8), '/paquetes/8/fotos');
    });

    test('carry the number of a photo, counted from 1', () {
      expect(AppRoutes.packagePhoto(8, 3), '/paquetes/8/fotos/3');
    });

    test('carry the day to book as the API takes it, with its zeros', () {
      expect(
        AppRoutes.packageCheckout(8, DateTime(2027, 3, 5)),
        '/paquetes/8/reservar?fecha=2027-03-05',
      );
    });

    test('give back the day the address of a confirmation carries', () {
      final address = AppRoutes.packageCheckout(8, DateTime(2027, 3, 5));

      expect(AppRoutes.bookingDayIn(Uri.parse(address)), DateTime(2027, 3, 5));
    });
  });

  group('the address of a reservation', () {
    test('carries its id', () {
      expect(AppRoutes.reservation(41), '/mis-reservas/41');
    });

    test('is the only one whose page asks for a session itself', () {
      bool asks(String address) => AppRoutes.asksForSession(Uri.parse(address));

      expect(asks('/mis-reservas/41'), isTrue);
      expect(asks('/mis-reservas/41?id=1234-1-1'), isTrue);
      expect(asks(AppRoutes.myReservations), isFalse);
      expect(asks('/mis-reservas/'), isFalse);
      expect(asks('/mis-reservas/abc'), isFalse);
      expect(asks(AppRoutes.profile), isFalse);
    });

    test('gives back the transaction the payment page wrote in it, and none '
        'when there is none', () {
      String? transactionIn(String address) =>
          AppRoutes.returnedTransactionIn(Uri.parse(address));

      expect(
        transactionIn('/mis-reservas/41?id=1234-1610641025-49201&env=test'),
        '1234-1610641025-49201',
      );
      expect(transactionIn('/mis-reservas/41'), isNull);
      expect(transactionIn('/mis-reservas/41?id=&env=test'), isNull);
    });
  });

  group('AppRoutes.initialLocation', () {
    test('is the administrator home for an administrator', () {
      expect(AppRoutes.initialLocation('admin'), AppRoutes.admin);
    });

    test('is the administrator home for a superadministrator', () {
      expect(AppRoutes.initialLocation('superadmin'), AppRoutes.admin);
    });

    test('is the cover for a tourist', () {
      expect(AppRoutes.initialLocation('tourist'), AppRoutes.home);
    });

    test('is the cover with the role of a session nobody opened', () {
      expect(
        AppRoutes.initialLocation(SessionService().userRole),
        AppRoutes.home,
      );
    });
  });

  group('AppRoutes.signInDestination', () {
    test('is the administrator home for an administrator and for a '
        'superadministrator', () {
      expect(AppRoutes.signInDestination('admin'), AppRoutes.admin);
      expect(AppRoutes.signInDestination('superadmin'), AppRoutes.admin);
    });

    test('is nowhere for a tourist, who stays on the page they were '
        'on', () {
      expect(AppRoutes.signInDestination('tourist'), isNull);
    });

    test('is nowhere for a role the client does not know', () {
      expect(AppRoutes.signInDestination('guide'), isNull);
    });
  });

  // Each phase that registers an address adds its case here.
  group('the route table', () {
    late GoRouter router;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      // Its own session: the shared one is the same for every test of a file.
      router = buildAppRouter(AppServices(session: SessionService()));
      addTearDown(router.dispose);
    });

    test('has a route for every address of AppRoutes', () {
      const addresses = [
        AppRoutes.home,
        AppRoutes.login,
        AppRoutes.passwordRecovery,
        '${AppRoutes.passwordReset}?token=abc',
        '${AppRoutes.emailVerification}?token=abc',
        AppRoutes.profile,
        AppRoutes.myReservations,
        AppRoutes.admin,
        AppRoutes.adminPackages,
        AppRoutes.adminUsers,
        AppRoutes.adminAudit,
        AppRoutes.adminReservations,
      ];

      for (final address in addresses) {
        expect(hasRoute(router, address), isTrue, reason: address);
      }
    });

    test('has a route for the link the verification e-mail carries', () {
      // The backend writes this address in the e-mail: it is the contract.
      expect(hasRoute(router, '/usuarios/verificar-email?token=abc'), isTrue);
    });

    test('has a route for the link the e-mail that recovers a password '
        'carries', () {
      // The backend writes this address too.
      expect(hasRoute(router, '/restablecer-contrasena?token=abc'), isTrue);
    });

    test('has a route for a package and for its photos', () {
      expect(hasRoute(router, '/paquetes/8'), isTrue);
      expect(hasRoute(router, '/paquetes/8/fotos'), isTrue);
    });

    test('has a route for one photo of a package', () {
      expect(hasRoute(router, '/paquetes/8/fotos/3'), isTrue);
    });

    test('has a route for the page that confirms a reservation', () {
      expect(
        hasRoute(router, AppRoutes.packageCheckout(8, DateTime(2027, 1, 15))),
        isTrue,
      );
    });

    test('has no route for anything under the page that confirms a '
        'reservation, or under a package whose id is not a number', () {
      expect(hasRoute(router, '/paquetes/8/reservar/x'), isFalse);
      expect(hasRoute(router, '/paquetes/abc/reservar'), isFalse);
    });

    test('has no route for a photo whose number is not a number, for '
        'anything under a photo, or under a package whose id is not a '
        'number', () {
      expect(hasRoute(router, '/paquetes/8/fotos/abc'), isFalse);
      expect(hasRoute(router, '/paquetes/8/fotos/3/x'), isFalse);
      expect(hasRoute(router, '/paquetes/abc/fotos/3'), isFalse);
    });

    test('has no route for a package whose id is not a number', () {
      expect(hasRoute(router, '/paquetes/abc'), isFalse);
      expect(hasRoute(router, '/paquetes/8a'), isFalse);
      expect(hasRoute(router, '/paquetes/abc/fotos'), isFalse);
    });

    test('has a route for a reservation, and none when its id is not a '
        'number or for anything under it', () {
      expect(hasRoute(router, '/mis-reservas/41'), isTrue);
      expect(hasRoute(router, '/mis-reservas/abc'), isFalse);
      expect(hasRoute(router, '/mis-reservas/41/x'), isFalse);
    });

    test('has a route for a reservation of the administration, and none when '
        'its id is not a number or for anything under it', () {
      expect(hasRoute(router, AppRoutes.adminReservation(41)), isTrue);
      expect(hasRoute(router, '/admin/reservas/abc'), isFalse);
      expect(hasRoute(router, '/admin/reservas/41/x'), isFalse);
    });

    test('has no route for the packages without an id', () {
      expect(hasRoute(router, AppRoutes.packages), isFalse);
    });

    test('has no route for an address nobody registered', () {
      expect(hasRoute(router, '/no-existe'), isFalse);
      expect(hasRoute(router, '/admin/no-existe'), isFalse);
    });
  });
}
