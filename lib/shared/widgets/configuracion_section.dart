import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tourinvest/core/theme/app_theme.dart';
import 'package:tourinvest/core/theme/theme_notifier.dart';

class ConfiguracionSection extends ConsumerWidget {
  const ConfiguracionSection({
    super.key,
    required this.nombreUsuario,
    this.onDescargarPdf,
  });

  final String nombreUsuario;
  final VoidCallback? onDescargarPdf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.clamp(0, 1120).toDouble();
        final contentWidth = maxWidth >= 820 ? (maxWidth - 18) / 2 : maxWidth;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Center(
            child: SizedBox(
              width: maxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Configuración',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Administra tu perfil, apariencia y preferencias.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  if (firebaseUser == null)
                    _settingsCard(
                      context,
                      title: 'Mi perfil',
                      icon: Icons.person_outline,
                      child: Text('Nombre: $nombreUsuario'),
                    )
                  else
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('usuarios')
                          .doc(firebaseUser.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return _settingsCard(
                            context,
                            title: 'Mi perfil',
                            icon: Icons.person_outline,
                            child: const Text('No se pudo cargar el perfil.'),
                          );
                        }
                        if (!snapshot.hasData) {
                          return _settingsCard(
                            context,
                            title: 'Mi perfil',
                            icon: Icons.person_outline,
                            child: const LinearProgressIndicator(),
                          );
                        }
                        return _profileCard(
                          context,
                          firebaseUser,
                          snapshot.data?.data() ?? const {},
                        );
                      },
                    ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 18,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: contentWidth,
                        child: _settingsCard(
                          context,
                          title: 'Apariencia',
                          subtitle: 'Elige un tema o sigue la preferencia del dispositivo.',
                          icon: Icons.palette_outlined,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _temaBtn(
                                context,
                                ref,
                                ThemeMode.light,
                                'Diurno',
                                mode,
                              ),
                              _temaBtn(
                                context,
                                ref,
                                ThemeMode.dark,
                                'Nocturno',
                                mode,
                              ),
                              _temaBtn(
                                context,
                                ref,
                                ThemeMode.system,
                                'Sistema',
                                mode,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: contentWidth,
                        child: _settingsCard(
                          context,
                          title: 'Seguridad',
                          subtitle: 'Envía un enlace para restablecer la contraseña de tu cuenta.',
                          icon: Icons.shield_outlined,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => _enviarRestablecimiento(context),
                              icon: const Icon(Icons.lock_reset),
                              label: const Text('Cambiar contraseña'),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: maxWidth,
                        child: _settingsCard(
                          context,
                          title: 'Documentos legales',
                          subtitle: 'Consulta las políticas y condiciones de TourInvest.',
                          icon: Icons.policy_outlined,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _mostrarLegal(context, 'tratamiento'),
                                icon: const Icon(Icons.assignment_outlined),
                                label: const Text('Tratamiento de datos'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _mostrarLegal(context, 'privacidad'),
                                icon: const Icon(Icons.privacy_tip_outlined),
                                label: const Text('Privacidad'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _mostrarLegal(context, 'terminos'),
                                icon: const Icon(Icons.description_outlined),
                                label: const Text('Términos y condiciones'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (onDescargarPdf != null)
                        SizedBox(
                          width: maxWidth,
                          child: _settingsCard(
                            context,
                            title: 'Reporte',
                            subtitle:
                                'Genera un PDF con la información de tu panel.',
                            icon: Icons.picture_as_pdf_outlined,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.icon(
                                onPressed: onDescargarPdf,
                                icon: const Icon(Icons.download_outlined),
                                label: const Text('Descargar PDF'),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _settingsCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    required IconData icon,
    required Widget child,
  }) => Card(
    margin: EdgeInsets.zero,
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: AppColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: AppColors.success, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );

  Widget _profileCard(
    BuildContext context,
    User firebaseUser,
    Map<String, dynamic> profile,
  ) {
    final firstName = profile['nombre1']?.toString() ?? nombreUsuario;
    final fullName = [
      firstName,
      profile['apellido1']?.toString(),
    ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
    final createdAt = profile['creadoEn'];
    final createdDate = createdAt is Timestamp
        ? '${createdAt.toDate().day}/${createdAt.toDate().month}/${createdAt.toDate().year}'
        : '—';
    return _settingsCard(
      context,
      title: 'Mi perfil',
      subtitle: 'Tus datos personales y de acceso.',
      icon: Icons.person_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth >= 620
                  ? (constraints.maxWidth - 20) / 3
                  : constraints.maxWidth >= 400
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 10,
                runSpacing: 14,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(
                      context,
                      'Nombre',
                      fullName.isEmpty ? '—' : fullName,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(
                      context,
                      'Rol',
                      profile['rol']?.toString() ?? '—',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(
                      context,
                      'Correo',
                      firebaseUser.email ?? '—',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(
                      context,
                      'Cédula',
                      profile['cedula']?.toString() ?? '—',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(
                      context,
                      'Nacimiento',
                      _dateText(profile['fechaNacimiento']).isEmpty
                          ? '—'
                          : _dateText(profile['fechaNacimiento']),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _profileItem(context, 'Registrado', createdDate),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _editProfile(context, firebaseUser.uid, profile),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Editar mi perfil'),
          ),
        ],
      ),
    );
  }

  Widget _profileItem(BuildContext context, String label, String value) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: .4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ],
      );

  Future<void> _enviarRestablecimiento(BuildContext context) async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La sesión actual no tiene correo electrónico.'),
        ),
      );
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Enviamos un enlace de cambio de contraseña a $email.',
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'No se pudo enviar el correo.'),
          ),
        );
      }
    }
  }

  Future<void> _editProfile(
    BuildContext context,
    String uid,
    Map<String, dynamic> profile,
  ) async {
    final first = TextEditingController(
      text: profile['nombre1']?.toString() ?? '',
    );
    final last = TextEditingController(
      text: profile['apellido1']?.toString() ?? '',
    );
    final id = TextEditingController(text: profile['cedula']?.toString() ?? '');
    final birthday = TextEditingController(
      text: _dateText(profile['fechaNacimiento']),
    );
    final formKey = GlobalKey<FormState>();
    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Editar mi perfil'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: first,
                    maxLength: 30,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: last,
                    maxLength: 100,
                    decoration: const InputDecoration(labelText: 'Apellido'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: id,
                    maxLength: 20,
                    decoration: const InputDecoration(labelText: 'Cédula'),
                    validator: _required,
                  ),
                  TextFormField(
                    controller: birthday,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Fecha de nacimiento',
                      suffixIcon: Icon(Icons.calendar_month),
                    ),
                    onTap: () async {
                      final initial =
                          DateTime.tryParse(birthday.text) ?? DateTime(2000);
                      final selected = await showDatePicker(
                        context: dialogContext,
                        initialDate: initial,
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (selected != null) {
                        birthday.text =
                            '${selected.year.toString().padLeft(4, '0')}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}';
                      }
                    },
                    validator: _required,
                  ),
                  TextFormField(
                    initialValue:
                        FirebaseAuth.instance.currentUser?.email ?? '',
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Correo (no editable aquí)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'El rol y el estado son administrados por el administrador.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        ),
      );
      if (save != true) return;
      await FirebaseFirestore.instance.collection('usuarios').doc(uid).update({
        'nombre1': first.text.trim(),
        'apellido1': last.text.trim(),
        'cedula': id.text.trim(),
        'fechaNacimiento': birthday.text.trim(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
      var authNameUpdated = true;
      try {
        await FirebaseAuth.instance.currentUser?.updateDisplayName(
          first.text.trim(),
        );
      } catch (_) {
        // Firestore ya guardó los datos. El nombre de Auth se puede resincronizar
        // en el próximo inicio de sesión sin invalidar la edición del perfil.
        authNameUpdated = false;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authNameUpdated ? 'Perfil actualizado correctamente.' : 'Perfil guardado. El nombre de la cuenta se actualizará al volver a iniciar sesión.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo actualizar el perfil: $error')),
        );
      }
    } finally {
      first.dispose();
      last.dispose();
      id.dispose();
      birthday.dispose();
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obligatorio' : null;

  String _dateText(Object? value) {
    final date = switch (value) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime dateTime => dateTime,
      String text => DateTime.tryParse(text),
      _ => null,
    };
    if (date != null) {
      return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
    return value is String ? value : '';
  }

  void _mostrarLegal(BuildContext context, String key) {
    final (title, sections) = switch (key) {
      'tratamiento' => (
        'Política de tratamiento de datos personales',
        const [
          (
            '1. Finalidad del tratamiento',
            'TourInvest trata nombre, apellido, cédula, correo, fecha de nacimiento y datos de uso para administrar la cuenta, operar portafolios, alertas, reportes y cumplir obligaciones legales.',
          ),
          (
            '2. Derechos del titular',
            'Puede conocer, actualizar, rectificar y solicitar la supresión de sus datos o revocar su autorización escribiendo a contacto@tourinvest.co.',
          ),
          (
            '3. Encargados y transferencia',
            'Los datos se almacenan en la infraestructura del proyecto y no se comparten para fines distintos, salvo obligación legal.',
          ),
          (
            '4. Vigencia',
            'Esta política aplica a los usuarios de la plataforma desde su publicación.',
          ),
        ],
      ),
      'privacidad' => (
        'Política de privacidad',
        const [
          (
            '1. Información que recopilamos',
            'Datos del perfil y de uso, como portafolios, alertas, reportes y los datos técnicos mínimos para mantener la sesión.',
          ),
          (
            '2. Protección',
            'Firebase Auth y Firestore controlan la autenticación y el acceso. Las reglas limitan cada usuario a sus propios datos y reservan la gestión privilegiada a administradores.',
          ),
          (
            '3. Almacenamiento local',
            'La preferencia de apariencia se guarda en el dispositivo.',
          ),
          (
            '4. Contacto',
            'Para consultas de privacidad, escriba a contacto@tourinvest.co.',
          ),
        ],
      ),
      _ => (
        'Términos y condiciones de uso',
        const [
          (
            '1. Uso de la plataforma',
            'TourInvest es una herramienta de análisis e inversión para el sector turístico colombiano. El usuario debe usarla de forma lícita.',
          ),
          (
            '2. Roles y responsabilidades',
            'El inversionista gestiona su portafolio y alertas; el analista genera indicadores y reportes; el administrador gestiona usuarios, empresas y auditorías.',
          ),
          (
            '3. Información financiera',
            'Precios, indicadores y recomendaciones son informativos y no constituyen asesoría financiera ni garantía de rentabilidad.',
          ),
          (
            '4. Datos de Colombia',
            'La información geográfica y turística se consulta desde la API pública api-colombia.com con fines descriptivos.',
          ),
          (
            '5. Modificaciones',
            'Los términos pueden actualizarse; el uso continuado implica su aceptación.',
          ),
        ],
      ),
    };
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in sections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.$1,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(section.$2),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _temaBtn(
    BuildContext context,
    WidgetRef ref,
    ThemeMode m,
    String label,
    ThemeMode current,
  ) {
    final activo = m == current;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: activo
            ? AppColors.success
            : Theme.of(context).colorScheme.surface,
        foregroundColor: activo
            ? Colors.white
            : Theme.of(context).colorScheme.primary,
        minimumSize: const Size(110, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () => ref.read(themeModeProvider.notifier).setMode(m),
      child: Text(label),
    );
  }
}
