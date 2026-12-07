import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/utils/validators.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';
import 'package:tourinvest/shared/widgets/auth_shell.dart';

/// Página de inicio de sesión.
///
/// Permite al usuario autenticarse con correo y contraseña. Si el inicio de
/// sesión es exitoso, el router redirige automáticamente al panel según el rol.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    return AuthShell(
      title: 'Iniciar sesión',
      subtitle: 'Bienvenido de nuevo a TourInvest',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campo email
            AppTextField(
              label: 'Correo electrónico',
              hint: 'usuario@dominio.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              prefixIcon: Icons.email,
            ),
            const SizedBox(height: 16),

            // Campo contraseña
            AppTextField(
              label: 'Contraseña',
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: Validators.required,
              prefixIcon: Icons.lock,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),

            // Mensaje de error
            if (authState.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  authState.error!.message,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),

            // Botón de envío
            AppButton(
              color: AppColors.success,
              text: 'Iniciar sesión',
              isLoading: authState.isLoading,
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  // Verificar mounted ANTES de la operación asíncrona
                  if (!context.mounted) return;
                  await ref
                      .read(authNotifierProvider.notifier)
                      .login(_emailController.text, _passwordController.text);
                  // Verificar mounted nuevamente DESPUÉS de la operación asíncrona
                  // y usar el usuario verificado
                  if (context.mounted &&
                      ref.read(authStateProvider).user != null) {
                    context.go('/seleccionar-rol');
                  }
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'o',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: authState.isLoading
                  ? null
                  : () => ref
                        .read(authNotifierProvider.notifier)
                        .loginWithGoogle(),
              icon: const Icon(Icons.g_mobiledata, size: 28),
              label: const Text('Continuar con Google'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Enlace a recuperar
            TextButton(
              onPressed: () {
                final localContext = context;
                if (localContext.mounted) {
                  localContext.push('/recuperar');
                }
              },
              child: const Text('¿Olvidaste tu contraseña?'),
            ),
            const SizedBox(height: 16),

            // Enlace a registro
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    '¿No tienes cuenta? ',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final localContext = context;
                    if (localContext.mounted) {
                      localContext.push('/registro');
                    }
                  },
                  child: const Text('Regístrate aquí'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
