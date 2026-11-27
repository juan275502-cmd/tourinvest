import 'package:material_ui/material_ui.dart';
import 'package:tourinvest/core/theme/app_theme.dart';

/// Campo de texto reutilizable con estilo consistente de TourInvest.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// Botón primario reutilizable con estado de carga opcional.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    required Color color,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (enabled && !isLoading) ? onPressed : null;
    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(text),
    );
  }
}

/// Indicador de carga centrado.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Mensaje de error centrado con botón de reintento opcional.
class AppErrorMessage extends StatelessWidget {
  const AppErrorMessage({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error, fontSize: 14),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            AppButton(
              color: AppColors.successHover,
              text: 'Reintentar',
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

/// Navegación lateral de los paneles de escritorio, con la paleta del frontend.
class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    super.key,
    required this.titles,
    required this.icons,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLogout,
    this.extraItems = const [],
  });

  final List<String> titles;
  final List<IconData> icons;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onLogout;
  final List<Widget> extraItems;

  @override
  Widget build(BuildContext context) => Container(
    width: 248,
    color: AppColors.primary,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 24, 12, 20),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/imgs/tourinvest.png',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'TourInvest',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: Colors.white24, height: 1),
        const SizedBox(height: 8),
        for (var i = 0; i < titles.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: ListTile(
              dense: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              selected: selectedIndex == i,
              selectedTileColor: Colors.white.withValues(alpha: .16),
              iconColor: Colors.white70,
              textColor: Colors.white,
              selectedColor: Colors.white,
              leading: Icon(icons[i]),
              title: Text(titles[i]),
              onTap: () => onSelected(i),
            ),
          ),
        ...extraItems,
        const Spacer(),
        const Divider(color: Colors.white24, height: 1),
        ListTile(
          iconColor: Colors.white70,
          textColor: Colors.white,
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          onTap: onLogout,
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
