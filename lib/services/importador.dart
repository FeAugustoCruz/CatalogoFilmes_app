import '../db/filme_db.dart';
import 'tmdb_service.dart';

class ResultadoImportacao {
  int importados = 0;
  int jaExistiam = 0; // filmes da lista que foram pulados por já estarem no banco
  int falhas = 0;
}

/// Povoa o banco local com filmes vindos da API do TMDB.
class Importador {
  final TmdbService tmdb;
  final FilmeDb db;
  Importador(this.tmdb, this.db);

  /// Importa [quantidade] filmes NOVOS de uma lista do TMDB.
  /// Os que já estão no banco são pulados e a busca continua nas páginas seguintes,
  /// até juntar a quantidade pedida (ou a lista acabar).
  /// [fonte]: "popular" ou "top_rated".
  Future<ResultadoImportacao> importarLote({
    required String fonte,
    required int quantidade,
    void Function(int feitos, int total)? progresso,
  }) async {
    final existentes = await db.idsTmdb();
    final r = ResultadoImportacao();

    // 1) percorre as páginas da lista (20 filmes cada) separando só os que ainda não temos
    final novos = <int>[];
    var pagina = 1;
    while (novos.length < quantidade && pagina <= 500) {
      final lote = await tmdb.idsDaLista(fonte, pagina);
      if (lote.isEmpty) break;
      for (final id in lote) {
        if (existentes.contains(id)) {
          r.jaExistiam++;
        } else if (novos.length < quantidade && !novos.contains(id)) {
          novos.add(id);
        }
      }
      pagina++;
    }

    // 2) busca os detalhes de cada filme novo (5 por vez) e grava no banco
    var feitos = 0;
    for (var i = 0; i < novos.length; i += 5) {
      final fatia = novos.skip(i).take(5).toList();
      await Future.wait(fatia.map((id) async {
        try {
          final filme = await tmdb.filmeCompleto(id);
          await db.inserir(filme);
          r.importados++;
        } catch (_) {
          r.falhas++;
        }
      }));
      feitos += fatia.length;
      progresso?.call(feitos, novos.length);
    }
    return r;
  }

  /// Importa um único filme. Devolve false se ele já estava no banco.
  Future<bool> importarUm(int tmdbId) async {
    if ((await db.idsTmdb()).contains(tmdbId)) return false;
    final filme = await tmdb.filmeCompleto(tmdbId);
    await db.inserir(filme);
    return true;
  }
}