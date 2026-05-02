import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'momentora_logo.dart';

/// Brand header with logo and title (used on auth and dashboard).
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 767;
        final logo = const Hero(
          tag: 'momentora_logo_hero',
          child: MomentoraLogo(size: 64),
        );
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Momentora',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: kGold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Wedding shoot booking & requirements',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        );
        final titleMaxWidth = (constraints.maxWidth - 120).clamp(
          0.0,
          constraints.maxWidth,
        );

        return GlassSurface(
          padding: 20,
          child: isNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [logo, const SizedBox(height: 16), titleBlock],
                )
              : Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    logo,
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: titleMaxWidth),
                      child: titleBlock,
                    ),
                  ],
                ),
        );
      },
    );
  }
}
