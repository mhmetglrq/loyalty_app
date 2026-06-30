import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DeveloperPanel extends StatelessWidget {
  const DeveloperPanel({
    super.key,
    this.onMockScan,
    this.onMockLocation,
    this.onClearCache,
  });

  final VoidCallback? onMockScan;
  final VoidCallback? onMockLocation;
  final VoidCallback? onClearCache;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const SizedBox.shrink();
    }

    return Material(
      color: AppColors.background.withValues(alpha: 0),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Developer panel',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: onMockScan,
                      child: const Text('Trigger mock scan'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: onMockLocation,
                      child: const Text('Trigger mock location'),
                    ),
                    if (onClearCache != null) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: onClearCache,
                        child: const Text('Clear local cache'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
