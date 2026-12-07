//lib/shared/widgets/dashboard_shell.dart

import 'package:material_ui/material_ui.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.titles,
    required this.icons,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLogout,
    required this.body,
    this.extraItems = const [],
    this.actions = const [],
    this.userLabel,
    this.roleLabel,
  });

  final List<String> titles;
  final List<IconData> icons;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;
  final Widget body;
  final List<Widget> extraItems;
  final List<Widget> actions;
  final String? userLabel;
  final String? roleLabel;

  static const double _breakpoint = 1000;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _breakpoint;

    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              width: 280,
              child: Builder(
                builder: (drawerContext) => DashboardSidebar(
                  width: double.infinity,
                  titles: titles,
                  icons: icons,
                  selectedIndex: selectedIndex,
                  onSelected: (i) {
                    Navigator.pop(drawerContext);
                    onSelected(i);
                  },
                  onLogout: () {
                    Navigator.pop(drawerContext);
                    onLogout();
                  },
                  extraItems: extraItems,
                ),
              ),
            ),
      body: Row(
        children: [
          if (wide)
            DashboardSidebar(
              titles: titles,
              icons: icons,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              onLogout: onLogout,
              extraItems: extraItems,
            ),
          Expanded(
            child: SafeArea(
              child: Column(
                children: [
                  _TopBar(
                    title: titles[selectedIndex],
                    showMenu: !wide,
                    userLabel: userLabel,
                    roleLabel: roleLabel,
                    actions: actions,
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: wide ? 8 : 0,
                            vertical: wide ? 4 : 0,
                          ),
                          child: body,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.showMenu,
    required this.actions,
    this.userLabel,
    this.roleLabel,
  });

  final String title;
  final bool showMenu;
  final List<Widget> actions;
  final String? userLabel;
  final String? roleLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (c) => IconButton(
                tooltip: 'Abrir navegación',
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(c).openDrawer(),
              ),
            ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (roleLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                roleLabel!,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (userLabel != null && !showMenu)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(userLabel!),
            ),
          ...actions,
        ],
      ),
    );
  }
}
