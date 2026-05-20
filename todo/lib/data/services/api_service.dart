import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/todo_model.dart';
import '../../core/constants/app_constants.dart';

class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);

  @override
  String toString() => message;
}

class ServerException implements Exception {
  final int statusCode;
  const ServerException(this.statusCode);

  @override
  String toString() => 'Server error. Status code: $statusCode';
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<TodoModel>> fetchTodos() async {
    try {
      final uri = Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.todosEndpoint}',
      );

      print('Fetching from: $uri');

      final response = await _client
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(
            _timeout,
            onTimeout: () => throw const NetworkException(
              'Request timed out. Check your connection.',
            ),
          );

      print('Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('Fetched ${data.length} todos');
        return data
            .map((json) => TodoModel.fromApi(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(response.statusCode);
      }
    } on SocketException catch (e) {
      print('SocketException: $e');
      throw const NetworkException(
        'No internet connection. Please check your network.',
      );
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      print('Unknown error: $e');
      throw NetworkException('Unexpected error: ${e.toString()}');
    }
  }
}
