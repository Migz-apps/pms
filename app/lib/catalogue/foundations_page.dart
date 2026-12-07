import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/brand_palette.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

const _swatchSize = 56.0;

/// Colours, status colours and text styles.
class FoundationsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final roles = {
      'primary / onPrimary': (scheme.primary, scheme.onPrimary),
      'secondary / onSecondary': (scheme.secondary, scheme.onSecondary),
      'surface / onSurface': (scheme.surface, scheme.onSurface),
      'card / onSurfaceVariant': (
        scheme.surfaceContainerLow,
        scheme.onSurfaceVariant,
      ),
      'error / onError': (scheme.error, scheme.onError),
    };
    final styles = {
      'headlineMedium': text.headlineMedium,
      'titleLarge': text.titleLarge,
      'titleMedium': text.titleMedium,
      'bodyLarge': text.bodyLarge,
      'bodyMedium': text.bodyMedium,
      'labelLarge': text.labelLarge,
    };
    return ListView(
      padding: const EdgeInsets.only(bottom: Spacing.xxxl),
      children: [
        for (final scale in BrandPalette.scales) ...[
          SectionHeader(scale.name),
          _wrap([
            for (final step in ColorScale.steps)
              _Swatch(color: scale[step], label: '$step'),
          ]),
        ],
        const SectionHeader('Theme roles'),
        _wrap([
          for (final MapEntry(key: name, value: (fill, ink)) in roles.entries)
            Container(
              padding: const EdgeInsets.all(Spacing.md),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Text(name, style: TextStyle(color: ink)),
            ),
        ]),
        const SectionHeader('Status colours'),
        _wrap([
          for (final tone in StatusTone.values)
            StatusBadge(label: tone.name, tone: tone, icon: Icons.circle),
        ]),
        const SectionHeader('Text styles'),
        for (final MapEntry(key: name, value: style) in styles.entries)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.lg,
              vertical: Spacing.xs,
            ),
            child: Text('$name · RWF 2,450,000', style: style),
          ),
      ],
    );
  }

  static Widget _wrap(List<Widget> children) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: children,
    ),
  );
}

class _Swatch extends StatelessWidget {
  const new({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ink = color.computeLuminance() > 0.4
        ? BrandPalette.sand[900]
        : BrandPalette.white;
    return Container(
      width: _swatchSize,
      height: _swatchSize,
      alignment: Alignment.bottomLeft,
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Text(label, style: TextStyle(color: ink, fontSize: 11)),
    );
  }
}
