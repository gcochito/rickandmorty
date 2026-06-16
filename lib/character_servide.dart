import 'package:dio/dio.dart';
import '../models/character_model.dart';

class CharacterService {
  static const String _baseUrl = 'https://rickandmortyapi.com/api';

  late final Dio _dio;

  CharacterService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptors for logging and error handling
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (DioException e, handler) {
          handler.next(e);
        },
      ),
    );
  }

  /// Fetches a paginated list of characters
  Future<CharacterResponse> getCharacters({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/character',
        queryParameters: {'page': page},
      );
      return CharacterResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }

  /// Fetches a single character by ID
  Future<Character> getCharacterById(int id) async {
    try {
      final response = await _dio.get('/character/$id');
      return Character.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tempo de conexão esgotado. Verifique sua internet e tente novamente.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 404) {
          return 'Personagem não encontrado.';
        } else if (statusCode != null && statusCode >= 500) {
          return 'Erro no servidor. Tente novamente mais tarde.';
        }
        return 'Erro na resposta do servidor (código $statusCode).';
      case DioExceptionType.cancel:
        return 'Requisição cancelada.';
      case DioExceptionType.connectionError:
        return 'Sem conexão com a internet. Verifique sua rede.';
      default:
        return 'Erro de conexão. Tente novamente.';
    }
  }
}