/// TSIG toolbox registry and scaffold (MD3E).
library;

import 'package:material_ui/material_ui.dart';

import '../../view/foundation/tsig_buttons.dart';
import '../../view/foundation/tsig_surface.dart';
import '../../view/layout/tsig_layout.dart';
import '../../view/tokens/tsig_tokens.dart';
import '../../view/tokens/tsig_tones.dart';

class TsigToolEntry {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final TsigTone tone;
  final List<String> keywords;
  final WidgetBuilder builder;

  const TsigToolEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    this.tone = TsigTone.primary,
    this.keywords = const [],
    required this.builder,
  });

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

class TsigToolScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final TsigTone tone;
  final List<Widget> actions;
  final Widget child;
  final double maxWidth;

  const TsigToolScaffold({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.icon,
    this.tone = TsigTone.primary,
    this.actions = const [],
    required this.child,
    this.maxWidth = 1040,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roles = TsigTones.of(context, tone);
    return TsigPageScaffold(
      title: title,
      subtitle: subtitle,
      actions: actions,
      body: TsigContentFrame(
        maxWidth: maxWidth,
        scrollable: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TsigPageHeader(
              title: title,
              subtitle: subtitle,
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: roles.container, borderRadius: TsigShapes.rLg),
                alignment: Alignment.center,
                child: Icon(icon, size: TsigSizes.iconLg, color: roles.onContainer),
              ),
            ),
            child,
            TsigSpace.vXl,
            Row(
              children: [
                Icon(Icons.verified_outlined, size: TsigSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                TsigSpace.hSm,
                Expanded(
                  child: Text(
                    'TSIG 工具箱 · MD3E · 数据保存在本机',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A compact tool intro card used at the top of tool pages.
class TsigToolIntro extends StatelessWidget {
  final String text;
  final List<(String, TsigTone)> chips;

  const TsigToolIntro({super.key, required this.text, this.chips = const []});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TsigCard(
      variant: TsigCardVariant.outlined,
      padding: const EdgeInsets.all(TsigSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline, size: TsigSizes.iconSm, color: theme.colorScheme.primary),
              TsigSpace.hSm,
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...[
            TsigSpace.vMd,
            Wrap(
              spacing: TsigSpace.sm,
              runSpacing: TsigSpace.sm,
              children: [for (final c in chips) TsigPill(c.$1, tone: c.$2)],
            ),
          ],
        ],
      ),
    );
  }
}

/// Small helper to render a section of action buttons under a tool.
class TsigToolFooter extends StatelessWidget {
  final List<Widget> actions;
  const TsigToolFooter({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return TsigButtonBar(children: actions);
  }
}

/// A data row in tool result lists.
class TsigResultRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final TsigTone tone;
  final String? detail;

  const TsigResultRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.tone = TsigTone.neutral,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roles = TsigTones.of(context, tone);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TsigSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: TsigSizes.iconSm, color: roles.accent),
            TsigSpace.hSm,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                if (detail != null) Text(detail!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          TsigSpace.hMd,
          Flexible(
            child: SelectableText(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLargeEmphasized,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card that groups several [TsigResultRow]s with dividers.
class TsigResultCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> rows;
  final Widget? trailing;

  const TsigResultCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.rows,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return TsigSectionCard(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            rows[i],
          ],
        ],
      ),
    );
  }
}
