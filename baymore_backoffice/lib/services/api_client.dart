import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio _dio;
  bool _refreshing = false;

  ApiClient._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.accessToken;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        print('📤 Requête: ${options.method} ${options.path}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('📥 Réponse: ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (error, handler) async {
        print('❌ Erreur: ${error.message} (status: ${error.response?.statusCode})');
        final isAuthError = error.response?.statusCode == 401;
        final isRefreshCall = error.requestOptions.path.contains('/auth/refresh');
        if (isAuthError && !isRefreshCall && !_refreshing) {
          _refreshing = true;
          final refreshed = await _tryRefresh();
          _refreshing = false;
          if (refreshed) {
            try {
              final clone = await _dio.fetch(error.requestOptions);
              return handler.resolve(clone);
            } catch (_) {}
          }
        }
        handler.next(error);
      },
    ));
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await TokenStorage.refreshToken;
    if (refreshToken == null) return false;
    try {
      final response = await _dio.post('/auth/refresh', data: {'refreshToken': refreshToken});
      await TokenStorage.saveAccessToken(response.data['accessToken']);
      return true;
    } catch (_) {
      await TokenStorage.clear();
      return false;
    }
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? data}) =>
      _request(() => _dio.post(path, data: data));

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? data}) =>
      _request(() => _dio.put(path, data: data));

  Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? data}) =>
      _request(() => _dio.patch(path, data: data));

  Future<Map<String, dynamic>> delete(String path) => _request(() => _dio.delete(path));

  Future<Map<String, dynamic>> uploadImage(String path, {required List<int> bytes, required String fileName}) async {
    final formData = FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: fileName)});
    return _request(() => _dio.post(path, data: formData));
  }

  Future<Map<String, dynamic>> _request(Future<Response> Function() call) async {
    try {
      final response = await call();
      print('✅ Succès: ${response.statusCode}');

      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final parsed = jsonDecode(response.data as String);
          if (parsed is Map) {
            return Map<String, dynamic>.from(parsed);
          }
          return {'data': parsed};
        } catch (_) {
          return {'data': response.data};
        }
      }
      return {};
    } on DioException catch (e) {
      print('❌ DioException: ${e.message}');

      // --- CAS CRITIQUE : la requête a abouti côté serveur (le backend a
      // bien reçu et traité la demande — l'article est enregistré en base),
      // mais la réponse n'est jamais revenue au client (timeout réseau,
      // coupure, serveur Render qui se réveille…). Ce n'est PAS un échec :
      // afficher « Échec de l'enregistrement » serait faux et pousserait
      // l'utilisateur à réessayer, créant un doublon. On remonte une
      // erreur spéciale que les formulaires interprètent comme « succès
      // probable » : pas de relance automatique, rafraîchissement de la
      // liste pour vérifier l'état réel côté serveur.
      final isUncertainOutcome = e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      if (isUncertainOutcome) {
        // Note : pas de 'const' ici, car ApiException n'a pas de constructeur
        // const et 'NETWORK_UNCERTAIN' n'est pas une expression constante.
        throw ApiException(
          'NETWORK_UNCERTAIN',
          statusCode: null,
        );
      }

      // --- Erreur renvoyée par le serveur (4xx / 5xx) : message explicite.
      String message = 'Le serveur a répondu une erreur (${e.response?.statusCode ?? "?"}).';
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          final err = e.response!.data['error'] ?? e.response!.data['message'];
          if (err is String && err.isNotEmpty) message = err;
        } else if (e.response!.data is String) {
          final s = e.response!.data as String;
          if (s.trim().isNotEmpty) message = s.length > 200 ? '${s.substring(0, 200)}…' : s;
        }
      }
      // --- Erreurs purement locales (aucune réponse reçue) : libellés clairs.
      switch (e.type) {
        case DioExceptionType.connectionError:
          message = 'Impossible de contacter le serveur. Vérifiez votre connexion (le serveur peut être en veille).';
          break;
        case DioExceptionType.cancel:
          message = 'Requête annulée.';
          break;
        default:
          break;
      }
      throw ApiException(message, statusCode: e.response?.statusCode);
    } catch (e) {
      print('❌ Erreur inattendue: $e');
      throw ApiException('Une erreur inattendue est survenue.');
    }
  }
}