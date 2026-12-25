/// L3 展示层 · 品牌图形（纯视觉，无业务依赖）。
library;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tsig_tokens.dart';

/// 点石成金品牌标记：只读取打包的 SVG，不带任何业务逻辑与裸色值。
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: SvgPicture.asset(
        'assets/branding/logo.svg',
        width: size,
        height: size,
        semanticsLabel: 'TSIG 点石成金',
      ),
    );
  }
}

/// 品牌名称行（小尺寸场景）。
class BrandWordmark extends StatelessWidget {
  final bool compact;
  const BrandWordmark({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: compact ? 28 : 34),
        TsigSpace.hSm,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('TSIG', style: theme.textTheme.titleMediumEmphasized?.copyWith(letterSpacing: 1.6)),
            if (!compact)
              Text(
                '点石成金',
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
          ],
        ),
      ],
    );
  }
}
