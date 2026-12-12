import 'dart:convert';

import 'package:german_app/models/quote.dart';
import 'package:http/http.dart' as http;

/// Exception thrown when fetching a German quote from the API fails.
class QuoteApiException implements Exception {
  final String message;

  const QuoteApiException(this.message);

  @override
  String toString() => message;
}

/// Fetches German-language quotes from the public Zitat Service REST API.
class QuoteApiService {
  static final Uri _quoteEndpoint =
      Uri.parse('https://api.zitat-service.de/v1/quote?language=de');

  final http.Client _client;
  final bool _ownsClient;

  QuoteApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  Future<Quote> fetchRandomGermanQuote() async {
    try {
      final response = await _client.get(
        _quoteEndpoint,
        headers: const {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw const QuoteApiException('No internet connection.');
      }

      final decodedBody = utf8.decode(response.bodyBytes);
      final jsonMap = jsonDecode(decodedBody);

      if (jsonMap is! Map<String, dynamic>) {
        throw const QuoteApiException('No internet connection.');
      }

      final quote = Quote.fromJson(jsonMap);

      if (quote.text.isEmpty) {
        throw const QuoteApiException('No internet connection.');
      }

      return quote;
    } catch (_) {
      throw const QuoteApiException('No internet connection.');
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
