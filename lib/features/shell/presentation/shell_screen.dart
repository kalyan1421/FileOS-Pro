import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/responsive.dart';
import 'mobile_shell.dart';
import 'widgets/sidebar.dart';
import 'widgets/topbar.dart';

class ShellScreen extends StatefulWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 1.0,
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _ctrl.forward();
    } else {
      _ctrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Responsive.isMobile(context)) {
      return MobileShell(child: widget.child);
    }

    final currentPath = GoRouterState.of(context).uri.path;

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Row(
        children: [
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => SizedBox(
              width: Tween(
                begin: AppSpacing.sidebarCollapsed,
                end: AppSpacing.sidebarExpanded,
              ).evaluate(_anim),
              child: Sidebar(
                expanded: _expanded,
                onToggle: _toggle,
                currentPath: currentPath,
                projectName: 'AMARA',
                projectMeta: 'Telugu Feature · Day 12/45 · ₹8.5Cr',
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                TopBar(onMenuTap: _toggle, currentPath: currentPath),
                // ColoredBox ensures every route paints over the previous
                // frame's pixels — guards against Flutter web's CanvasKit
                // sometimes leaving stale content visible on route swap.
                Expanded(
                  child: ColoredBox(
                    color: AppColors.bg0,
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
