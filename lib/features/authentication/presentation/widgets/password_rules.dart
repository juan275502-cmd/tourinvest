//lib/features/authentication/presentation/widgets/password_rules.dart

import 'package:material_ui/material_ui.dart';

class PasswordRules extends StatelessWidget {
  const PasswordRules({super.key, required this.controller});

  final TextEditingController controller;

  static int _n(String s, RegExp r) => r.allMatches(s).length;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final p = controller.text;
        final rules = <(String, bool)>[
          ('Mínimo 12 caracteres', p.length >= 12),
          ('Al menos 2 mayúsculas', _n(p, RegExp(r'[A-ZÁÉÍÓÚÑ]')) >= 2),
          ('Al menos 2 minúsculas', _n(p, RegExp(r'[a-záéíóúñ]')) >= 2),
          ('Al menos 2 números', _n(p, RegExp(r'\d')) >= 2),
          (
            'Al menos 2 caracteres especiales (!@#\$%&*)',
            _n(p, RegExp(r'[^A-Za-z0-9ÁÉÍÓÚÑáéíóúñ\s]')) >= 2,
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (texto, ok) in rules)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      ok ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 16,
                      color: ok ? colors.secondary : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        texto,
                        style: TextStyle(
                          fontSize: 12,
                          color: ok
                              ? colors.secondary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
