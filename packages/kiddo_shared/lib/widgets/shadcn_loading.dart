import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class ShadcnLoading extends StatelessWidget {
  final String? message;

  const ShadcnLoading({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          if (message != null) ...[
            const SizedBox(height: KidTokens.space4),
            Text(
              message!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}
