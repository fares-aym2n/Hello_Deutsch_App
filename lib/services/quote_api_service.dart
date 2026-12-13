import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:german_app/models/quote.dart';

class QuoteService {
  Future<Quote> getQuote() async {
    final response = await http.get(
      Uri.parse(
        'https://api.zitat-service.de/v1/quote?language=de',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load quote');
    }

    final data = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    return Quote.fromJson(data);
  }
}
