import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_indicator.dart';

/// Standard, reusable widget for handling Riverpod [AsyncValue] states across screens.
///
/// Features:
/// - Initial loading displays [loading] widget or standard [LoadingIndicator].
/// - Preserves content during pull-to-refresh without full-screen flicker (`skipLoadingOnRefresh: true`).
/// - Converts raw errors to friendly [AppFailure] and renders [ErrorView] with a retry button.
/// - Supports custom [emptyChecker] and [empty] view when data is valid but collection is empty.
class AsyncStateView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final Future<void> Function()? onRetry;
  final Widget? loading;
  final Widget Function(Object error, StackTrace? stackTrace)? error;
  final bool Function(T data)? emptyChecker;
  final Widget? empty;

  const AsyncStateView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loading,
    this.error,
    this.emptyChecker,
    this.empty,
  });

  @override
  Widget build(BuildContext context) {
    // When loading with no cached data (initial load or retrying from an error),
    // show this screen's own loading view even if the controller uses
    // copyWithPrevious(state) or ref.invalidateSelf().
    // Pull-to-refresh from loaded data (value.hasValue == true) still keeps content visible.
    if (value.isLoading && !value.hasValue) {
      return loading ?? const LoadingIndicator();
    }

    return value.when(
      skipLoadingOnRefresh: true,
      data: (data) {
        if (emptyChecker != null && emptyChecker!(data)) {
          return empty ??
              EmptyView(
                action: onRetry != null
                    ? TextButton(
                        onPressed: onRetry,
                        child: const Text('Refresh'),
                      )
                    : null,
              );
        }
        return builder(data);
      },
      loading: () => loading ?? const LoadingIndicator(),
      error: (err, stack) {
        if (error != null) {
          return error!(err, stack);
        }
        final failure = AppFailure.from(err);
        final bool isOffline =
            failure is NetworkFailure || failure is TimeoutFailure;
        return ErrorView(
          title: isOffline
              ? 'You are currently offline'
              : 'Something went wrong',
          message: failure.message,
          showOfflineButton: isOffline,
          onRetry: onRetry != null ? () => onRetry!() : null,
        );
      },
    );
  }
}
