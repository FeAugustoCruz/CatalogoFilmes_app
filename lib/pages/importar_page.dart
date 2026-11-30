import 'package:flutter/material.dart';

import '../db/filme_db.dart';
import '../services/importador.dart';
import '../services/tmdb_service.dart';

/// Tela para povoar o banco com filmes do TMDB: em lote ou escolhendo por nome.
class ImportarPage extends StatelessWidget {
  const ImportarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final importador = Importador(TmdbService(), FilmeDb.instance);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Importar da internet'),
          bottom: const TabBar(tabs: [Tab(text: 'Em lote'), Tab(text: 'Buscar por nome')]),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [_LoteTab(importador), _BuscaTab(importador)],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(6),
              child: Text(
                'Dados e imagens fornecidos pelo TMDB. Este produto usa a API do TMDB, '
                'mas não é endossado nem certificado por ele.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ em lote
class _LoteTab extends StatefulWidget {
  final Importador importador;
  const _LoteTab(this.importador);

  @override
  State<_LoteTab> createState() => _LoteTabState();
}

class _LoteTabState extends State<_LoteTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String _fonte = 'popular';
  int _qtd = 40;
  bool _rodando = false;
  int _feitos = 0;
  int _total = 0;
  ResultadoImportacao? _resultado;
  String? _erro;

  Future<void> _iniciar() async {
    setState(() {
      _rodando = true;
      _feitos = 0;
      _total = _qtd;
      _resultado = null;
      _erro = null;
    });
    try {
      final r = await widget.importador.importarLote(
        fonte: _fonte,
        quantidade: _qtd,
        progresso: (feitos, total) {
          if (mounted) {
            setState(() {
              _feitos = feitos;
              _total = total;
            });
          }
        },
      );
      if (mounted) setState(() => _resultado = r);
    } catch (e) {
      if (mounted) setState(() => _erro = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _rodando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = _resultado;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Baixa filmes NOVOS do TMDB (com elenco, países, idiomas etc.) e grava no banco do app. '
          'Os que já estão no catálogo são pulados, e a busca continua até completar '
          'a quantidade pedida.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('Lista: '),
            DropdownButton<String>(
              value: _fonte,
              items: const [
                DropdownMenuItem(value: 'popular', child: Text('Mais populares')),
                DropdownMenuItem(value: 'top_rated', child: Text('Mais bem avaliados')),
              ],
              onChanged: _rodando ? null : (v) => setState(() => _fonte = v!),
            ),
            const SizedBox(width: 24),
            const Text('Filmes novos: '),
            DropdownButton<int>(
              value: _qtd,
              items: [
                for (final q in [20, 40, 60, 100]) DropdownMenuItem(value: q, child: Text('$q')),
              ],
              onChanged: _rodando ? null : (v) => setState(() => _qtd = v!),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _rodando ? null : _iniciar,
          icon: const Icon(Icons.cloud_download_outlined),
          label: Text(_rodando ? 'Importando...' : 'Importar'),
        ),
        if (_rodando) ...[
          const SizedBox(height: 16),
          LinearProgressIndicator(value: _total == 0 ? null : _feitos / _total),
          const SizedBox(height: 4),
          Text(_feitos == 0
              ? 'Procurando filmes novos...'
              : '$_feitos de $_total filmes importados'),
        ],
        if (_erro != null) ...[
          const SizedBox(height: 16),
          Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (r != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Importação concluída!\n'
                '• ${r.importados} filmes novos\n'
                '• ${r.jaExistiam} pulados (já estavam no catálogo)\n'
                '• ${r.falhas} com falha',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ------------------------------------------------------------------ por nome
class _BuscaTab extends StatefulWidget {
  final Importador importador;
  const _BuscaTab(this.importador);

  @override
  State<_BuscaTab> createState() => _BuscaTabState();
}

class _BuscaTabState extends State<_BuscaTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _controller = TextEditingController();
  List<ResumoTmdb> _resultados = [];
  Set<int> _noCatalogo = {};
  final Set<int> _importando = {};
  bool _buscando = false;
  bool _buscou = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarIds();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _carregarIds() async {
    final ids = await FilmeDb.instance.idsTmdb();
    if (mounted) setState(() => _noCatalogo = ids);
  }

  Future<void> _buscar() async {
    final termo = _controller.text.trim();
    if (termo.isEmpty) return;
    setState(() {
      _buscando = true;
      _erro = null;
    });
    try {
      final lista = await widget.importador.tmdb.pesquisar(termo);
      await _carregarIds();
      if (mounted) {
        setState(() {
          _resultados = lista;
          _buscou = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _erro = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _importar(ResumoTmdb r) async {
    setState(() => _importando.add(r.id));
    final msg = ScaffoldMessenger.of(context);
    try {
      await widget.importador.importarUm(r.id);
      if (mounted) setState(() => _noCatalogo.add(r.id));
      msg.showSnackBar(
        SnackBar(content: Text('"${r.nome}" importado.'), duration: const Duration(seconds: 1)),
      );
    } catch (e) {
      msg.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _importando.remove(r.id));
    }
  }

  Widget _miniCapa(String url) {
    final vazio = Container(
      width: 50,
      height: 75,
      color: Colors.grey.shade300,
      child: const Icon(Icons.movie),
    );
    if (url.isEmpty) return vazio;
    return Image.network(url, width: 50, height: 75, fit: BoxFit.cover, errorBuilder: (_, __, ___) => vazio);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _buscar(),
            decoration: InputDecoration(
              hintText: 'Digite o nome de um filme e aperte Enter',
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _buscar),
            ),
          ),
        ),
        Expanded(
          child: _buscando
              ? const Center(child: CircularProgressIndicator())
              : _erro != null
                  ? Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(_erro!)))
                  : !_buscou
                      ? const Center(child: Text('Pesquise um filme para importá-lo.'))
                      : _resultados.isEmpty
                          ? const Center(child: Text('Nenhum filme encontrado.'))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              itemCount: _resultados.length,
                              itemBuilder: (_, i) {
                                final r = _resultados[i];
                                return Card(
                                  child: ListTile(
                                    leading: _miniCapa(r.capa),
                                    title: Text('${r.nome}${r.ano == null ? '' : ' (${r.ano})'}'),
                                    subtitle: Text(r.sinopse, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    trailing: _importando.contains(r.id)
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : _noCatalogo.contains(r.id)
                                            ? const Tooltip(
                                                message: 'Já está no catálogo',
                                                child: Icon(Icons.check_circle, color: Colors.green),
                                              )
                                            : IconButton(
                                                tooltip: 'Importar para o catálogo',
                                                icon: const Icon(Icons.add_circle_outline),
                                                onPressed: () => _importar(r),
                                              ),
                                  ),
                                );
                              },
                            ),
        ),
      ],
    );
  }
}