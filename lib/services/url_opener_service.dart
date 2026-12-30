import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an address outside the application: a page in a new tab on the web
/// and in the browser on Android (ADR-0006), and an e-mail address or a
/// phone in the program the device has for them.
///
/// It is the only class that imports `url_launcher`, so a screen gets it as
/// any other service and a test replaces it with a double.
class UrlOpenerService {
  /// Opens [url] outside the application and says whether it was opened.
  ///
  /// The address is handed over as it came: nothing in it is read, added or
  /// taken away. A browser only opens a tab while the tap that asked for it
  /// is being handled, so this is called from a tap and with nothing awaited
  /// before it. When the tab is blocked, or the address cannot be opened,
  /// the answer is `false`: the caller says so and lets the person try
  /// again.
  Future<bool> open(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (e) {
      debugPrint('Error in UrlOpenerService (open): $e');
      return false;
    }
  }

  /// Hands [url] to the program the device has for its scheme, and says
  /// whether it was handed over: a `mailto:` address to the mail program and
  /// a `tel:` one to the dialer.
  ///
  /// Unlike [open], it names no window: these addresses are not a page to
  /// show in a new tab. Without a name, the web side of the package picks
  /// the target itself, which in Safari is the window the application is in;
  /// a name would override that choice. When nothing can take the address
  /// the answer is `false`.
  Future<bool> openContact(String url) async {
    try {
      return await launchUrl(Uri.parse(url));
    } catch (e) {
      debugPrint('Error in UrlOpenerService (openContact): $e');
      return false;
    }
  }
}
