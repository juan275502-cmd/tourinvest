import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Landing nativa de TourInvest. Replica las secciones y la paleta de
/// Adaptada a Flutter para tamaños móviles y escritorio.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  static const _green = Color(0xFF1D4A2B);
  static const _dark = Color(0xFF1C2B1C);
  static const _gold = Color(0xFFC09A3A);
  static const _cream = Color(0xFFF7F3EC);
  static const _goldSurface = Color(0xFFEDE8DC);

  final _aboutKey = GlobalKey();
  final _missionKey = GlobalKey();
  final _valuesKey = GlobalKey();
  final _sectorsKey = GlobalKey();
  final _contactKey = GlobalKey();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final _contactFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        alignment: .08,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _cream,
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: _cream.withValues(alpha: .97),
            surfaceTintColor: _cream,
            titleSpacing: 8,
            title: InkWell(
              onTap: () => Scrollable.ensureVisible(
                context,
                duration: const Duration(milliseconds: 350),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/imgs/tourinvest.png',
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Flexible(
                    child: Text(
                      'TourInvest',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _green,
                        fontFamily: 'serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (MediaQuery.sizeOf(context).width < 600)
                IconButton(
                  tooltip: 'Mapa del sitio',
                  onPressed: _showSitemap,
                  icon: const Icon(Icons.map_outlined, color: _green),
                ),
              if (MediaQuery.sizeOf(context).width >= 1100) ...[
                _navLink('Nosotros', _aboutKey),
                _navLink('Misión - Visión', _missionKey),
                _navLink('Valores', _valuesKey),
                _navLink('Sectores', _sectorsKey),
                _navLink('Contacto', _contactKey),
              ],
              if (MediaQuery.sizeOf(context).width >= 600)
                TextButton.icon(
                  onPressed: _showSitemap,
                  icon: const Icon(Icons.map_outlined, color: _green),
                  label: const Text(
                    'Mapa del sitio',
                    style: TextStyle(color: _green),
                  ),
                ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 7, bottom: 7),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _cream,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => context.go('/login'),
                  child: MediaQuery.sizeOf(context).width >= 400
                      ? const Text('Acceder al Sistema')
                      : const Icon(Icons.login),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(child: _hero()),
          SliverToBoxAdapter(child: _aboutSection()),
          SliverToBoxAdapter(child: _missionSection()),
          SliverToBoxAdapter(child: _valuesSection()),
          SliverToBoxAdapter(child: _sectorsSection()),
          SliverToBoxAdapter(child: _contactSection()),
          SliverToBoxAdapter(child: _footer()),
        ],
      ),
    ),
  );

  Widget _navLink(String text, GlobalKey key) => TextButton(
    onPressed: () => _scrollTo(key),
    child: Text(
      text,
      style: const TextStyle(
        color: _dark,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    ),
  );

  Widget _hero() => LayoutBuilder(
    builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 900;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height - kToolbarHeight,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/imgs/photo-1568489711036-9c94a7d5aea6.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -.35),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _green.withValues(alpha: .88),
                      _dark.withValues(alpha: .76),
                      _gold.withValues(alpha: .38),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 28 : 20,
                    desktop ? 96 : 58,
                    desktop ? 28 : 20,
                    44,
                  ),
                  child: desktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(flex: 11, child: _HeroCopy()),
                            const SizedBox(width: 34),
                            Expanded(flex: 9, child: _statsGrid()),
                          ],
                        )
                      : const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroCopy(),
                            SizedBox(height: 36),
                            _HeroStats(),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _statsGrid() => const _HeroStats();

  Widget _aboutSection() => _section(
    key: _aboutKey,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 760;
        final photo = ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: AspectRatio(
            aspectRatio: desktop ? 1.12 : 1.6,
            child: Image.asset(
              'assets/imgs/photo-1551135049-8a33b5883817.png',
              fit: BoxFit.cover,
            ),
          ),
        );
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('¿Quiénes somos?'),
            const _Heading('Transformando datos en oportunidades de inversión'),
            const SizedBox(height: 8),
            const _BodyText(
              'TourInvest es una empresa colombiana especializada en análisis financiero y gestión de inversiones para el sector turístico. Combinamos tecnología de datos, inteligencia artificial y conocimiento del mercado local.',
            ),
            const SizedBox(height: 18),
            for (final item in const [
              'Análisis financiero en tiempo real',
              'Predicción de rentabilidad con ML',
              'Gestión de portafolios',
              'Reportes regulatorios',
            ])
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _dark.withValues(alpha: .06)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: _green, size: 19),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: _dark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
        return desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: photo),
                  const SizedBox(width: 40),
                  Expanded(child: copy),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [photo, const SizedBox(height: 28), copy],
              );
      },
    ),
  );

  Widget _missionSection() => _section(
    key: _missionKey,
    color: _green,
    child: Column(
      children: [
        const _Eyebrow('Propósito', color: _gold),
        const _Heading(
          'Nuestro norte estratégico',
          light: true,
          centered: true,
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 760
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _missionCard(
                  width,
                  'Misión',
                  'Potenciar el crecimiento del turismo colombiano mediante el análisis inteligente de datos financieros, facilitando decisiones fundamentadas que generen valor sostenible.',
                ),
                _missionCard(
                  width,
                  'Visión',
                  'Ser en 2030 la plataforma de análisis e inversión turística más confiable de América Latina. Reconocida por precisión, transparencia y contribución sostenible.',
                ),
                _missionCard(
                  constraints.maxWidth,
                  'Política de Calidad',
                  'En TourInvest nos comprometemos a entregar análisis financieros de alta precisión, con metodologías auditables, datos verificados y atención personalizada, asegurando la mejora continua de nuestros procesos para superar las expectativas de cada cliente.',
                  policy: true,
                ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _missionCard(
    double width,
    String title,
    String body, {
    bool policy = false,
  }) => SizedBox(
    width: width,
    child: Container(
      padding: EdgeInsets.all(policy ? 28 : 24),
      decoration: BoxDecoration(
        color: policy
            ? _green.withValues(alpha: .92)
            : Colors.white.withValues(alpha: .07),
        border: Border.all(
          color: policy
              ? _gold.withValues(alpha: .4)
              : Colors.white.withValues(alpha: .12),
        ),
        borderRadius: BorderRadius.circular(policy ? 28 : 26),
        boxShadow: policy
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: policy ? _gold : _cream,
              fontFamily: 'serif',
              fontWeight: FontWeight.w900,
              fontSize: 23,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: TextStyle(
              color: _cream.withValues(alpha: .84),
              height: 1.7,
              fontSize: 15,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _valuesSection() => _section(
    key: _valuesKey,
    child: Column(
      children: [
        const _Eyebrow('Lo que nos define'),
        const _Heading('Nuestros valores corporativos', centered: true),
        const SizedBox(height: 6),
        const _BodyText(
          'Cada decisión que tomamos está guiada por principios sólidos que garantizan integridad, excelencia e impacto positivo.',
          centered: true,
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            final gap = 12.0;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            const data = [
              (
                'Transparency',
                'Transparencia',
                'Claridad total en cada análisis y decisión.',
                Icons.visibility_outlined,
              ),
              (
                'Precision',
                'Precisión Analítica',
                'Recomendaciones respaldadas por datos verificables.',
                Icons.analytics_outlined,
              ),
              (
                'Commitment',
                'Compromiso',
                'Crecimiento sostenible y rentabilidad de portafolios.',
                Icons.handshake_outlined,
              ),
              (
                'Innovation',
                'Innovación',
                'ML para anticipar tendencias del mercado.',
                Icons.lightbulb_outline,
              ),
              (
                'Global',
                'Visión Global',
                'Conectamos el potencial turístico con estándares internacionales.',
                Icons.public,
              ),
              (
                'Team',
                'Trabajo en Equipo',
                'Relaciones de largo plazo con analistas e inversionistas.',
                Icons.groups_outlined,
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final item in data)
                  SizedBox(
                    width: width,
                    child: _ValueCard(
                      icon: item.$4,
                      title: item.$2,
                      description: item.$3,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _sectorsSection() => _section(
    key: _sectorsKey,
    color: _goldSurface,
    child: Column(
      children: [
        const _Eyebrow('Dónde invertimos', color: _gold),
        const _Heading('Sectores del turismo colombiano', centered: true),
        const SizedBox(height: 6),
        const _BodyText(
          'Cubrimos todos los segmentos del turismo con análisis especializados y proyecciones de crecimiento.',
          centered: true,
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 580
                ? 2
                : 1;
            const gap = 10.0;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            const sectors = [
              ('Hotelería - Alojamiento', '+12.5%'),
              ('Turismo de Aventura', '+18.3%'),
              ('Gastronomía - Cultura', '+15.7%'),
              ('Transporte Turístico', '+8.4%'),
              ('Bienes Raíces Turísticos', '+21.2%'),
              ('Ecoturismo', '+31.0%'),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final sector in sectors)
                  SizedBox(
                    width: width,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: _dark.withValues(alpha: .08)),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              sector.$1,
                              style: const TextStyle(
                                color: _green,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _green.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              sector.$2,
                              style: const TextStyle(
                                color: _green,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _contactSection() => _section(
    key: _contactKey,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final form = _contactForm();
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('Contáctenos'),
            const _Heading('¿Tiene preguntas?'),
            const _BodyText(
              'Nuestro equipo está disponible para resolver dudas sobre la plataforma, planes de acceso y oportunidades de inversión.',
            ),
            const SizedBox(height: 20),
            _contactDetail(
              Icons.email_outlined,
              'Correo',
              'contacto@tourinvest.co',
            ),
            _contactDetail(
              Icons.phone_outlined,
              'Teléfono',
              '+57 (1) 234 5678',
            ),
            _contactDetail(
              Icons.location_on_outlined,
              'Sede',
              'Bogotá, Colombia — Cra. 7 # 71-52',
            ),
          ],
        );
        return constraints.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: info),
                  const SizedBox(width: 36),
                  Expanded(flex: 9, child: form),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [info, const SizedBox(height: 26), form],
              );
      },
    ),
  );

  Widget _contactDetail(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _green, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _dark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(color: _dark.withValues(alpha: .72)),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _contactForm() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _dark.withValues(alpha: .08)),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Form(
      key: _contactFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Envíenos un mensaje',
            style: TextStyle(
              fontFamily: 'serif',
              color: _green,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _contactDecoration('Nombre completo'),
            validator: _required,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _contactDecoration('Correo electrónico'),
            validator: (value) => value != null && value.contains('@')
                ? null
                : 'Ingresa un correo válido',
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _messageController,
            maxLines: 4,
            decoration: _contactDecoration('¿En qué podemos ayudarle?'),
            validator: _required,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _cream,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (!(_contactFormKey.currentState?.validate() ?? false)) {
                  return;
                }
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    icon: const Icon(
                      Icons.mark_email_read_outlined,
                      color: _green,
                      size: 38,
                    ),
                    title: const Text('Mensaje enviado'),
                    content: const Text(
                      'Gracias por contactar a TourInvest. Este formulario es una demostración.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cerrar'),
                      ),
                    ],
                  ),
                );
                _nameController.clear();
                _emailController.clear();
                _messageController.clear();
              },
              child: const Text(
                'Enviar mensaje',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  InputDecoration _contactDecoration(String label) => InputDecoration(
    hintText: label,
    filled: true,
    fillColor: _cream.withValues(alpha: .55),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _dark.withValues(alpha: .12)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _dark.withValues(alpha: .12)),
    ),
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;

  Widget _footer() => Container(
    color: _dark,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final brand = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/imgs/tourinvest.png',
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TourInvest',
                      style: TextStyle(
                        color: _cream,
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Sistema de Inversión Turística',
                      style: TextStyle(color: Color(0xA6F7F3EC), fontSize: 12),
                    ),
                  ],
                ),
              ],
            );
            const copyright = Text(
              '© 2025 TourInvest S.A.S. · NIT 900.123.456-7 · Bogotá, Colombia',
              style: TextStyle(color: Color(0xA6F7F3EC), fontSize: 12),
            );
            return constraints.maxWidth >= 700
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [brand, copyright],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [brand, const SizedBox(height: 16), copyright],
                  );
          },
        ),
      ),
    ),
  );

  Widget _section({
    required Widget child,
    GlobalKey? key,
    Color color = _cream,
  }) => Container(
    key: key,
    color: color,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 66),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: child,
      ),
    ),
  );

  void _showSitemap() => showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: _cream,
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Mapa del sitio',
                      style: TextStyle(
                        color: _green,
                        fontFamily: 'serif',
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      _routeGroup(dialogContext, 'Esta página', [
                        ('Nosotros', '', _aboutKey),
                        ('Misión - Visión', '', _missionKey),
                        ('Valores', '', _valuesKey),
                        ('Sectores', '', _sectorsKey),
                        ('Contacto', '', _contactKey),
                      ]),
                      _routeGroup(dialogContext, 'Sitio público', [
                        ('Inicio', '/', null),
                        ('Iniciar sesión', '/login', null),
                        ('Crear cuenta', '/registro', null),
                        ('Olvidé mi contraseña', '/recuperar', null),
                      ]),
                      _routeGroup(dialogContext, 'Panel Inversionista', [
                        ('Portafolio', '/inversionista?section=0', null),
                        ('Alertas', '/inversionista?section=1', null),
                        ('Noticias', '/inversionista?section=2', null),
                        ('Empresas', '/inversionista?section=3', null),
                        ('Colombia', '/inversionista?section=4', null),
                        ('Configuración', '/inversionista?section=5', null),
                      ]),
                      _routeGroup(dialogContext, 'Panel Analista', [
                        ('Empresas', '/analista?section=0', null),
                        ('Indicadores', '/analista?section=1', null),
                        ('Reportes', '/analista?section=2', null),
                        ('Recomendaciones', '/analista?section=3', null),
                        ('Colombia', '/analista?section=4', null),
                        ('Configuración', '/analista?section=5', null),
                      ]),
                      _routeGroup(dialogContext, 'Panel Administrador', [
                        ('Usuarios', '/admin?section=0', null),
                        ('Empresas', '/admin?section=1', null),
                        ('Roles', '/admin?section=2', null),
                        ('Auditorías', '/admin?section=3', null),
                        ('Configuración', '/admin?section=4', null),
                        ('Colombia', '/admin?section=5', null),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _routeGroup(
    BuildContext dialogContext,
    String title,
    List<(String, String, GlobalKey?)> routes,
  ) {
    final width = MediaQuery.sizeOf(context).width >= 800
        ? 230.0
        : double.infinity;
    return SizedBox(
      width: width,
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _green.withValues(alpha: .12)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _green,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final route in routes)
                InkWell(
                  onTap: () {
                    Navigator.pop(dialogContext);
                    if (route.$3 != null) {
                      _scrollTo(route.$3!);
                    } else {
                      context.go(route.$2);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      route.$1,
                      style: const TextStyle(
                        color: _dark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();
  static const _cream = Color(0xFFF7F3EC);
  static const _gold = Color(0xFFC09A3A);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: _gold.withValues(alpha: .25),
          border: Border.all(color: _gold.withValues(alpha: .4)),
          borderRadius: BorderRadius.circular(99),
        ),
        child: const Text(
          'COLOMBIA · INVERSIÓN TURÍSTICA',
          style: TextStyle(
            color: Color(0xFFF0D98A),
            fontSize: 12,
            letterSpacing: .3,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'Invierte en el futuro del turismo colombiano',
        style: TextStyle(
          color: _cream,
          fontFamily: 'serif',
          fontSize: MediaQuery.sizeOf(context).width >= 800 ? 52 : 38,
          height: 1.05,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'TourInvest es la plataforma líder de análisis e inversión para el sector turístico. Datos en tiempo real, predicciones basadas en gestión integral de portafolios.',
        style: TextStyle(
          color: _cream.withValues(alpha: .86),
          fontSize: 17,
          height: 1.6,
        ),
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 14,
        runSpacing: 10,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: _cream,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => context.go('/registro'),
            child: const Text(
              'Comenzar ahora',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: _cream,
              side: BorderSide(color: _cream.withValues(alpha: .45)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 350),
            ),
            child: const Text('Conocer más'),
          ),
        ],
      ),
    ],
  );
}

class _HeroStats extends StatelessWidget {
  const _HeroStats();
  static const _cream = Color(0xFFF7F3EC);
  static const _items = [
    ('8', 'Empresas colombianas'),
    ('33', 'Departamentos (API Colombia)'),
    ('3', 'Roles especializados'),
    ('COP', 'Precios en pesos colombianos'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - 12) / 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final item in _items)
            SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cream.withValues(alpha: .1),
                  border: Border.all(color: _cream.withValues(alpha: .18)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      item.$1,
                      style: const TextStyle(
                        color: _cream,
                        fontFamily: 'serif',
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _cream.withValues(alpha: .72),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.color = const Color(0xFF1D4A2B)});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: .5,
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.light = false, this.centered = false});
  final String text;
  final bool light;
  final bool centered;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: centered ? TextAlign.center : TextAlign.start,
    style: TextStyle(
      color: light ? const Color(0xFFF7F3EC) : const Color(0xFF1D4A2B),
      fontFamily: 'serif',
      fontSize: MediaQuery.sizeOf(context).width >= 800 ? 38 : 29,
      height: 1.15,
      fontWeight: FontWeight.w900,
    ),
  );
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text, {this.centered = false});
  final String text;
  final bool centered;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        color: const Color(0xFF1C2B1C).withValues(alpha: .72),
        height: 1.7,
        fontSize: 16,
      ),
    ),
  );
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFF1C2B1C).withValues(alpha: .08)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFC09A3A), size: 26),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1D4A2B),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: TextStyle(
            color: const Color(0xFF1C2B1C).withValues(alpha: .7),
            height: 1.5,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
