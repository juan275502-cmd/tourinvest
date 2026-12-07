import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/utils/validators.dart';
import 'package:tourinvest/features/authentication/presentation/state/auth_notifier.dart';
import 'package:tourinvest/shared/widgets/app_widgets.dart';
import 'package:tourinvest/shared/widgets/auth_shell.dart';
import 'package:tourinvest/features/authentication/presentation/widgets/password_rules.dart';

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
  bool verPass = false;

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

    return AuthShell(
      title: 'Crear cuenta',
      subtitle: 'Regístrate como inversionista',
      maxWidth: 480,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Nombres',
                    controller: nombreCtrl,
                    validator: (v) => Validators.required(v, field: 'Nombres'),
                    prefixIcon: Icons.person,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Apellidos',
                    controller: apellidoCtrl,
                    validator: (v) =>
                        Validators.required(v, field: 'Apellidos'),
                    prefixIcon: Icons.person_outline,
                  ),
                ),
              ],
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
              label: 'Fecha de nacimiento',
              hint: 'AAAA-MM-DD',
              controller: fechaCtrl,
              readOnly: true,
              onTap: _elegirFecha,
              validator: Validators.birthDate,
              prefixIcon: Icons.calendar_today,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Contraseña',
              controller: passCtrl,
              obscureText: !verPass,
              suffixIcon: IconButton(
                icon: Icon(verPass ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => verPass = !verPass),
              ),
              validator: Validators.password,
              prefixIcon: Icons.lock,
            ),
            const SizedBox(height: 10),
            PasswordRules(controller: passCtrl),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Confirmar contraseña',
              controller: confirmPassCtrl,
              obscureText: !verPass,
              validator: (v) => Validators.confirmPassword(v, passCtrl.text),
              prefixIcon: Icons.lock_outline,
            ),
            const SizedBox(height: 12),
            if (authState.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  authState.error!.message,
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            const SizedBox(height: 8),
            AppButton(
              color: AppColors.success,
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
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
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
    );
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final limite = DateTime(hoy.year - 18, hoy.month, hoy.day);
    final fecha = await showDatePicker(
      context: context,
      initialDate: limite,
      firstDate: DateTime(hoy.year - 100),
      lastDate: limite,
    );
    if (fecha == null) return;
    fechaCtrl.text =
        '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
  }
}
