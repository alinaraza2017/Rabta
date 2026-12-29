import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../errors/app_exception.dart';
import '../errors/exception_mapper.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.color,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.textSecondary),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _StateMessage(
    icon: icon,
    color: context.colors.primary,
    title: title,
    message: message,
    action: actionLabel == null
        ? null
        : AppButton(label: actionLabel!, onPressed: onAction),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final mapped = mapException(error);
    return _StateMessage(
      icon: mapped is NetworkException
          ? Icons.wifi_off_outlined
          : Icons.error_outline,
      color: context.colors.error,
      title: mapped.message,
      action: onRetry == null
          ? null
          : AppButton.secondary(
              label: 'Retry',
              icon: Icons.refresh,
              onPressed: onRetry,
            ),
    );
  }
}

/// Shimmering placeholder list.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({super.key, this.items = 6, this.itemHeight = 84});

  final int items;
  final double itemHeight;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            colors: [c.border, c.surface, c.border],
            stops: const [0.3, 0.5, 0.7],
            begin: Alignment(-2 + _controller.value * 4, 0),
            end: Alignment(_controller.value * 4, 0),
          ).createShader(rect),
          child: child,
        ),
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: widget.items,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) => Container(
            height: widget.itemHeight,
            decoration: BoxDecoration(
              color: c.border,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders loading / error / data for an [AsyncValue] the same way everywhere.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.loading = const LoadingSkeleton(),
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final Widget loading;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnReload: true,
    data: data,
    error: (e, _) => ErrorView(error: e, onRetry: onRetry),
    loading: () => loading,
  );
}
