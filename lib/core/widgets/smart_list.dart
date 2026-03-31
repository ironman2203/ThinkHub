import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Smart list widget with loading, empty, and error states
class SmartList<T> extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final IconData emptyIcon;
  final VoidCallback? onRetry;
  final VoidCallback? onRefresh;

  const SmartList({
    super.key,
    required this.isLoading,
    this.errorMessage,
    required this.items,
    required this.itemBuilder,
    this.emptyMessage = 'No items found',
    this.emptyIcon = Icons.inbox_outlined,
    this.onRetry,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: ThinkHubTokens.spacingMd),
            Text(
              'Loading...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ThinkHubTokens.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }

    // Error state
    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(ThinkHubTokens.spacingXl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: ThinkHubTokens.error,
              ),
              const SizedBox(height: ThinkHubTokens.spacingMd),
              Text(
                'Oops! Something went wrong',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ThinkHubTokens.spacingSm),
              Text(
                errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ThinkHubTokens.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: ThinkHubTokens.spacingLg),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Empty state
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(ThinkHubTokens.spacingXl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                emptyIcon,
                size: 64,
                color: ThinkHubTokens.textHint,
              ),
              const SizedBox(height: ThinkHubTokens.spacingMd),
              Text(
                emptyMessage,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ThinkHubTokens.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Content with optional pull-to-refresh
    final listView = ListView.builder(
      padding: const EdgeInsets.all(ThinkHubTokens.spacingMd),
      itemCount: items.length,
      itemBuilder: (context, index) => itemBuilder(context, items[index]),
    );

    if (onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () async {
          onRefresh!();
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: listView,
      );
    }

    return listView;
  }
}
