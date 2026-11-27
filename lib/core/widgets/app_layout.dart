import 'package:material_ui/material_ui.dart';

/// Layout base del dashboard que incluye:
/// - Sidebar con navegación
/// - Header superior
/// - Contenido principal
/// - Tabs (opcional)
///
/// Este widget es compartido por todas las features que usan un dashboard.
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
    return Scaffold(
      body: Row(
        children: [
          // Sidebar fijo
          SizedBox(width: 250, child: SidebarWidget(children: [sidebar])),
          // Main content
          Expanded(
            child: Column(
              children: [
                header,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tabs != null && tabs!.isNotEmpty)
                          SizedBox(
                            height: 40,
                            child: Row(
                              children: tabs!.asMap().entries.map((entry) {
                                final tab = entry.value;
                                final label = tab.text ?? '';
                                final active = label == currentTab;
                                return Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: active
                                          ? const Color(0xFF0F6B9E)
                                          : Colors.transparent,
                                      foregroundColor: active
                                          ? Colors.white
                                          : Colors.black87,
                                      side: BorderSide(
                                        color: active
                                            ? const Color(0xFF0F6B9E)
                                            : Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                    ),
                                    onPressed: () {
                                      // Placeholder: tabs no se manejan aquí;
                                      // las features las gestionan con su estado.
                                    },
                                    child: Text(label),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        const SizedBox(height: 12),
                        Expanded(child: body),
                      ],
                    ),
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

/// Widget del sidebar con la barra de navegación.
class SidebarWidget extends StatelessWidget {
  const SidebarWidget({super.key, this.children = const []});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xFF0F6B9E),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_circle,
                    color: Color(0xFF0F6B9E),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'TourInvest',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }
}
