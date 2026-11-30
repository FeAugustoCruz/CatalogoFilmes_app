import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/filme.dart';

/// Banco local (SQLite): o catálogo de filmes e o CRUD.
class FilmeDb {
  static final FilmeDb instance = FilmeDb._();
  FilmeDb._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'catalogo_filmes.db');
    return openDatabase(
      caminho,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE filmes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tmdb_id INTEGER UNIQUE,
          nome TEXT NOT NULL,
          nome_original TEXT NOT NULL DEFAULT '',
          ano INTEGER,
          data_lancamento TEXT NOT NULL DEFAULT '',
          tagline TEXT NOT NULL DEFAULT '',
          sinopse TEXT NOT NULL DEFAULT '',
          capa TEXT NOT NULL DEFAULT '',
          fundo TEXT NOT NULL DEFAULT '',
          duracao INTEGER,
          status TEXT NOT NULL DEFAULT '',
          generos TEXT NOT NULL DEFAULT '',
          paises TEXT NOT NULL DEFAULT '',
          idiomas TEXT NOT NULL DEFAULT '',
          produtoras TEXT NOT NULL DEFAULT '',
          diretores TEXT NOT NULL DEFAULT '',
          elenco TEXT NOT NULL DEFAULT '',
          nota REAL,
          votos INTEGER NOT NULL DEFAULT 0,
          estrelas INTEGER
        )
      '''),
    );
  }

  // ---- CREATE
  Future<int> inserir(Filme f) async {
    final mapa = f.toMap()..remove('id');
    final id = await (await _database).insert('filmes', mapa);
    f.id = id;
    return id;
  }

  // ---- READ
  Future<List<Filme>> todos() async {
    final rows = await (await _database).query('filmes', orderBy: 'nome COLLATE NOCASE');
    return rows.map(Filme.fromMap).toList();
  }

  Future<Filme?> buscarPorId(int id) async {
    final rows = await (await _database).query('filmes', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Filme.fromMap(rows.first);
  }

  /// Ids do TMDB que já estão no banco (para não importar o mesmo filme duas vezes).
  Future<Set<int>> idsTmdb() async {
    final rows = await (await _database)
        .query('filmes', columns: ['tmdb_id'], where: 'tmdb_id IS NOT NULL');
    return {for (final r in rows) r['tmdb_id'] as int};
  }

  // ---- UPDATE
  Future<void> atualizar(Filme f) async => (await _database)
      .update('filmes', f.toMap(), where: 'id = ?', whereArgs: [f.id]);

  Future<void> avaliar(int id, int? estrelas) async => (await _database)
      .update('filmes', {'estrelas': estrelas}, where: 'id = ?', whereArgs: [id]);

  // ---- DELETE
  Future<void> excluir(int id) async =>
      (await _database).delete('filmes', where: 'id = ?', whereArgs: [id]);
}