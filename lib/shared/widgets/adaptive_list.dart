import 'package:flutter/material.dart';

import '../../core/constants/app_breakpoints.dart';

/// A column definition used by [AdaptiveList] when rendering as a [DataTable].
class AdaptiveColumn<T> {
  const AdaptiveColumn({
    required this.label,
    required this.cellBuilder,
    this.numeric = false,
  });

  final String label;
  final Widget Function(T item) cellBuilder;
  final bool numeric;
}

/// Render a list of items as a dense [DataTable] on wide screens (admin
/// dashboards) and as a touch-friendly stack of cards on narrow screens.
class AdaptiveList<T> extends StatelessWidget {
  const AdaptiveList({
    super.key,
    required this.items,
    required this.columns,
    required this.mobileCardBuilder,
    this.onRowTap,
    this.emptyPlaceholder,
  });

  final List<T> items;
  final List<AdaptiveColumn<T>> columns;
  final Widget Function(BuildContext context, T item) mobileCardBuilder;
  final void Function(T item)? onRowTap;
  final Widget? emptyPlaceholder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: emptyPlaceholder ?? const Text('No records to display.'),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppBreakpoints.desktop;
        return wide ? _buildTable(context) : _buildCards(context);
      },
    );
  }

  Widget _buildTable(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        columns: [
          for (final c in columns)
            DataColumn(label: Text(c.label), numeric: c.numeric),
        ],
        rows: [
          for (final item in items)
            DataRow(
              onSelectChanged:
                  onRowTap == null ? null : (_) => onRowTap!(item),
              cells: [
                for (final c in columns) DataCell(c.cellBuilder(item)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCards(BuildContext context) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final item = items[i];
        final card = mobileCardBuilder(context, item);
        if (onRowTap == null) return card;
        return InkWell(onTap: () => onRowTap!(item), child: card);
      },
    );
  }
}
