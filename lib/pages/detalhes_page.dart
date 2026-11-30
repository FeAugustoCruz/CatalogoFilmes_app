import 'package:flutter/material.dart';

import '../db/filme_db.dart';
import '../models/filme.dart';
import '../widgets/filme_card.dart';
import 'form_page.dart';

/// Todas as informações de um filme do catálogo (lidas do banco, funciona offline).
class DetalhesPage extends StatefulWidget {
  final Filme filme;
  const DetalhesPage({super.key, required this.filme});

  @override
  State<DetalhesPage> createState() => _DetalhesPageState();
}

class _DetalhesPageState extends State<DetalhesPage> {
  final _db = FilmeDb.instance;
  late Filme _f;

  @override
  void initState() {
    super.initState();
    _f = widget.filme;
  }

  Future<void> _editar() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(filme: _f)),
    );
    if (ok != true) return;
    final novo = await _db.buscarPorId(_f.id!);
    if (mounted && novo != null) setState(() => _f = novo);
  }

  Future<void> _excluir() async {
    if (!await confirmarExclusao(context, _f)) return;
    await _db.excluir(_f.id!);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _avaliar(int estrelas) async {
    final novo = _f.estrelas == estrelas ? null : estrelas; // mesma estrela = apaga a nota
    await _db.avaliar(_f.id!, novo);
    if (mounted) setState(() => _f.estrelas = novo);
  }

  String _duracao(int min) => min >= 60 ? '${min ~/ 60}h ${min % 60}min' : '${min}min';

  Widget _secao(String titulo, String texto) {
    if (texto.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(texto),
        ],
      ),
    );
  }

  Widget _semCapa() => Container(
        width: 120,
        height: 180,
        color: Colors.grey.shade300,
        child: const Icon(Icons.movie, size: 40),
      );

  @override
  Widget build(BuildContext context) {
    final f = _f;
    final tema = Theme.of(context);
    final nota = textoNota(f);
    final meta = [
      if (f.dataLancamento.isNotEmpty) f.dataLancamento else if (f.ano != null) '${f.ano}',
      if (f.duracao != null) _duracao(f.duracao!),
      if (f.status.isNotEmpty) f.status,
    ].join(' • ');

    return Scaffold(
      appBar: AppBar(
        title: Text(f.nome, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: _editar),
          IconButton(tooltip: 'Excluir', icon: const Icon(Icons.delete_outline), onPressed: _excluir),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (f.fundo.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              // Banner no formato de capa do Twitter (3:1), com altura máxima de 180.
              child: LayoutBuilder(
                builder: (context, c) {
                  final altura = (c.maxWidth / 3).clamp(0.0, 180.0).toDouble();
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      f.fundo,
                      width: c.maxWidth,
                      height: altura,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  );
                },
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: f.capa.isEmpty
                    ? _semCapa()
                    : Image.network(
                        f.capa,
                        width: 120,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _semCapa(),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.nome,
                        style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    if (f.nomeOriginal.isNotEmpty && f.nomeOriginal != f.nome)
                      Text('Título original: ${f.nomeOriginal}', style: tema.textTheme.bodySmall),
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(meta, style: tema.textTheme.bodyMedium),
                    ],
                    if (f.tagline.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('"${f.tagline}"',
                          style: tema.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                    ],
                    if (nota != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Flexible(child: Text(nota)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (f.generos.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in f.generos) Chip(label: Text(g), visualDensity: VisualDensity.compact),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Sua nota: ', style: tema.textTheme.bodyMedium),
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () => _avaliar(i),
                  child: Icon(
                    i <= (f.estrelas ?? 0) ? Icons.star : Icons.star_border,
                    color: tema.colorScheme.primary,
                    size: 32,
                  ),
                ),
            ],
          ),
          _secao('Sinopse', f.sinopse.isEmpty ? 'Sem sinopse cadastrada.' : f.sinopse),
          _secao('Direção', f.diretores.join(', ')),
          _secao('Elenco principal', f.elenco.join('\n')),
          _secao('Produtoras', f.produtoras.join(', ')),
          _secao('País de origem', f.paises.join(', ')),
          _secao('Idiomas', f.idiomas.join(', ')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}