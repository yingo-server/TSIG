/// MD3E layout & navigation primitives.
library;

import 'package:material_ui/material_ui.dart';

import '../foundation/tsig_buttons.dart';
import '../foundation/tsig_surface.dart';
import '../tokens/tsig_tokens.dart';
import '../tokens/tsig_tones.dart';

/// Standard page scaffold with a Material 3 app bar and optional FAB.
class TsigPageScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Widget? floatingActionButton;
  final bool showBack;
  final bool centerTitle;
  final bool resizeToAvoidBottomInset;
  final Widget? bottom;

  const TsigPageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.body,
    this.floatingActionButton,
    this.showBack = true,
    this.centerTitle = false,
    this.resizeToAvoidBottomInset = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: showBack ? const BackButton() : null,
        automaticallyImplyLeading: showBack,
        centerTitle: centerTitle,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
        actions: actions,
        bottom: bottom == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: bottom!,
              ),
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}

/// Center content at a max width and apply adaptive page padding.
class TsigContentFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final bool applyPadding;
  final bool scrollable;
  final ScrollController? controller;

  const TsigContentFrame({
    super.key,
    required this.child,
    this.maxWidth = TsigSizes.contentMax,
    this.applyPadding = true,
    this.scrollable = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final size = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    final padded = Padding(
      padding: applyPadding ? TsigInsets.page(size) : EdgeInsets.zero,
      child: child,
    );
    final framed = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padded,
      ),
    );
    if (!scrollable) return framed;
    return SingleChildScrollView(controller: controller, child: framed);
  }
}

/// Adaptive builder exposing the MD3 window size class.
class TsigResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, TsigWindowSize size) builder;

  const TsigResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => builder(context, TsigBreakpoints.of(constraints.maxWidth)),
    );
  }
}

/// Page header used inside tab bodies and sheet contents.
class TsigPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final bool dense;

  const TsigPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: dense ? TsigSpace.sm : TsigSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading!, TsigSpace.hMd],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: dense ? theme.textTheme.titleLargeEmphasized : theme.textTheme.headlineSmallEmphasized,
                ),
                if (subtitle != null) ...[
                  TsigSpace.vXs,
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            TsigSpace.hMd,
            Wrap(spacing: TsigSpace.sm, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
          ],
        ],
      ),
    );
  }
}

/// Simple breadcrumb trail for nested tools and documents.
class TsigBreadcrumbs extends StatelessWidget {
  final List<String> items;
  final ValueChanged<int>? onTap;

  const TsigBreadcrumbs({super.key, required this.items, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Icon(Icons.chevron_right, size: TsigSizes.iconSm, color: scheme.onSurfaceVariant),
            InkWell(
              borderRadius: TsigShapes.rSm,
              onTap: onTap == null || i == items.length - 1 ? null : () => onTap!(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: TsigSpace.xs, vertical: TsigSpace.xxs),
                child: Text(
                  items[i],
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: i == items.length - 1 ? scheme.onSurface : scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A two-pane responsive split: side panel + main content.
class TsigSplitPane extends StatelessWidget {
  final Widget primary;
  final Widget secondary;
  final double panelWidth;
  final bool panelFirst;
  final bool topAligned;

  const TsigSplitPane({
    super.key,
    required this.primary,
    required this.secondary,
    this.panelWidth = TsigSizes.sidePanel,
    this.panelFirst = true,
    this.topAligned = true,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      SizedBox(width: panelWidth, child: single(primary)),
      const VerticalDivider(width: 1),
      Expanded(child: single(secondary)),
    ];
    return Row(
      crossAxisAlignment: topAligned ? CrossAxisAlignment.start : CrossAxisAlignment.stretch,
      children: panelFirst ? children : children.reversed.toList(),
    );
  }

  Widget single(Widget child) => child;
}

/// Section wrapper for scrollable tab content with consistent padding.
class TsigTabBody extends StatelessWidget {
  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;

  const TsigTabBody({super.key, required this.children, this.controller, this.padding});

  @override
  Widget build(BuildContext context) {
    final size = TsigBreakpoints.of(MediaQuery.sizeOf(context).width);
    return SingleChildScrollView(
      controller: controller,
      padding: padding ?? TsigInsets.page(size),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: TsigSizes.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) TsigSpace.vLg,
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom action bar for sheets and editors.
class TsigBottomActionBar extends StatelessWidget {
  final List<Widget> actions;
  final Widget? leading;
  final bool compact;

  const TsigBottomActionBar({
    super.key,
    required this.actions,
    this.leading,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? TsigSpace.md : TsigSpace.lg,
        vertical: compact ? TsigSpace.sm : TsigSpace.md,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (leading != null) ...[leading!, TsigSpace.hMd],
            Expanded(
              child: Wrap(
                spacing: TsigSpace.sm,
                runSpacing: TsigSpace.sm,
                alignment: WrapAlignment.end,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty scroll placeholder for future virtualization (MD3E native list).
class TsigListSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> rows;
  final Widget? footer;

  const TsigListSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.rows,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return TsigSectionCard(
      title: title,
      subtitle: subtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TsigListCard(children: rows),
          if (footer != null) ...[TsigSpace.vMd, footer!],
        ],
      ),
    );
  }
}

/// Tone-tinted icon container used by page headers and tool tiles.
class TsigIconBox extends StatelessWidget {
  final IconData icon;
  final TsigTone tone;
  final double size;
  final bool filled;

  const TsigIconBox({
    super.key,
    required this.icon,
    this.tone = TsigTone.neutral,
    this.size = 44,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final roles = TsigTones.of(context, tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? roles.accent : roles.container,
        borderRadius: TsigShapes.rMd,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.48, color: filled ? roles.onAccent : roles.onContainer),
    );
  }
}

/// Small tonal icon button with a label shown in toolbars.
class TsigToolbarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;

  const TsigToolbarAction({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return TsigOutlinedButton(icon: icon, label: label, onPressed: onPressed, size: TsigButtonSize.small);
    }
    return TsigFilledButton(icon: icon, label: label, onPressed: onPressed, size: TsigButtonSize.small, tonal: true);
  }
}
