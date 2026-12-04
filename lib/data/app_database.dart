import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Banco local do Ritmo (SQLite). Um único arquivo: ritmo.db.
/// Para mudar a estrutura no futuro: aumente [_versao] e trate em onUpgrade.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const int _versao = 1;
  Database? _db;

  Future<Database> get db async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'ritmo.db');
    return openDatabase(
      caminho,
      version: _versao,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (d, versao) async {
        for (final sql in _tabelas) {
          await d.execute(sql);
        }
        for (final sql in _sementes) {
          await d.execute(sql);
        }
      },
    );
  }

  Future<void> fechar() async {
    await _db?.close();
    _db = null;
  }

  static const List<String> _tabelas = [
    '''CREATE TABLE perfil (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      nome TEXT NOT NULL DEFAULT '',
      altura_cm REAL,
      nascimento TEXT,
      sexo TEXT CHECK (sexo IN ('M', 'F')),
      nivel_atividade TEXT NOT NULL DEFAULT 'moderada',
      treinos_por_semana INTEGER NOT NULL DEFAULT 3 CHECK (treinos_por_semana BETWEEN 1 AND 7)
    )''',
    '''CREATE TABLE exercicio (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      grupo TEXT
    )''',
    '''CREATE TABLE treino (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      descricao TEXT,
      modelo_pronto INTEGER NOT NULL DEFAULT 0,
      criado_em TEXT NOT NULL
    )''',
    '''CREATE TABLE treino_exercicio (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      treino_id INTEGER NOT NULL REFERENCES treino(id) ON DELETE CASCADE,
      exercicio_id INTEGER NOT NULL REFERENCES exercicio(id),
      ordem INTEGER NOT NULL,
      series INTEGER NOT NULL DEFAULT 3,
      reps INTEGER NOT NULL DEFAULT 10,
      carga_kg REAL
    )''',
    '''CREATE TABLE sessao (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      treino_id INTEGER REFERENCES treino(id) ON DELETE SET NULL,
      nome_treino TEXT,
      inicio TEXT NOT NULL,
      fim TEXT,
      status TEXT NOT NULL DEFAULT 'em_andamento',
      duracao_seg INTEGER
    )''',
    '''CREATE TABLE serie (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sessao_id INTEGER NOT NULL REFERENCES sessao(id) ON DELETE CASCADE,
      exercicio_id INTEGER NOT NULL REFERENCES exercicio(id),
      numero INTEGER NOT NULL,
      kg REAL,
      reps INTEGER,
      feita INTEGER NOT NULL DEFAULT 0,
      observacao TEXT,
      feita_em TEXT
    )''',
    '''CREATE TABLE registro_peso (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      data TEXT NOT NULL UNIQUE,
      peso_kg REAL NOT NULL
    )''',
    '''CREATE TABLE medida (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      data TEXT NOT NULL,
      tipo TEXT NOT NULL,
      valor_cm REAL NOT NULL
    )''',
    '''CREATE TABLE meta (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      peso_inicial_kg REAL NOT NULL,
      peso_meta_kg REAL NOT NULL,
      data_inicio TEXT NOT NULL,
      data_alvo TEXT,
      ativa INTEGER NOT NULL DEFAULT 1
    )''',
    '''CREATE TABLE calculo_meta (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      data TEXT NOT NULL,
      peso_kg REAL NOT NULL,
      altura_cm REAL NOT NULL,
      idade INTEGER NOT NULL,
      sexo TEXT NOT NULL,
      nivel_atividade TEXT NOT NULL,
      tmb REAL NOT NULL,
      gasto REAL NOT NULL,
      deficit INTEGER NOT NULL,
      meta_kcal REAL NOT NULL
    )''',
    '''CREATE TABLE conquista (
      chave TEXT PRIMARY KEY,
      desbloqueada_em TEXT
    )''',
    '''CREATE TABLE estado_xp (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      xp_total INTEGER NOT NULL DEFAULT 0,
      nivel INTEGER NOT NULL DEFAULT 1,
      streak_dias INTEGER NOT NULL DEFAULT 0,
      ultima_data_qualificante TEXT,
      timezone TEXT,
      penalidade_pendente_pct INTEGER NOT NULL DEFAULT 0
    )''',
    '''CREATE TABLE config (
      chave TEXT PRIMARY KEY,
      valor TEXT NOT NULL
    )''',
    'CREATE INDEX idx_serie_sessao ON serie(sessao_id)',
    'CREATE INDEX idx_serie_exercicio ON serie(exercicio_id, feita_em)',
    'CREATE INDEX idx_medida_tipo_data ON medida(tipo, data)',
    'CREATE INDEX idx_sessao_status ON sessao(status, inicio)',
  ];

  static const List<String> _sementes = [
    'INSERT INTO perfil (id) VALUES (1)',
    'INSERT INTO estado_xp (id) VALUES (1)',
    "INSERT INTO config (chave, valor) VALUES ('cor_accent', 'violeta')",
  ];
}
