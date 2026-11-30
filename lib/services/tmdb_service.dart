import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/filme.dart';
import '../utils/traducoes.dart';

/// Resumo de um filme na busca (antes de importar para o banco).
class ResumoTmdb {
  final int id;
  final String nome;
  final int? ano;
  final String capa;
  final String sinopse;
  const ResumoTmdb(this.id, this.nome, this.ano, this.capa, this.sinopse);
}

List<Map<String, dynamic>> _lista(Object? v) =>
    ((v as List?) ?? const []).cast<Map<String, dynamic>>();

List<String> _nomes(Object? v) => [
      for (final m in _lista(v))
        if (((m['name'] as String?) ?? '').isNotEmpty) m['name'] as String,
    ];

int? _anoDe(String data) => data.length >= 4 ? int.tryParse(data.substring(0, 4)) : null;

/// Acesso à API do TMDB. Usada só para POVOAR o banco local.
class TmdbService {
  static const _base = 'https://api.themoviedb.org/3';
  static const _imagens = 'https://image.tmdb.org/t/p/w342';
  static const _fundos = 'https://image.tmdb.org/t/p/w780';
  static const _status = {
    'Released': 'Lançado',
    'Post Production': 'Pós-produção',
    'In Production': 'Em produção',
    'Planned': 'Planejado',
    'Rumored': 'Rumor',
    'Canceled': 'Cancelado',
  };

  Future<Map<String, dynamic>> _get(String caminho, [Map<String, String> params = const {}]) async {
    final uri = Uri.parse('$_base$caminho').replace(queryParameters: {
      'api_key': tmdbApiKey,
      'language': 'pt-BR',
      ...params,
    });
    http.Response resp;
    try {
      resp = await http.get(uri).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw Exception('O TMDB demorou demais para responder. Tente de novo.');
    } catch (_) {
      throw Exception('Sem conexão com a internet.');
    }
    if (resp.statusCode == 401) {
      throw Exception('Chave da API inválida. Confira o arquivo config.dart.');
    }
    if (resp.statusCode != 200) {
      throw Exception('Erro ${resp.statusCode} ao consultar o TMDB.');
    }
    return jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
  }

  /// Busca por nome (para escolher quais filmes importar).
  Future<List<ResumoTmdb>> pesquisar(String termo) async {
    final data = await _get('/search/movie', {'query': termo.trim()});
    return [
      for (final j in _lista(data['results']))
        ResumoTmdb(
          j['id'] as int,
          (j['title'] as String?) ?? '',
          _anoDe((j['release_date'] as String?) ?? ''),
          (j['poster_path'] as String?) == null ? '' : '$_imagens${j['poster_path']}',
          (j['overview'] as String?) ?? '',
        ),
    ];
  }

  /// Ids dos filmes de uma lista do TMDB. [fonte]: "popular" ou "top_rated".
  Future<List<int>> idsDaLista(String fonte, int pagina) async {
    final data = await _get('/movie/$fonte', {'page': '$pagina'});
    return [for (final j in _lista(data['results'])) j['id'] as int];
  }

  /// Todos os dados de um filme (inclui elenco e equipe), prontos para salvar no banco.
  Future<Filme> filmeCompleto(int id) async {
    final d = await _get('/movie/$id', {'append_to_response': 'credits'});
    final creditos = (d['credits'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final data = (d['release_date'] as String?) ?? '';
    final partes = data.split('-');
    final duracao = d['runtime'] as int?;
    final status = (d['status'] as String?) ?? '';
    final poster = d['poster_path'] as String?;
    final fundo = d['backdrop_path'] as String?;

    return Filme(
      tmdbId: id,
      nome: (d['title'] as String?) ?? '',
      nomeOriginal: (d['original_title'] as String?) ?? '',
      ano: _anoDe(data),
      dataLancamento: partes.length == 3 ? '${partes[2]}/${partes[1]}/${partes[0]}' : '',
      tagline: (d['tagline'] as String?) ?? '',
      sinopse: (d['overview'] as String?) ?? '',
      capa: poster == null ? '' : '$_imagens$poster',
      fundo: fundo == null ? '' : '$_fundos$fundo',
      duracao: (duracao == null || duracao == 0) ? null : duracao,
      status: _status[status] ?? status,
      generos: _nomes(d['genres']),
      paises: {
        for (final m in _lista(d['production_countries']))
          nomePais(m['iso_3166_1'] as String?, m['name'] as String?),
      }.where((n) => n.isNotEmpty).toList(),
      idiomas: {
        for (final m in _lista(d['spoken_languages']))
          nomeIdioma(m['iso_639_1'] as String?, (m['english_name'] ?? m['name']) as String?),
      }.where((n) => n.isNotEmpty).toList(),
      produtoras: _nomes(d['production_companies']),
      diretores: [
        for (final p in _lista(creditos['crew']))
          if (p['job'] == 'Director') p['name'] as String,
      ],
      elenco: [for (final p in _lista(creditos['cast']).take(10)) _ator(p)],
      nota: (d['vote_average'] as num?)?.toDouble(),
      votos: (d['vote_count'] as int?) ?? 0,
    );
  }

  String _ator(Map<String, dynamic> p) {
    final nome = (p['name'] as String?) ?? '';
    final personagem = traduzirPersonagem((p['character'] as String?) ?? '');
    return personagem.isEmpty ? nome : '$nome ($personagem)';
  }
}