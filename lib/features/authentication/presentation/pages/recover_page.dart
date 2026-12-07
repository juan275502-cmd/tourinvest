import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/utils/validators.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';
import 'package:tourinvest/shared/widgets/auth_shell.dart';

/// Pantalla de recuperación de contraseña.
class RecoverPage extends ConsumerStatefulWidget {
  const RecoverPage({super.key});

  @override
  ConsumerState<RecoverPage> createState() => _RecoverPageState();
}

class _RecoverPageState extends ConsumerState<RecoverPage> {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();

  @override
  void dispose() {
    emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return AuthShell(
      title: 'Recuperar contraseña',
      subtitle: 'Ingresa tu correo para restablecer la contraseña',
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Correo electrónico',
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              prefixIcon: Icons.email,
            ),
            const SizedBox(height: 16),
            if (authState.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  authState.error!.message,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            if (authState.recoverMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  authState.recoverMessage!,
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 13,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            AppButton(
              color: AppColors.success,
              text: 'Enviar instrucciones',
              isLoading: authState.isLoading,
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  ref
                      .read(authNotifierProvider.notifier)
                      .recoverPassword(emailCtrl.text);
                }
              },
            ),
            const SizedBox(height: 24),
            Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('¿Recuerdas tu contraseña? '),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Inicia sesión'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
