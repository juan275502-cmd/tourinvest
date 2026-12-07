import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

/// Cliente de solo lectura para los datos públicos de API Colombia.
/// TourInvest guarda sus datos de negocio en Firebase; este cliente se usa
/// exclusivamente para geografía y atractivos turísticos.
final class ColombiaApi {
  ColombiaApi({Dio? dio}) : _dio = dio ?? Dio(_options);

  static final BaseOptions _options = BaseOptions(
    baseUrl: 'https://api-colombia.com/api/v1',
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 20),
    headers: const {'Accept': 'application/json'},
  );

  final Dio _dio;
  static Future<List<Map<String, dynamic>>>? _departmentsCache;
  static final Map<int, Future<List<Map<String, dynamic>>>> _citiesCache = {};
  static final Map<int, Future<List<Map<String, dynamic>>>> _attractionsCache =
      {};
  static final Map<int, Future<Map<String, dynamic>>> _detailCache = {};

  @visibleForTesting
  static void resetCache() {
    _departmentsCache = null;
    _citiesCache.clear();
    _attractionsCache.clear();
    _detailCache.clear();
  }

  Future<List<Map<String, dynamic>>> departments() async {
    final cached = _departmentsCache;
    if (cached != null) return cached;
    final request = _list('/Department');
    _departmentsCache = request;
    try {
      return await request;
    } catch (_) {
      _departmentsCache = null;
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> cities(int departmentId) =>
      _cached(_citiesCache, departmentId, '/Department/$departmentId/cities');

  Future<List<Map<String, dynamic>>> attractions(int departmentId) => _cached(
    _attractionsCache,
    departmentId,
    '/Department/$departmentId/touristicattractions',
  );

  Future<List<Map<String, dynamic>>> _cached(
    Map<int, Future<List<Map<String, dynamic>>>> cache,
    int id,
    String path,
  ) async {
    final cached = cache[id];
    if (cached != null) return cached;
    final request = _list(path);
    cache[id] = request;
    try {
      return await request;
    } catch (_) {
      cache.remove(id);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> department(int id) async {
    final cached = _detailCache[id];
    if (cached != null) return cached;
    final request = _map('/Department/$id');
    _detailCache[id] = request;
    try {
      return await request;
    } catch (_) {
      _detailCache.remove(id);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _map(String path) async {
    final response = await _dio.get<Object?>(path);
    final body = response.data;
    return body is Map ? Map<String, dynamic>.from(body) : const {};
  }

  Future<List<Map<String, dynamic>>> _list(String path) async {
    final response = await _dio.get<Object?>(path);
    final body = response.data;
    if (body is! List) return const [];
    return body
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
