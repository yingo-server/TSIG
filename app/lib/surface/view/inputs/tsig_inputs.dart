/// MD3E input components: text fields, dropdowns, sliders, switches, chips.
library;

import 'package:material_ui/material_ui.dart';

import '../foundation/tsig_surface.dart';
import '../motion/tsig_motion.dart';
import '../tokens/tsig_tokens.dart';

class TsigTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final int? minLines;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;

  const TsigTextField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofocus: autofocus,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        helperText: helper,
        errorText: errorText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: TsigSizes.iconSm),
        suffixIcon: suffix,
      ),
    );
    if (label.trim().isEmpty) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 固定标签在输入框上方：不依赖浮动标签动画，长文本/大字号不会压边或裁切。
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: errorText != null ? scheme.error : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        TsigSpace.vXs,
        field,
      ],
    );
  }
}

class TsigSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final List<Widget> trailing;

  const TsigSearchField({
    super.key,
    required this.controller,
    this.hint = '搜索',
    this.onChanged,
    this.onClear,
    this.trailing = const [],
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SearchBar(
      controller: controller,
      hintText: hint,
      leading: const Icon(Icons.search),
      trailing: [
        if (controller.text.isNotEmpty && onClear != null)
          IconButton(
            tooltip: '清空',
            onPressed: onClear,
            icon: const Icon(Icons.close),
          ),
        ...trailing,
      ],
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      constraints: const BoxConstraints(minHeight: TsigSizes.field),
      onChanged: onChanged,
    );
  }
}

/// Slider row with a label and formatted value.
class TsigSliderField extends StatelessWidget {
  final String label;
  final String? helper;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final bool enabled;
  final Widget? leading;

  const TsigSliderField({
    super.key,
    required this.label,
    this.helper,
    required this.value,
    required this.min,
    required this.max,
    this.divisions = 100,
    required this.format,
    required this.onChanged,
    this.enabled = true,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (leading != null) ...[leading!, TsigSpace.hSm],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: theme.textTheme.bodyMedium),
                  if (helper != null)
                    Text(helper!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm, vertical: TsigSpace.xxs),
              decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: TsigShapes.rSm),
              child: Text(
                format(value),
                style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions > 0 ? divisions : null,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}

/// Numeric field that keeps its controller in sync and reports parsed doubles.
class TsigNumberField extends StatefulWidget {
  final String label;
  final double value;
  final String? hint;
  final String? helper;
  final double? min;
  final double? max;
  final String Function(double)? format;
  final ValueChanged<double> onChanged;
  final IconData? prefixIcon;
  final bool enabled;

  const TsigNumberField({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.helper,
    this.min,
    this.max,
    this.format,
    required this.onChanged,
    this.prefixIcon,
    this.enabled = true,
  });

  @override
  State<TsigNumberField> createState() => _TsigNumberFieldState();
}

class _TsigNumberFieldState extends State<TsigNumberField> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _text(widget.value));
  }

  @override
  void didUpdateWidget(covariant TsigNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value - widget.value).abs() > 0.0001 && _controller.text != _text(widget.value)) {
      _controller.text = _text(widget.value);
    }
  }

  String _text(double v) => widget.format?.call(v) ?? v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);

  void _commit(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null) {
      setState(() => _error = '请输入数字');
      return;
    }
    if (widget.min != null && parsed < widget.min!) {
      setState(() => _error = '不能小于 ${widget.min}');
      return;
    }
    if (widget.max != null && parsed > widget.max!) {
      setState(() => _error = '不能大于 ${widget.max}');
      return;
    }
    if (_error != null) setState(() => _error = null);
    widget.onChanged(parsed);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helper,
        errorText: _error,
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon, size: TsigSizes.iconSm),
      ),
      onChanged: (v) {
        if (double.tryParse(v.trim()) != null) _commit(v);
      },
      onSubmitted: _commit,
    );
  }
}

/// Dropdown field with MD3E input decoration and a flat dropdown menu.
class TsigDropdownField<T> extends StatelessWidget {
  final String label;
  final String? helper;
  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T>? onChanged;
  final bool enabled;
  final IconData? icon;

  const TsigDropdownField({
    super.key,
    required this.label,
    this.helper,
    required this.value,
    required this.items,
    required this.labelOf,
    this.onChanged,
    this.enabled = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        enabled: enabled,
        prefixIcon: icon == null ? null : Icon(icon, size: TsigSizes.iconSm),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: items.contains(value) ? value : null,
          isDense: true,
          isExpanded: true,
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: enabled && onChanged != null
              ? (v) {
                  if (v != null) onChanged!(v);
                }
              : null,
        ),
      ),
    );
  }
}

/// Switch row in a card with title, subtitle and optional leading icon.
class TsigSwitchField extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  const TsigSwitchField({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm),
      title: Text(title, style: theme.textTheme.bodyLargeEmphasized),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      secondary: icon == null ? null : Icon(icon),
      value: value,
      onChanged: onChanged,
    );
  }
}

class TsigCheckboxField extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool?>? onChanged;

  const TsigCheckboxField({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CheckboxListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: TsigSpace.sm),
      title: Text(title, style: theme.textTheme.bodyMedium),
      subtitle: subtitle == null ? null : Text(subtitle!, style: theme.textTheme.bodySmall),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// MD3E segmented control.
class TsigSegmentedField<T> extends StatelessWidget {
  final List<(T, String, IconData?)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expanded;

  const TsigSegmentedField({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = SegmentedButton<T>(
      segments: [
        for (final o in options)
          ButtonSegment<T>(
            value: o.$1,
            label: Text(o.$2),
            icon: o.$3 == null ? null : Icon(o.$3),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (set) {
        if (set.isNotEmpty) onChanged(set.first);
      },
      showSelectedIcon: false,
      emptySelectionAllowed: false,
    );
    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

/// Wrap of FilterChips with multi-select state.
class TsigFilterChipBar<T> extends StatelessWidget {
  final List<(T, String)> options;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final bool showCheckmark;

  const TsigFilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.showCheckmark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: TsigSpace.sm,
      runSpacing: TsigSpace.sm,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option.$2),
            selected: selected.contains(option.$1),
            showCheckmark: showCheckmark,
            onSelected: (on) {
              final next = Set<T>.of(selected);
              if (on) {
                next.add(option.$1);
              } else {
                next.remove(option.$1);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

/// Form section with a title and grouped fields inside a card.
class TsigFormSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Widget> children;

  const TsigFormSection({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return TsigSectionCard(
      title: title,
      subtitle: subtitle,
      leading: icon == null
          ? null
          : Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: TsigShapes.rMd,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: TsigSizes.iconSm, color: Theme.of(context).colorScheme.onSecondaryContainer),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) TsigSpace.vMd,
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A tone-colored selectable row used by pickers and settings.
class TsigChoiceTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  const TsigChoiceTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TsigPressable(
      onTap: onTap,
      borderRadius: TsigShapes.rMd,
      child: AnimatedContainer(
        duration: TsigDurations.fast,
        padding: const EdgeInsets.all(TsigSpace.md),
        decoration: BoxDecoration(
          color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
          borderRadius: TsigShapes.rMd,
          border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: TsigSizes.iconMd, color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant),
              TsigSpace.hMd,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLargeEmphasized?.copyWith(
                      color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    TsigSpace.vXxs,
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[TsigSpace.hSm, trailing!],
            if (selected) ...[TsigSpace.hSm, Icon(Icons.check_circle, color: scheme.primary, size: TsigSizes.iconMd)],
          ],
        ),
      ),
    );
  }
}
