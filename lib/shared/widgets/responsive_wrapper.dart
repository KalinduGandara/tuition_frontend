import 'package:flutter/material.dart';

import '../../core/constants/app_breakpoints.dart';
import '../../core/theme/app_theme.dart';

/// A single declarative description of a top-level destination.
///
/// Reused by both the bottom navigation bar (mobile) and the navigation
/// drawer (desktop/web).
class ResponsiveDestination {
  const ResponsiveDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.body,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget body;
}

/// Adaptive scaffold:
///   * Width >= 800  -> persistent left NavigationRail/Drawer + content
///   * Width <  800  -> Scaffold with BottomNavigationBar
///
/// Destinations are configured once; the wrapper picks the right chrome.
class ResponsiveWrapper extends StatefulWidget {
  const ResponsiveWrapper({
    super.key,
    required this.title,
    required this.destinations,
    this.initialIndex = 0,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final List<ResponsiveDestination> destinations;
  final int initialIndex;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  State<ResponsiveWrapper> createState() => _ResponsiveWrapperState();
}

class _ResponsiveWrapperState extends State<ResponsiveWrapper> {
  late int _index = widget.initialIndex.clamp(
    0,
    widget.destinations.length - 1,
  );

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppBreakpoints.desktop;
        return isWide ? _buildWide(context) : _buildCompact(context);
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Desktop / Web layout - persistent side navigation
  // ---------------------------------------------------------------------------
  Widget _buildWide(BuildContext context) {
    final dest = widget.destinations[_index];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: widget.actions,
      ),
      body: Row(
        children: [
          NavigationRail(
            extended: true,
            minExtendedWidth: 220,
            selectedIndex: _index,
            onDestinationSelected: _select,
            backgroundColor: theme.colorScheme.surface,
            destinations: [
              for (final d in widget.destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Padding(
              padding: AppTheme.pagePadding,
              child: dest.body,
            ),
          ),
        ],
      ),
      floatingActionButton: widget.floatingActionButton,
    );
  }

  // ---------------------------------------------------------------------------
  // Mobile / Tablet layout - bottom navigation
  // ---------------------------------------------------------------------------
  Widget _buildCompact(BuildContext context) {
    final dest = widget.destinations[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: widget.actions,
      ),
      body: SafeArea(
        child: Padding(
          padding: AppTheme.pagePadding,
          child: dest.body,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final d in widget.destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label,
            ),
        ],
      ),
      floatingActionButton: widget.floatingActionButton,
    );
  }
}
