import 'package:dio/dio.dart';
import 'token_storage.dart';
import 'package:flutter/foundation.dart';

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:3000',
      connectTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Options> _getAuthOptions() async {
    final token = await TokenStorage.instance.getAccessToken();
    
    if (token == null || token.isEmpty) {
      debugPrint('🚨 [AdminService] Abortando requisição: Nenhum token encontrado no Storage!');
      throw Exception('Usuário não autenticado.');
    }
    
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  String? _extractError(DioException e) {
    if (e.response?.data is Map<String, dynamic>) {
      return e.response?.data['erro'] ?? e.response?.data['message'];
    }
    return null;
  }
  Future<List<dynamic>> buscarUsuarios({bool apenasDenunciados = false}) async {
    try {
      final options = await _getAuthOptions();

      final response = await _dio.get(
        '/usuarios',
        queryParameters: {
          if (apenasDenunciados) 'apenasDenunciados': 'true',
        },
        options: options,
      );

      if (response.data is List) {
        return response.data as List<dynamic>;
      } else {
        return response.data['usuarios'] ?? []; 
      }

    } on DioException catch (e) {
      debugPrint('❌ [GET /usuarios] Status Code: ${e.response?.statusCode}');
      debugPrint('Erro Dio: ${e.response?.data}');
      throw Exception(_extractError(e) ?? 'Erro ao carregar usuários.');
    } catch (e) {
      debugPrint('❌ Erro inesperado no buscarUsuarios: $e');
      throw Exception('Erro inesperado ao buscar usuários.');
    }
  }

  Future<void> atualizarUsuario({required int id, bool? bloqueado, bool? denunciado}) async {
    try {
      final options = await _getAuthOptions();
      final data = <String, dynamic>{};
      
      if (bloqueado != null) data['bloqueado'] = bloqueado;
      if (denunciado != null) data['denunciado'] = denunciado;

      await _dio.patch(
        '/usuarios/$id', 
        data: data, 
        options: options,
      );
      debugPrint('✅ [PATCH /admin/usuarios/$id] Usuário atualizado.');
    } on DioException catch (e) {
      debugPrint('❌ Erro ao atualizar usuário: ${e.response?.data}');
      throw Exception('Falha ao atualizar o status do usuário.');
    }
  }

  Future<List<dynamic>> buscarPostsDenunciados() async {
    try {
      final options = await _getAuthOptions();

      final response = await _dio.get(
        '/usuarios/denuncias-posts',
        options: options,
      );
      
      return response.data; 
    } on DioException catch (e) {
      debugPrint('❌ [GET /usuarios/denuncias-posts] Status: ${e.response?.statusCode}');
      throw Exception(_extractError(e) ?? 'Não foi possível carregar as denúncias de posts.');
    } catch (e) {
      debugPrint('❌ Erro inesperado ao buscar denúncias de posts: $e');
      throw Exception('Erro inesperado ao carregar denúncias.');
    }
  }

  Future<List<dynamic>> listarCategorias() async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/categorias', options: options);
      if (response.data is List) return response.data as List<dynamic>;
      return [];
    } on DioException catch (e) {
      debugPrint('❌ [GET /categorias] ${e.response?.statusCode}');
      throw Exception('Erro ao listar categorias.');
    }
  }

  Future<void> excluirCategoria(int id) async {
    try {
      final options = await _getAuthOptions();
      await _dio.delete('/categorias/$id', options: options);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Erro ao excluir categoria.';
      throw Exception(msg);
    }
  }

  Future<void> criarCategoria(String nome) async {
    try {
      final token = await TokenStorage.instance.getAccessToken(); 

      await _dio.post(
        '/categorias',
        data: {'nome': nome},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (e) {
      final mensagemErro = e.response?.data?['message'] ?? 'Erro ao salvar nova categoria.';
      throw Exception(mensagemErro);
    }
  }

Future<void> removerItemAdmin(int itemId) async {
  try {
    String? token = await TokenStorage.instance.getAccessToken(); 

    await _dio.delete(
      '/itens/admin/itens/$itemId',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token', 
        },
      ),
    );
  } catch (e) {
    print("Erro detalhado no AdminService: $e");
    throw Exception('Erro ao remover o item via painel administrativo.');
  }
}

  Future<Map<String, dynamic>> buscarDetalhesItem(int itemId) async {
    try {
      final options = await _getAuthOptions();
      final response = await _dio.get('/itens/$itemId', options: options);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      debugPrint('❌ [GET /itens/$itemId] ${e.response?.statusCode}');
      throw Exception('Erro ao buscar detalhes do item.');
    }
  }

  Future<List<dynamic>> buscarDoacoesAtivas() async {
    try {
      final options = await _getAuthOptions(); 
      final response = await _dio.get('/itens/ativos', options: options);
      
      if (response.data is List) {
        return response.data as List<dynamic>;
      }
      return [];
    } on DioException catch (e) {
      debugPrint('⚠️ [GET /itens/ativos] Falhou (${e.response?.statusCode}). Verifique se a rota existe no Node.');
      return []; 
    } catch (e) {
      debugPrint('❌ Erro inesperado em buscarDoacoesAtivas: $e');
      return [];
    }
  }

  Future<void> arquivarDenunciaItem(int itemId) async {
    try {
      final options = await _getAuthOptions();
      await _dio.delete(
        '/itens/admin/denuncias/item/$itemId',
        options: options,
      );
      
      debugPrint(' [DELETE /itens/admin/denuncias/item/$itemId] Denúncia arquivada.');
    } on DioException catch (e) {
      debugPrint(' Erro ao arquivar denúncia: ${e.response?.data}');
      throw Exception(_extractError(e) ?? 'Falha ao remover a denúncia. Status: ${e.response?.statusCode}');
    } catch (e) {
      debugPrint(' Erro inesperado em arquivarDenunciaItem: $e');
      throw Exception('Erro de conexão ao arquivar denúncia: $e');
    }
  }
}