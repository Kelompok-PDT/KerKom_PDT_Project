import 'package:flutter/material.dart';

/// The size selector: a contiguous strip of 48×48 square cells with the
/// hairline border collapsed between neighbours. Selected cells invert to ink,
/// and the focused cell draws a 2 px inner rule.
class SizeStrip extends StatelessWidget {
  const SizeStrip({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onTap,
  });

  final List<String> sizes;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Theme.of(context).colorScheme.outlineVariant);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.fromBorderSide(line)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < sizes.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    right: i == sizes.length - 1 ? BorderSide.none : line,
                  ),
                ),
                child: _SizeCell(
                  label: sizes[i],
                  selected: selected.contains(sizes[i]),
                  onTap: () => onTap(sizes[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SizeCell extends StatefulWidget {
  const _SizeCell({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SizeCell> createState() => _SizeCellState();
}

class _SizeCellState extends State<_SizeCell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onFill = widget.selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: 'Ukuran ${widget.label}',
      excludeSemantics: true,
      child: InkWell(
        onTap: widget.onTap,
        focusColor: Colors.transparent,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: Stack(
          children: [
            Ink(
              width: 48,
              height: 48,
              color: widget.selected ? scheme.primary : scheme.surface,
              child: Center(
                child: Text(
                  widget.label,
                  style: theme.textTheme.labelLarge?.copyWith(color: onFill),
                ),
              ),
            ),
            if (_focused)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: scheme.outline, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
