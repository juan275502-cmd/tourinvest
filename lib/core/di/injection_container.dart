import 'package:shared_preferences/shared_preferences.dart';
import 'package:tourinvest/core/di/di.dart' as di;
import 'package:tourinvest/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:tourinvest/features/authentication/data/repositories_impl/auth_repository_impl.dart';
import 'package:tourinvest/features/authentication/domain/repositories/auth_repository.dart';
import 'package:tourinvest/features/authentication/domain/usecases/usecases.dart';
import 'package:tourinvest/features/inversionista/data/datasources/inversionista_remote_datasource.dart';
import 'package:tourinvest/features/inversionista/data/repositories_impl/inversionista_repository_impl.dart';
import 'package:tourinvest/features/inversionista/domain/repositories/inversionista_repository.dart';
import 'package:tourinvest/features/inversionista/domain/usecases/inversionista_usecases.dart';
import 'package:tourinvest/features/empresas/data/datasources/empresa_remote_datasource.dart';
import 'package:tourinvest/features/empresas/data/repositories_impl/empresa_repository_impl.dart';
import 'package:tourinvest/features/empresas/domain/repositories/empresa_repository.dart';
import 'package:tourinvest/features/empresas/domain/usecases/empresa_usecases.dart';
import 'package:tourinvest/features/administrador/data/datasources/admin_usuario_remote_datasource.dart';
import 'package:tourinvest/features/administrador/data/repositories_impl/admin_usuario_repository_impl.dart';
import 'package:tourinvest/features/administrador/domain/repositories/admin_usuario_repository.dart';
import 'package:tourinvest/features/administrador/domain/usecases/admin_usuario_usecases.dart';
import 'package:tourinvest/features/analista/data/datasources/analista_remote_datasource.dart';
import 'package:tourinvest/features/analista/data/repositories_impl/analista_repository_impl.dart';
import 'package:tourinvest/features/analista/domain/repositories/analista_repository.dart';
import 'package:tourinvest/features/analista/domain/usecases/analista_usecases.dart';

/// Contenedor central de inyección de dependencias (get_it).
/// Registra como singleton: HTTP client, almacenamiento local, datasources,
/// repositorios y casos de uso. Se inicializa una sola vez en [main].
final class InjectionContainer {
  InjectionContainer._();
  static final InjectionContainer _instance = InjectionContainer._();
  factory InjectionContainer() => _instance;

  /// Instancia global de GetIt compartida con el resto de la aplicacion.
  /// Se resuelve desde [di.getIt] para mantener una unica fuente de verdad.
  final getIt = di.getIt;

  /// Registra todas las dependencias. Debe llamarse antes de runApp().
  /// Es idempotente: si las dependencias ya estan registradas (por ejemplo en
  /// un hot restart o en pruebas), no vuelve a registrarlas.
  Future<void> init() async {
    if (getIt.isRegistered<SharedPreferences>()) {
      return;
    }

    // Almacenamiento local (token de sesion).
    final prefs = await SharedPreferences.getInstance();
    getIt.registerSingleton<SharedPreferences>(prefs);

    // --- Feature: authentication ---
    getIt.registerSingleton<AuthRemoteDatasource>(AuthRemoteDatasourceImpl());
    getIt.registerSingleton<AuthRepository>(
      AuthRepositoryImpl(
        getIt<AuthRemoteDatasource>(),
        getIt<SharedPreferences>(),
      ),
    );
    getIt.registerFactory<LoginUseCase>(
      () => LoginUseCase(getIt<AuthRepository>()),
    );
    getIt.registerFactory<RegisterUseCase>(
      () => RegisterUseCase(getIt<AuthRepository>()),
    );
    getIt.registerFactory<RecoverPasswordUseCase>(
      () => RecoverPasswordUseCase(getIt<AuthRepository>()),
    );

    // --- Feature: inversionista ---
    getIt.registerSingleton<InversionistaRemoteDatasource>(
      InversionistaRemoteDatasourceImpl(),
    );
    getIt.registerSingleton<InversionistaRepository>(
      InversionistaRepositoryImpl(getIt<InversionistaRemoteDatasource>()),
    );
    getIt.registerFactory<GetInversionistaResumenUseCase>(
      () => GetInversionistaResumenUseCase(getIt<InversionistaRepository>()),
    );
    getIt.registerFactory<GetPortafolioUseCase>(
      () => GetPortafolioUseCase(getIt<InversionistaRepository>()),
    );
    getIt.registerFactory<GetAlertasUseCase>(
      () => GetAlertasUseCase(getIt<InversionistaRepository>()),
    );
    getIt.registerFactory<CancelarAlertaUseCase>(
      () => CancelarAlertaUseCase(getIt<InversionistaRepository>()),
    );
    getIt.registerFactory<CrearAlertaUseCase>(
      () => CrearAlertaUseCase(getIt<InversionistaRepository>()),
    );

    // --- Feature: empresas ---
    getIt.registerSingleton<EmpresaRemoteDatasource>(
      EmpresaRemoteDatasourceImpl(),
    );
    getIt.registerSingleton<EmpresaRepository>(
      EmpresaRepositoryImpl(getIt<EmpresaRemoteDatasource>()),
    );
    getIt.registerFactory<GetEmpresasUseCase>(
      () => GetEmpresasUseCase(getIt<EmpresaRepository>()),
    );
    getIt.registerFactory<GetEmpresaUseCase>(
      () => GetEmpresaUseCase(getIt<EmpresaRepository>()),
    );

    // --- Feature: analista ---
    getIt.registerSingleton<AnalistaRemoteDatasource>(
      AnalistaRemoteDatasourceImpl(),
    );
    getIt.registerSingleton<AnalistaRepository>(
      AnalistaRepositoryImpl(getIt<AnalistaRemoteDatasource>()),
    );
    getIt.registerFactory<GetReportesUseCase>(
      () => GetReportesUseCase(getIt<AnalistaRepository>()),
    );
    getIt.registerFactory<CrearReporteUseCase>(
      () => CrearReporteUseCase(getIt<AnalistaRepository>()),
    );
    getIt.registerFactory<GetIndicadoresLiquidezUseCase>(
      () => GetIndicadoresLiquidezUseCase(getIt<AnalistaRepository>()),
    );

    // --- Feature: administrador ---
    getIt.registerSingleton<AdminUsuarioRemoteDatasource>(
      AdminUsuarioRemoteDatasourceImpl(),
    );
    getIt.registerSingleton<AdminUsuarioRepository>(
      AdminUsuarioRepositoryImpl(getIt<AdminUsuarioRemoteDatasource>()),
    );
    getIt.registerFactory<GetUsuariosUseCase>(
      () => GetUsuariosUseCase(getIt<AdminUsuarioRepository>()),
    );
    getIt.registerFactory<SuspenderUsuarioUseCase>(
      () => SuspenderUsuarioUseCase(getIt<AdminUsuarioRepository>()),
    );
    getIt.registerFactory<ActivarUsuarioUseCase>(
      () => ActivarUsuarioUseCase(getIt<AdminUsuarioRepository>()),
    );
    getIt.registerFactory<CrearUsuarioUseCase>(
      () => CrearUsuarioUseCase(getIt<AdminUsuarioRepository>()),
    );
    getIt.registerFactory<ActualizarUsuarioUseCase>(
      () => ActualizarUsuarioUseCase(getIt<AdminUsuarioRepository>()),
    );
    getIt.registerFactory<EliminarUsuarioUseCase>(
      () => EliminarUsuarioUseCase(getIt<AdminUsuarioRepository>()),
    );
  }
}
