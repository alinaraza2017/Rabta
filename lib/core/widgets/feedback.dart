import 'package:material_ui/material_ui.dart';

import '../errors/app_exception.dart';
import '../errors/result.dart';
import '../theme/app_colors.dart';

extension Feedback on BuildContext {
  void showSuccess(String message) => _snack(message, colors.success);

  void showError(AppException error, {VoidCallback? onRetry}) =>
      _snack(error.message, colors.error, onRetry: onRetry);

  void _snack(String message, Color color, {VoidCallback? onRetry}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          persist: false,
          action: onRetry == null
              ? null
              : SnackBarAction(label: 'Retry', onPressed: onRetry),
        ),
      );
  }

  /// Shows [success] or the failure message. Returns true on success.
  bool report<T>(Result<T> result, {String? success, VoidCallback? onRetry}) =>
      result.when(
        success: (_) {
          if (success != null) showSuccess(success);
          return true;
        },
        failure: (e) {
          showError(e, onRetry: onRetry);
          return false;
        },
      );
}

/// Error text inside bottom sheets, where a snackbar would be covered.
class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(Icons.error_outline, size: 18, color: context.colors.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message!,
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            ],
          ),
        );
}
