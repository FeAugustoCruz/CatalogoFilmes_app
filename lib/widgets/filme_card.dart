import 'package:flutter/material.dart';

import '../models/filme.dart';

/// Texto da nota: "TMDB: 8.4/10 (123 votos)" para importados, "Nota: 8.0/10" para manuais.
String? textoNota(Filme f) {
  if (f.tmdbId != null) {
    if (f.nota == null || f.votos == 0) return 'TMDB: sem avaliações';
    return 'TMDB: ${f.nota!.toStringAsFixed(1)}/10 (${f.votos} votos)';
  }
  return f.nota == null ? null : 'Nota: ${f.nota!.toStringAsFixed(1)}/10';
}

/// Card de um filme da lista do catálogo.
class FilmeCard extends StatelessWidget {
  final Filme filme;
  final VoidCallback onTap;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;
  final ValueChanged<int> onAvaliar;

  const FilmeCard({
    super.key,
    required this.filme,
    required this.onTap,
    required this.onEditar,
    required this.onExcluir,
    required this.onAvaliar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final linha = [
      if (filme.ano != null) '${filme.ano}',
      if (filme.paises.isNotEmpty) filme.paises.join(', '),
    ].join(' • ');
    final nota = textoNota(filme);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Capa(url: filme.capa),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(filme.nome,
                        style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(linha.isEmpty ? 'Sem data' : linha, style: tema.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    if (filme.generos.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final g in filme.generos)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: tema.colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(g, style: const TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                    if (nota != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(nota, style: tema.textTheme.bodySmall),
                        ],
                      ),
                    ],
                    if (filme.sinopse.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(filme.sinopse,
                          maxLines: 3, overflow: TextOverflow.ellipsis, style: tema.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text('Sua nota: ', style: tema.textTheme.bodySmall),
                        for (var i = 1; i <= 5; i++)
                          GestureDetector(
                            onTap: () => onAvaliar(i),
                            child: Icon(
                              i <= (filme.estrelas ?? 0) ? Icons.star : Icons.star_border,
                              color: tema.colorScheme.primary,
                              size: 26,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEditar,
                  ),
                  IconButton(
                    tooltip: 'Excluir',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onExcluir,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Capa extends StatelessWidget {
  final String url;
  const _Capa({required this.url});

  @override
  Widget build(BuildContext context) {
    final vazio = Container(
      width: 70,
      height: 100,
      color: Colors.grey.shade300,
      child: const Icon(Icons.movie, size: 32),
    );
    if (url.isEmpty) return vazio;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(url,
          width: 70, height: 100, fit: BoxFit.cover, errorBuilder: (_, __, ___) => vazio),
    );
  }
}

Future<bool> confirmarExclusao(BuildContext context, Filme f) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Excluir filme'),
      content: Text('Excluir "${f.nome}" do catálogo? Essa ação não pode ser desfeita.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
      ],
    ),
  );
  return ok ?? false;
}