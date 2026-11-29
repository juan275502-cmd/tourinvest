import 'package:material_ui/material_ui.dart';

/// Estructura responsive compartida por los paneles de TourInvest.
/// En escritorio mantiene navegación lateral; en móvil la presenta como drawer.
class AppLayout extends StatelessWidget {
  const AppLayout({
    super.key,
    required this.sidebar,
    required this.header,
    required this.body,
    this.tabs,
    this.currentTab = 'panel',
    this.tabLabels = const {},
  });

  final Widget sidebar;
  final Widget header;
  final Widget body;
  final List<Tab>? tabs;
  final String currentTab;
  final Map<String, String> tabLabels;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 900;
        final content = Column(
          children: [
            if (compact)
              Row(
                children: [
                  Builder(
                    builder: (drawerContext) => IconButton(
                      tooltip: 'Abrir navegación',
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                    ),
                  ),
                  Expanded(child: header),
                ],
              )
            else
              header,
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 12 : 24,
                  vertical: compact ? 12 : 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tabs != null && tabs!.isNotEmpty) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: tabs!.map((tab) {
                            final label = tab.text ?? '';
                            final active = label == currentTab;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(label),
                                selected: active,
                                onSelected: (_) {},
                                selectedColor: colors.primary.withValues(alpha: .15),
                                labelStyle: TextStyle(
                                  color: active ? colors.primary : colors.onSurfaceVariant,
                                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
          ],
        );

        if (compact) {
          return Scaffold(
            drawer: Drawer(
              width: 280,
              child: SidebarWidget(children: [sidebar]),
            ),
            body: content,
          );
        }

        return Row(
          children: [
            SizedBox(width: 250, child: SidebarWidget(children: [sidebar])),
            Expanded(child: content),
          ],
        );
      },
    );
  }
}

/// Sidebar básico para diseños que no utilizan DashboardSidebar.
class SidebarWidget extends StatelessWidget {
  const SidebarWidget({super.key, this.children = const []});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sidebarColor = isDark ? const Color(0xFF101D2B) : const Color(0xFF1E3A5F);
    return ColoredBox(
      color: sidebarColor,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.travel_explore, color: Color(0xFF1E3A5F)),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'TourInvest',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(child: ListView(padding: const EdgeInsets.all(8), children: children)),
          ],
        ),
      ),
    );
  }
}
