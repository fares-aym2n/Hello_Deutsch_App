import 'package:german_app/models/quote.dart';
import 'package:german_app/services/quote_api_service.dart';

/// Encapsulates a fetched [Quote] along with an optional non-fatal error notice.
class QuoteResult {
  final Quote quote;
  final String? errorMessage;

  const QuoteResult({
    required this.quote,
    this.errorMessage,
  });
}

/// Repository retrieving German quotes from [QuoteApiService] with safe fallbacks.
class QuoteRepository {
  static const List<Quote> _fallbackQuotes = [
    Quote(
      text: 'Übung macht den Meister.',
      author: 'Deutsches Sprichwort',
      isFallback: true,
    ),
    Quote(
      text: 'Wer fremde Sprachen nicht kennt, weiß nichts von seiner eigenen.',
      author: 'Johann Wolfgang von Goethe',
      isFallback: true,
    ),
    Quote(
      text: 'Aller Anfang ist schwer.',
      author: 'Deutsches Sprichwort',
      isFallback: true,
    ),
  ];

  final QuoteApiService _apiService;
  int _fallbackIndex = 0;

  QuoteRepository(this._apiService);

  Future<QuoteResult> getGermanQuote() async {
    try {
      final quote = await _apiService.fetchRandomGermanQuote();
      return QuoteResult(quote: quote);
    } on QuoteApiException catch (e) {
      return QuoteResult(
        quote: _nextFallbackQuote(),
        errorMessage: e.message,
      );
    } catch (_) {
      return QuoteResult(
        quote: _nextFallbackQuote(),
        errorMessage: 'Unable to load quote right now.',
      );
    }
  }

  Quote _nextFallbackQuote() {
    final quote = _fallbackQuotes[_fallbackIndex % _fallbackQuotes.length];
    _fallbackIndex++;
    return quote;
  }

  void dispose() {
    _apiService.dispose();
  }
}
