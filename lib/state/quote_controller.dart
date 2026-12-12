import 'package:flutter/foundation.dart';
import 'package:german_app/models/quote.dart';
import 'package:german_app/repositories/quote_repository.dart';

class QuoteController extends ChangeNotifier {
  final QuoteRepository _repository;

  Quote? _quote;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  QuoteController(this._repository);

  Quote? get quote => _quote;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchQuote() async {
    if (_isLoading) return;

    _isLoading = true;
    _quote = null;
    _errorMessage = null;
    _safeNotify();

    try {
      final result = await _repository.getGermanQuote();

      _errorMessage = result.errorMessage;

      // Never display a fallback quote when an error occurs.
      _quote = _errorMessage == null ? result.quote : null;
    } catch (_) {
      _quote = null;
      _errorMessage = 'Unable to load quote right now.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
