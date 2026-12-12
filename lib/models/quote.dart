/// Represents a German-language quote displayed on the Home screen.
class Quote {
  final String text;
  final String author;
  final bool isFallback;

  const Quote({
    required this.text,
    required this.author,
    this.isFallback = false,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    final quoteText = (json['quote'] as String? ?? '').trim();
    final authorName = (json['authorName'] as String? ?? '').trim();
    return Quote(
      text: quoteText,
      author: authorName.isEmpty ? 'Unbekannt' : authorName,
      isFallback: false,
    );
  }
}
