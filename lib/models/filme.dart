/// Filme do catálogo (linha da tabela `filmes` do SQLite).
/// Pode ter sido importado do TMDB (tmdbId preenchido) ou cadastrado à mão.
class Filme {
  int? id; // id local (autoincremento)
  int? tmdbId; // id no TMDB; null = cadastrado manualmente
  String nome;
  String nomeOriginal;
  int? ano;
  String dataLancamento; // dd/mm/aaaa ou vazio
  String tagline;
  String sinopse;
  String capa; // URL do pôster
  String fundo; // URL do banner
  int? duracao; // minutos
  String status;
  List<String> generos;
  List<String> paises;
  List<String> idiomas;
  List<String> produtoras;
  List<String> diretores;
  List<String> elenco;
  double? nota; // 0 a 10
  int votos;
  int? estrelas; // avaliação do usuário (1 a 5)

  Filme({
    this.id,
    this.tmdbId,
    required this.nome,
    this.nomeOriginal = '',
    this.ano,
    this.dataLancamento = '',
    this.tagline = '',
    this.sinopse = '',
    this.capa = '',
    this.fundo = '',
    this.duracao,
    this.status = '',
    List<String>? generos,
    List<String>? paises,
    List<String>? idiomas,
    List<String>? produtoras,
    List<String>? diretores,
    List<String>? elenco,
    this.nota,
    this.votos = 0,
    this.estrelas,
  })  : generos = generos ?? [],
        paises = paises ?? [],
        idiomas = idiomas ?? [],
        produtoras = produtoras ?? [],
        diretores = diretores ?? [],
        elenco = elenco ?? [];

  // Listas são guardadas em uma coluna de texto, separadas por "|".
  static String _juntar(List<String> l) => l.map((e) => e.replaceAll('|', '/')).join('|');
  static List<String> _separar(Object? v) =>
      ((v as String?) ?? '').split('|').where((e) => e.isNotEmpty).toList();

  Map<String, Object?> toMap() => {
        'id': id,
        'tmdb_id': tmdbId,
        'nome': nome,
        'nome_original': nomeOriginal,
        'ano': ano,
        'data_lancamento': dataLancamento,
        'tagline': tagline,
        'sinopse': sinopse,
        'capa': capa,
        'fundo': fundo,
        'duracao': duracao,
        'status': status,
        'generos': _juntar(generos),
        'paises': _juntar(paises),
        'idiomas': _juntar(idiomas),
        'produtoras': _juntar(produtoras),
        'diretores': _juntar(diretores),
        'elenco': _juntar(elenco),
        'nota': nota,
        'votos': votos,
        'estrelas': estrelas,
      };

  factory Filme.fromMap(Map<String, Object?> m) => Filme(
        id: m['id'] as int,
        tmdbId: m['tmdb_id'] as int?,
        nome: m['nome'] as String,
        nomeOriginal: (m['nome_original'] as String?) ?? '',
        ano: m['ano'] as int?,
        dataLancamento: (m['data_lancamento'] as String?) ?? '',
        tagline: (m['tagline'] as String?) ?? '',
        sinopse: (m['sinopse'] as String?) ?? '',
        capa: (m['capa'] as String?) ?? '',
        fundo: (m['fundo'] as String?) ?? '',
        duracao: m['duracao'] as int?,
        status: (m['status'] as String?) ?? '',
        generos: _separar(m['generos']),
        paises: _separar(m['paises']),
        idiomas: _separar(m['idiomas']),
        produtoras: _separar(m['produtoras']),
        diretores: _separar(m['diretores']),
        elenco: _separar(m['elenco']),
        nota: (m['nota'] as num?)?.toDouble(),
        votos: (m['votos'] as int?) ?? 0,
        estrelas: m['estrelas'] as int?,
      );
}