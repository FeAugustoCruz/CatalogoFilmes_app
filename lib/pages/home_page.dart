import 'package:flutter/material.dart';

import '../db/filme_db.dart';
import '../models/filme.dart';
import '../widgets/filme_card.dart';
import 'detalhes_page.dart';
import 'form_page.dart';
import 'importar_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _db = FilmeDb.instance;
  List<Filme> _todos = [];
  bool _carregando = true;
  String _termo = '';
  final Set<String> _generosSel = {};
  bool _todosGeneros = true; // true = o filme precisa ter TODOS os gêneros marcados
  String? _pais;
  int? _ano;

  // Opções dos dropdowns: só o que existe no banco.
  List<String> _opcoes(List<String> Function(Filme) pegar) {
    final s = <String>{};
    for (final f in _todos) {
      s.addAll(pegar(f));
    }
    return s.toList()..sort();
  }

  List<String> get _generos => _opcoes((f) => f.generos);
  List<String> get _paises => _opcoes((f) => f.paises);
  List<int> get _anos =>
      ({for (final f in _todos) if (f.ano != null) f.ano!}.toList()..sort((a, b) => b.compareTo(a)));

  List<Filme> get _visiveis => _todos.where((f) {
        if (_termo.isNotEmpty && !f.nome.toLowerCase().contains(_termo.toLowerCase())) return false;
        if (_generosSel.isNotEmpty) {
          final casa = _todosGeneros
              ? _generosSel.every(f.generos.contains)
              : _generosSel.any(f.generos.contains);
          if (!casa) return false;
        }
        if (_pais != null && !f.paises.contains(_pais)) return false;
        if (_ano != null && f.ano != _ano) return false;
        return true;
      }).toList();

  bool get _temFiltro => _generosSel.isNotEmpty || _pais != null || _ano != null;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final todos = await _db.todos();
    if (!mounted) return;
    setState(() {
      _todos = todos;
      _carregando = false;
      // Se um filtro escolhido deixou de existir (ex.: filme excluído), limpa.
      _generosSel.retainAll(_generos);
      if (_pais != null && !_paises.contains(_pais)) _pais = null;
      if (_ano != null && !_anos.contains(_ano)) _ano = null;
    });
  }

  Future<void> _novo() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormPage()),
    );
    if (ok == true) _carregar();
  }

  Future<void> _editar(Filme f) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(filme: f)),
    );
    if (ok == true) _carregar();
  }

  Future<void> _excluir(Filme f) async {
    if (!await confirmarExclusao(context, f)) return;
    await _db.excluir(f.id!);
    _carregar();
  }

  Future<void> _avaliar(Filme f, int estrelas) async {
    final novo = f.estrelas == estrelas ? null : estrelas; // mesma estrela = apaga a nota
    await _db.avaliar(f.id!, novo);
    if (mounted) setState(() => f.estrelas = novo);
  }

  Future<void> _abrirDetalhes(Filme f) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DetalhesPage(filme: f)));
    _carregar(); // pode ter sido editado, avaliado ou excluído lá dentro
  }

  Future<void> _importar() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ImportarPage()));
    _carregar();
  }

  /// Gênero: parece um dropdown, mas abre uma lista com caixas de seleção (vários gêneros).
  Widget _filtroGeneros() {
    final texto = _generosSel.isEmpty
        ? 'Todos'
        : _generosSel.length <= 2
            ? (_generosSel.toList()..sort()).join(', ')
            : '${_generosSel.length} selecionados';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Gênero: '),
        OutlinedButton(
          onPressed: _escolherGeneros,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text(texto), const Icon(Icons.arrow_drop_down)],
          ),
        ),
      ],
    );
  }

  Future<void> _escolherGeneros() async {
    final marcados = {..._generosSel};
    var todos = _todosGeneros;
    final aplicar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Filtrar por gênero'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exigir todos os marcados'),
                  subtitle: Text(todos
                      ? 'Só filmes que têm todos os gêneros marcados'
                      : 'Filmes que têm pelo menos um dos marcados'),
                  value: todos,
                  onChanged: (v) => setLocal(() => todos = v),
                ),
                const Divider(),
                for (final g in _generos)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(g),
                    value: marcados.contains(g),
                    onChanged: (v) => setLocal(() {
                      if (v == true) {
                        marcados.add(g);
                      } else {
                        marcados.remove(g);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => setLocal(marcados.clear), child: const Text('Limpar')),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Aplicar')),
          ],
        ),
      ),
    );
    if (aplicar == true) {
      setState(() {
        _generosSel
          ..clear()
          ..addAll(marcados);
        _todosGeneros = todos;
      });
    }
  }

  Widget _dropdown<T extends Object>(
    String rotulo,
    T? valor,
    List<T> opcoes,
    ValueChanged<T?> aoMudar,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$rotulo: '),
        DropdownButton<T?>(
          value: valor,
          items: [
            const DropdownMenuItem(value: null, child: Text('Todos')),
            for (final o in opcoes) DropdownMenuItem<T?>(value: o, child: Text('$o')),
          ],
          onChanged: aoMudar,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catálogo de Filmes (${_todos.length})'),
        actions: [
          IconButton(
            tooltip: 'Importar filmes da internet',
            icon: const Icon(Icons.cloud_download_outlined),
            onPressed: _importar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novo,
        icon: const Icon(Icons.add),
        label: const Text('Novo filme'),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _todos.isEmpty
              ? _vazio()
              : _conteudo(),
    );
  }

  Widget _vazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.movie_filter_outlined, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Seu catálogo está vazio.\n'
              'Importe filmes da internet (TMDB) para preencher o banco, '
              'ou cadastre um filme manualmente.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _importar,
              icon: const Icon(Icons.cloud_download_outlined),
              label: const Text('Importar filmes da internet'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _novo,
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar manualmente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _conteudo() {
    final visiveis = _visiveis;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Pesquisar filme por nome',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _termo = v.trim()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 20,
              runSpacing: 0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _filtroGeneros(),
                _dropdown<String>('País', _pais, _paises, (v) => setState(() => _pais = v)),
                _dropdown<int>('Ano', _ano, _anos, (v) => setState(() => _ano = v)),
                if (_temFiltro)
                  TextButton.icon(
                    icon: const Icon(Icons.clear),
                    label: const Text('Limpar filtros'),
                    onPressed: () => setState(() {
                      _generosSel.clear();
                      _pais = null;
                      _ano = null;
                    }),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: visiveis.isEmpty
              ? const Center(child: Text('Nenhum filme com esses filtros.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                  itemCount: visiveis.length,
                  itemBuilder: (_, i) {
                    final f = visiveis[i];
                    return FilmeCard(
                      filme: f,
                      onTap: () => _abrirDetalhes(f),
                      onEditar: () => _editar(f),
                      onExcluir: () => _excluir(f),
                      onAvaliar: (e) => _avaliar(f, e),
                    );
                  },
                ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: Text(
            'Filmes importados com dados e imagens do TMDB. Este produto usa a API do TMDB, '
            'mas não é endossado nem certificado por ele.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}