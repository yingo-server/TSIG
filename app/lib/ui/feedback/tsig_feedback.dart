/// MD3E feedback helpers: SnackBars, dialogs, bottom sheets, loading overlays.
library;

import 'package:material_ui/material_ui.dart';

import '../foundation/tsig_buttons.dart';
import '../foundation/tsig_surface.dart';
import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

void showTsigSnack(
  BuildContext context,
  String message, {
  TsigTone tone = TsigTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final roles = TsigTones.of(context, tone);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: duration,
      content: Row(
        children: [
          Icon(
            switch (tone) {
              TsigTone.success => Icons.check_circle_outline,
              TsigTone.danger => Icons.error_outline,
              TsigTone.warning => Icons.warning_amber_rounded,
              _ => Icons.info_outline,
            },
            color: roles.container,
            size: TsigSizes.iconMd,
          ),
          TsigSpace.hMd,
          Expanded(child: Text(message)),
        ],
      ),
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
    ),
  );
}

void showTsigSuccess(BuildContext context, String message) => showTsigSnack(context, message, tone: TsigTone.success);
void showTsigError(BuildContext context, String message) => showTsigSnack(context, message, tone: TsigTone.danger);

/// Confirmation dialog with MD3E 28dp shape and expressive buttons.
Future<bool?> showTsigConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = '确定',
  String cancelLabel = '取消',
  bool destructive = false,
  IconData? icon,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;
      return AlertDialog(
        icon: icon == null
            ? null
            : Icon(icon, color: destructive ? scheme.error : scheme.primary, size: TsigSizes.iconLg),
        title: Text(title),
        content: Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}

/// Generic message dialog with a single "好" action.
Future<void> showTsigMessageDialog(
  BuildContext context, {
  required String title,
  required Widget content,
  String actionLabel = '好',
  IconData? icon,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        icon: icon == null ? null : Icon(icon, size: TsigSizes.iconLg, color: Theme.of(ctx).colorScheme.primary),
        title: Text(title),
        content: SingleChildScrollView(child: content),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(actionLabel),
          ),
        ],
      );
    },
  );
}

/// Bottom sheet with a consistent MD3E header and scrollable body.
Future<T?> showTsigSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    showDragHandle: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return FractionallySizedBox(
        heightFactor: 0.92,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(TsigSpace.xl, TsigSpace.xs, TsigSpace.md, TsigSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: theme.textTheme.headlineSmallEmphasized),
                        if (subtitle != null) ...[
                          TsigSpace.vXs,
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(child: Builder(builder: builder)),
          ],
        ),
      );
    },
  );
}

/// Blocking loading dialog with an MD3E LoadingIndicator.
Future<void> showTsigLoadingDialog(BuildContext context, {String label = '处理中…'}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return AlertDialog(
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: TsigSpace.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LoadingIndicator.contained(),
              TsigSpace.hLg,
              Flexible(child: Text(label, style: theme.textTheme.bodyLarge)),
            ],
          ),
        ),
      );
    },
  );
}

/// Small inline alert used inside forms and panels.
class TsigInlineAlert extends StatelessWidget {
  final String message;
  final String? title;
  final TsigTone tone;
  final IconData? icon;
  final Widget? action;

  const TsigInlineAlert({
    super.key,
    required this.message,
    this.title,
    this.tone = TsigTone.info,
    this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return TsigBanner(message: message, title: title, tone: tone, icon: icon, action: action);
  }
}

/// MD3E-like expiring toast built on SnackBar but with a tone container.
void showTsigActionSnack(
  BuildContext context, {
  required String message,
  required String actionLabel,
  required VoidCallback onAction,
  TsigTone tone = TsigTone.info,
}) {
  showTsigSnack(context, message, tone: tone, actionLabel: actionLabel, onAction: onAction);
}
