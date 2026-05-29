import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class FTableHeader extends StatelessWidget {
  final List<(String, int)> columns; // (label, flex)
  const FTableHeader(this.columns, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg3,
      padding: AppSpacing.listItemPadding,
      child: Row(
        children: columns
            .map((c) => Expanded(
                  flex: c.$2,
                  child: Text(c.$1.toUpperCase(),
                      style: AppTextStyles.labelXs),
                ))
            .toList(),
      ),
    );
  }
}

class FTableRow extends StatefulWidget {
  final int index;
  final List<Widget> cells;
  final List<int> flexes;
  final VoidCallback? onTap;

  const FTableRow({
    super.key,
    required this.index,
    required this.cells,
    required this.flexes,
    this.onTap,
  });

  @override
  State<FTableRow> createState() => _FTableRowState();
}

class _FTableRowState extends State<FTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    assert(widget.cells.length == widget.flexes.length,
        'cells and flexes must have the same length');
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: _hovered
              ? AppColors.bg4
              : (widget.index % 2 == 0
                  ? Colors.transparent
                  : AppColors.bg3.withValues(alpha: 0.3)),
          padding: AppSpacing.listItemPadding,
          child: Row(
            children: [
              for (var i = 0; i < widget.cells.length; i++)
                Expanded(flex: widget.flexes[i], child: widget.cells[i]),
            ],
          ),
        ),
      ),
    );
  }
}
