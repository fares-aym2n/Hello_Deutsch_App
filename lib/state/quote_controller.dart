import 'package:flutter/foundation.dart';
import 'package:german_app/models/quote.dart';
import 'package:german_app/services/quote_api_service.dart';

class QuoteController extends ChangeNotifier {
  final QuoteService _service = QuoteService();

  Quote? quote;
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchQuote() async {
    isLoading = true;
    errorMessage = null;
    quote = null;
    notifyListeners();

    try {
      quote = await _service.getQuote();
    } catch (e) {
      errorMessage = 'Unable to load quote. Please try again.';
    }

    isLoading = false;
    notifyListeners();
  }
}
