import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/utils/validators.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';

/// Pantalla de registro de nuevo usuario.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final nombreCtrl = TextEditingController();
  final apellidoCtrl = TextEditingController();
  final documentoCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final fechaCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  @override
  void dispose() {
    nombreCtrl.dispose();
    apellidoCtrl.dispose();
    documentoCtrl.dispose();
    emailCtrl.dispose();
    fechaCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: ListView(
              children: [
                const SizedBox(height: 16),
                Text('Registro', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Crea tu cuenta de TourInvest',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Nombres',
                  controller: nombreCtrl,
                  validator: (v) => Validators.required(v, field: 'Nombres'),
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Apellidos',
                  controller: apellidoCtrl,
                  validator: (v) => Validators.required(v, field: 'Apellidos'),
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Cédula / documento',
                  controller: documentoCtrl,
                  validator: (v) => Validators.required(v, field: 'Documento'),
                  prefixIcon: Icons.badge,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Correo electrónico',
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  prefixIcon: Icons.email,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Fecha de nacimiento (AAAA-MM-DD)',
                  controller: fechaCtrl,
                  validator: Validators.birthDate,
                  prefixIcon: Icons.calendar_today,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Contraseña',
                  controller: passCtrl,
                  obscureText: true,
                  validator: Validators.password,
                  prefixIcon: Icons.lock,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Confirmar contraseña',
                  controller: confirmPassCtrl,
                  obscureText: true,
                  validator: (v) =>
                      Validators.confirmPassword(v, passCtrl.text),
                  prefixIcon: Icons.lock_outline,
                ),
                const SizedBox(height: 12),
                if (authState.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      authState.error!.message,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                AppButton(
                  color: AppColors.successHover,
                  text: 'Registrarse',
                  isLoading: authState.isLoading,
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      if (!context.mounted) return;
                      await ref
                          .read(authNotifierProvider.notifier)
                          .register(
                            nombre1: nombreCtrl.text,
                            apellido1: apellidoCtrl.text,
                            cedula: documentoCtrl.text,
                            email: emailCtrl.text,
                            fechaNacimiento: fechaCtrl.text,
                            password: passCtrl.text,
                            confirmPassword: confirmPassCtrl.text,
                          );
                      if (!context.mounted) return;
                      final currentAuthState = ref.read(authStateProvider);
                      if (currentAuthState.user != null) {
                        context.go('/seleccionar-rol');
                      }
                    }
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes cuenta? '),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Inicia sesión'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
