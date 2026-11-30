import 'package:flutter/material.dart';

import '../db/filme_db.dart';
import '../models/filme.dart';

/// Cadastro (filme == null) e edição de filmes no banco.
class FormPage extends StatefulWidget {
  final Filme? filme;
  const FormPage({super.key, this.filme});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _chave = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _ano;
  late final TextEditingController _generos;
  late final TextEditingController _paises;
  late final TextEditingController _idiomas;
  late final TextEditingController _duracao;
  late final TextEditingController _diretores;
  late final TextEditingController _sinopse;
  late final TextEditingController _capa;
  late final TextEditingController _nota;

  bool get _editando => widget.filme != null;

  @override
  void initState() {
    super.initState();
    final f = widget.filme;
    _nome = TextEditingController(text: f?.nome);
    _ano = TextEditingController(text: f?.ano?.toString());
    _generos = TextEditingController(text: f?.generos.join(', '));
    _paises = TextEditingController(text: f?.paises.join(', '));
    _idiomas = TextEditingController(text: f?.idiomas.join(', '));
    _duracao = TextEditingController(text: f?.duracao?.toString());
    _diretores = TextEditingController(text: f?.diretores.join(', '));
    _sinopse = TextEditingController(text: f?.sinopse);
    _capa = TextEditingController(text: f?.capa);
    _nota = TextEditingController(text: f?.nota?.toString());
  }

  @override
  void dispose() {
    for (final c in [_nome, _ano, _generos, _paises, _idiomas, _duracao, _diretores, _sinopse, _capa, _nota]) {
      c.dispose();
    }
    super.dispose();
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// "ação, drama" -> ["Ação", "Drama"] (sem repetidos)
  List<String> _lista(String texto) => texto
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .map(_cap)
      .toSet()
      .toList();

  double? _num(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  String? _obrigatorio(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final f = widget.filme ?? Filme(nome: '');
    f.nome = _nome.text.trim();
    f.ano = int.parse(_ano.text.trim());
    f.generos = _lista(_generos.text);
    f.paises = _lista(_paises.text);
    f.idiomas = _lista(_idiomas.text);
    f.diretores = _lista(_diretores.text);
    f.duracao = int.tryParse(_duracao.text.trim());
    f.sinopse = _sinopse.text.trim();
    f.capa = _capa.text.trim();
    f.nota = _num(_nota.text);
    if (_editando) {
      await FilmeDb.instance.atualizar(f);
    } else {
      await FilmeDb.instance.inserir(f);
    }
    if (mounted) Navigator.pop(context, true);
  }

  InputDecoration _dec(String rotulo, {String? ajuda}) =>
      InputDecoration(labelText: rotulo, helperText: ajuda, border: const OutlineInputBorder());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar filme' : 'Novo filme')),
      body: Form(
        key: _chave,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: _nome, decoration: _dec('Nome *'), validator: _obrigatorio),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ano,
              keyboardType: TextInputType.number,
              decoration: _dec('Ano de lançamento *'),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n < 1888 || n > 2100) return 'Informe um ano válido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _generos,
              decoration: _dec('Gêneros', ajuda: 'Separe por vírgula. Ex.: Ação, Ficção científica'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _paises,
              decoration: _dec('Países de origem', ajuda: 'Separe por vírgula. Ex.: Estados Unidos, Reino Unido'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _idiomas,
              decoration: _dec('Idiomas', ajuda: 'Separe por vírgula. Ex.: Inglês, Francês'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _diretores,
              decoration: _dec('Direção', ajuda: 'Separe por vírgula'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _duracao,
                    keyboardType: TextInputType.number,
                    decoration: _dec('Duração (min)'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = int.tryParse(v.trim());
                      return (n == null || n < 0) ? 'Número inválido' : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _nota,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: _dec('Nota (0 a 10)'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = _num(v);
                      return (n == null || n < 0 || n > 10) ? 'Entre 0 e 10' : null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _sinopse, maxLines: 4, decoration: _dec('Sinopse')),
            const SizedBox(height: 12),
            TextFormField(
              controller: _capa,
              keyboardType: TextInputType.url,
              decoration: _dec('Capa (URL da imagem)'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}