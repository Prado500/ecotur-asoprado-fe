import 'package:flutter/foundation.dart';
import '../services/user_service.dart';

/// The two legal texts the API serves to anyone, with or without a session.
enum LegalText {
  /// The terms and conditions.
  terms('Términos y condiciones'),

  /// The policy on the handling of personal data.
  privacyPolicy('Política de privacidad');

  const LegalText(this.title);

  /// What the person reads as its name, wherever it is linked or shown.
  final String title;
}

/// State of the sheet that shows one [LegalText]: the text as the API gives
/// it, or why it is not here.
///
/// The version the API sends with it is not kept: only accepting a text, at
/// the sign-up, needs it.
class LegalTextViewModel extends ChangeNotifier {
  /// Creates the state of [legalText], with nothing asked for yet.
  LegalTextViewModel(this._userService, this.legalText);

  /// What is said when the API gave no message of its own.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  final UserService _userService;

  /// Which of the two texts it is about.
  final LegalText legalText;

  String? _text;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  /// The text, plain and with a blank line between paragraphs, or `null`
  /// while it is not here.
  String? get text => _text;

  /// Whether the text is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the text, or `null`.
  String? get errorMessage => _errorMessage;

  /// Asks the API for the text. It is also how a failure is tried again; it
  /// does nothing while a request runs or once the text is here.
  Future<void> load() async {
    if (_isLoading || _text != null) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    final result = await switch (legalText) {
      LegalText.terms => _userService.fetchTerms(),
      LegalText.privacyPolicy => _userService.fetchPrivacyPolicy(),
    };

    final data = result['data'];
    final text = data is Map ? data['text']?.toString() ?? '' : '';
    if (result['success'] == true && text.isNotEmpty) {
      _text = text;
    } else {
      _errorMessage = result['message']?.toString() ?? _unreadableAnswer;
    }
    _isLoading = false;
    _notify();
  }

  /// Tells the listeners, unless the sheet is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
