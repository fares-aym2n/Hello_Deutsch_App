import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/state/app_scope.dart';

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
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.imageBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Zitat des Tages',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.appBar,
                    ),
                  ),
                  IconButton(
                    onPressed:
                        controller.isLoading ? null : controller.fetchQuote,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (controller.isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                )
              else if (controller.errorMessage != null)
                Text(
                  controller.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                )
              else if (controller.quote != null) ...[
                Text(
                  '„${controller.quote!.text}“',
                  style: const TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: AppColors.appBar,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '— ${controller.quote!.author}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.appBar,
                  ),
                ),
              ] else
                const Text('Tap refresh to load a German quote.'),
            ],
          ),
        );
      },
    );
  }
}
