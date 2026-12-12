import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/state/app_scope.dart';

/// Displays a German-language quote fetched asynchronously from the quote API.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.maybeOf(context)?.quoteController;
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final quote = controller.quote;
        final isLoading = controller.isLoading;
        final errorMessage = controller.errorMessage;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.imageBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.card,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.format_quote,
                        color: AppColors.appBar,
                        size: 22,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Zitat des Tages',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.appBar,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'New quote',
                    onPressed: isLoading ? null : controller.fetchQuote,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.appBar,
                            ),
                          )
                        : const Icon(
                            Icons.refresh,
                            color: AppColors.appBar,
                            size: 22,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (isLoading && quote == null)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: CircularProgressIndicator(
                      color: AppColors.appBar,
                    ),
                  ),
                )
              else if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              else if (quote != null) ...[
                Text(
                  '„${quote.text}“',
                  style: const TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: AppColors.appBar,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '— ${quote.author}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.appBar,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ] else
                const Text(
                  'Tap refresh to load a German quote.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.appBar,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
