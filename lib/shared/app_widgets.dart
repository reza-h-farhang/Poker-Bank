import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/settlement/domain/settlement.dart';

const _avatarPalette = <Color>[
  Color(0xFF2F6BFF),
  Color(0xFF8B5CF6),
  Color(0xFF22C55E),
  Color(0xFFF59E0B),
  Color(0xFF14B8A6),
  Color(0xFFEF4444),
];

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: scheme.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.icon, this.trailing});

  final String text;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required this.status, required this.label});

  final PlayerResultStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = resultColor(context, status);
    return StatusPill(label: label, color: color);
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

Color resultColor(BuildContext context, PlayerResultStatus status) {
  return switch (status) {
    PlayerResultStatus.winner => AppTheme.winner,
    PlayerResultStatus.loser => AppTheme.loser,
    PlayerResultStatus.even => Theme.of(context).colorScheme.onSurface,
  };
}

class AppListCard extends StatelessWidget {
  const AppListCard({super.key, required this.child, this.onTap, this.padding});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = padding == null
        ? child
        : Padding(padding: padding!, child: child);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.selected = true,
  });

  final String name;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : trimmed.substring(0, 1).toUpperCase();
    final color =
        _avatarPalette[trimmed.hashCode.abs() % _avatarPalette.length];
    return Opacity(
      opacity: selected ? 1 : 0.45,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: color,
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }
}

class AddAvatarButton extends StatelessWidget {
  const AddAvatarButton({super.key, required this.onTap, this.size = 40});

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surfaceContainerHigh,
        ),
        child: Icon(Icons.add, color: scheme.onSurface),
      ),
    );
  }
}

IconData boxIconFor(String name) {
  final value = name.toLowerCase();
  if (value.contains('venue') ||
      value.contains('rent') ||
      value.contains('hall') ||
      value.contains('محل') ||
      value.contains('سالن')) {
    return Icons.home_outlined;
  }
  if (value.contains('chip') || value.contains('چیپ')) {
    return Icons.toll;
  }
  if (value.contains('bank') ||
      value.contains('بانک') ||
      value.contains('dealer')) {
    return Icons.person_outline;
  }
  return Icons.inventory_2_outlined;
}

IconData gameIconFor(String storageValue) {
  return storageValue == 'omaha' ? Icons.change_history : Icons.water_drop;
}

class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: scheme.surfaceContainerHigh,
        foregroundColor: scheme.onSurface,
        minimumSize: const Size.fromHeight(48),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    );
  }
}

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: color == null
          ? null
          : FilledButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    );
  }
}

class FundingBar extends StatelessWidget {
  const FundingBar({super.key, required this.progress, this.color});

  final double progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: clamped,
        minHeight: 8,
        color: color ?? AppTheme.winner,
        backgroundColor: scheme.surfaceContainerHighest,
      ),
    );
  }
}
