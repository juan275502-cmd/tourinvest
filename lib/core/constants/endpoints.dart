class Endpoints {
  Endpoints._();

  // --- Autenticación ---
  static const String login = '/auth/login';
  static const String register = '/auth/registro';
  static const String recover = '/auth/recuperar';

  // --- Perfil (todos los roles) ---
  static const String perfil = '/perfil';
  static const String perfilCambiarContrasena = '/perfil/contrasena';

  // --- Inversionista ---
  static const String inversionistaResumen = '/inversionista/resumen';
  static const String inversionistaPortafolio =
      '/inversionista/portafolio/inversiones';
  static const String inversionistaAlertas = '/inversionista/alertas';
  static String inversionistaCancelarAlerta(String id) =>
      '/inversionista/alertas/$id/cancelar';

  // --- Empresas ---
  static const String empresas = '/empresas';
  static String empresaDetalle(String id) => '/empresas/$id';

  // --- Analista ---
  static const String analistaReportes = '/analista/reportes';
  static const String analistaIndicadoresLiquidez =
      '/analista/indicadores/liquidez';

  // --- Administrador ---
  static const String adminUsuarios = '/admin/usuarios';
  static String adminSuspenderUsuario(String id) =>
      '/admin/usuarios/$id/suspender';
  static String adminActivarUsuario(String id) => '/admin/usuarios/$id/activar';
  static String adminUsuarioDetalle(String id) => '/admin/usuarios/$id';
}
