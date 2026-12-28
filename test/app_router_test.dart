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

    group('the profile', () {
      test('opens the entry without a session', () {
        expect(redirectFor(AppRoutes.profile), AppRoutes.home);
      });

      test('stays with a session', () {
        expect(redirectFor(AppRoutes.profile, signedIn: true), isNull);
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
  });

  group('the addresses of a package', () {
    test('carry its id', () {
      expect(AppRoutes.package(8), '/paquetes/8');
      expect(AppRoutes.packagePhotos(8), '/paquetes/8/fotos');
    });

    test('carry the number of a photo, counted from 1', () {
      expect(AppRoutes.packagePhoto(8, 3), '/paquetes/8/fotos/3');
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
        '${AppRoutes.emailVerification}?token=abc',
        AppRoutes.profile,
        AppRoutes.admin,
        AppRoutes.adminPackages,
        AppRoutes.adminUsers,
      ];

      for (final address in addresses) {
        expect(hasRoute(router, address), isTrue, reason: address);
      }
    });

    test('has a route for the link the verification e-mail carries', () {
      // The backend writes this address in the e-mail: it is the contract.
      expect(hasRoute(router, '/usuarios/verificar-email?token=abc'), isTrue);
    });

    test('has a route for a package and for its photos', () {
      expect(hasRoute(router, '/paquetes/8'), isTrue);
      expect(hasRoute(router, '/paquetes/8/fotos'), isTrue);
    });

    test('has a route for one photo of a package', () {
      expect(hasRoute(router, '/paquetes/8/fotos/3'), isTrue);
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

    test('has no route for the packages without an id', () {
      expect(hasRoute(router, AppRoutes.packages), isFalse);
    });

    test('has no route for an address nobody registered', () {
      expect(hasRoute(router, '/no-existe'), isFalse);
      expect(hasRoute(router, '/admin/no-existe'), isFalse);
    });
  });
}
