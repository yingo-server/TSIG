import 'dart:ui' show FontFeature;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../app/theme.dart';

enum IconSource { lawn, fa, mdi }

/// Unified icon spec: Lawnicons (modules), Font Awesome (actions), MDI (tools).
class TsigIconSpec {
  final IconSource source;
  final IconData? data;
  final FaIconData? faData;
  final String? assetName;

  const TsigIconSpec.lawn(String name)
      : source = IconSource.lawn,
        data = null,
        faData = null,
        assetName = name;

  const TsigIconSpec.fa(FaIconData icon)
      : source = IconSource.fa,
        data = null,
        faData = icon,
        assetName = null;

  const TsigIconSpec.mdi(IconData icon)
      : source = IconSource.mdi,
        data = icon,
        faData = null,
        assetName = null;
}

class TsigIcon extends StatelessWidget {
  final TsigIconSpec spec;
  final double size;
  final Color? color;

  const TsigIcon(this.spec, {super.key, this.size = 22, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    switch (spec.source) {
      case IconSource.lawn:
        return SvgPicture.asset(
          'assets/icons/lawnicons/${spec.assetName}.svg',
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
        );
      case IconSource.fa:
        return FaIcon(spec.faData, size: size, color: c);
      case IconSource.mdi:
        return Icon(spec.data, size: size, color: c);
    }
  }
}

class IconBadge extends StatelessWidget {
  final TsigIconSpec icon;
  final Color? tint;
  final double size;

  const IconBadge(this.icon, {super.key, this.tint, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final t = tint ?? TsigColors.gold;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: t.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(color: t.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: TsigIcon(icon, size: size * 0.5, color: t),
    );
  }
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: SvgPicture.asset('assets/branding/logo.svg', width: size, height: size),
    );
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final TsigIconSpec? icon;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  IconBadge(icon!, size: 36),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool pulse;

  const StatusPill(this.label, {super.key, this.color = TsigColors.gold, this.pulse = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class LabeledSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
              Text(format(value),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: TsigColors.gold,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
          Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: ((max - min) * 2).round().clamp(1, 400).toInt(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

InputDecoration tsigInput(String label, {String? hint, Widget? suffix, IconData? prefix}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    prefixIcon: prefix == null ? null : Icon(prefix, size: 20),
    isDense: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: TsigColors.gold.withValues(alpha: 0.45)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: TsigColors.gold.withValues(alpha: 0.35)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: TsigColors.gold, width: 1.5),
    ),
  );
}

/// Compact dropdown built on DropdownButton (widest Android/Web compatibility).
class TsigDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final String? label;

  const TsigDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: tsigInput(label ?? ''),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final it in items)
              DropdownMenuItem<T>(value: it, child: Text(labelOf(it), overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// Material Design Icons (Pictogrammers, Apache-2.0) codepoints bundled by the
/// `material_design_icons_flutter` package. Declared as const IconData so they
/// can be used in const widgets without losing MDI's dedicated font.
class _Mdi {
  static const printerOutline = IconData(0xf1786, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const ruler = IconData(0xf046d, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const calculatorVariantOutline = IconData(0xf15a6, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const formatText = IconData(0xf0284, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const codeTags = IconData(0xf0174, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const timerOutline = IconData(0xf051b, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const heartPulse = IconData(0xf05f6, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const viewDashboardOutline = IconData(0xf0a1d, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const vectorSquare = IconData(0xf0001, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const grid = IconData(0xf02c1, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
  static const informationOutline = IconData(0xf02fd, fontFamily: 'Material Design Icons', fontPackage: 'material_design_icons_flutter');
}

// Re-export commonly used icons so pages can reference them directly.
class TsigIcons {
  static const home = TsigIconSpec.lawn('menu');
  static const studio = TsigIconSpec.lawn('palette');
  static const fontlab = TsigIconSpec.lawn('gallery');
  static const machine = TsigIconSpec.lawn('bluetooth');
  static const toolbox = TsigIconSpec.lawn('ruler');
  static const layers = TsigIconSpec.lawn('layers');
  static const terminal = TsigIconSpec.lawn('terminal');
  static const share = TsigIconSpec.lawn('share');
  static const sync = TsigIconSpec.lawn('sync');
  static const arrow = TsigIconSpec.lawn('arrow');

  static const play = TsigIconSpec.fa(FontAwesomeIcons.play);
  static const pause = TsigIconSpec.fa(FontAwesomeIcons.pause);
  static const stop = TsigIconSpec.fa(FontAwesomeIcons.stop);
  static const upload = TsigIconSpec.fa(FontAwesomeIcons.fileArrowUp);
  static const download = TsigIconSpec.fa(FontAwesomeIcons.fileArrowDown);
  static const link = TsigIconSpec.fa(FontAwesomeIcons.link);
  static const plug = TsigIconSpec.fa(FontAwesomeIcons.plug);
  static const pen = TsigIconSpec.fa(FontAwesomeIcons.penNib);
  static const family = TsigIconSpec.fa(FontAwesomeIcons.font);
  static const wand = TsigIconSpec.fa(FontAwesomeIcons.wandMagicSparkles);
  static const house = TsigIconSpec.fa(FontAwesomeIcons.house);
  static const gear = TsigIconSpec.fa(FontAwesomeIcons.gear);
  static const book = TsigIconSpec.fa(FontAwesomeIcons.bookOpen);

  static const mdiPrinter = TsigIconSpec.mdi(_Mdi.printerOutline);
  static const mdiRuler = TsigIconSpec.mdi(_Mdi.ruler);
  static const mdiCalculator = TsigIconSpec.mdi(_Mdi.calculatorVariantOutline);
  static const mdiText = TsigIconSpec.mdi(_Mdi.formatText);
  static const mdiCode = TsigIconSpec.mdi(_Mdi.codeTags);
  static const mdiTimer = TsigIconSpec.mdi(_Mdi.timerOutline);
  static const mdiHealth = TsigIconSpec.mdi(_Mdi.heartPulse);
  static const mdiTemplate = TsigIconSpec.mdi(_Mdi.viewDashboardOutline);
  static const mdiTransform = TsigIconSpec.mdi(_Mdi.vectorSquare);
  static const mdiMatrix = TsigIconSpec.mdi(_Mdi.grid);
  static const mdiInfo = TsigIconSpec.mdi(_Mdi.informationOutline);
}
