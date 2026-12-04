import 'package:sqflite/sqflite.dart';

import 'app_database.dart';
import 'models.dart';

/// Data de hoje no fuso local do celular: "yyyy-MM-dd".
String hoje() => DateTime.now().toIso8601String().substring(0, 10);

/// Data e hora atuais no fuso local: "yyyy-MM-ddTHH:mm:ss".
String agora() => DateTime.now().toIso8601String().substring(0, 19);

abstract class _Repo {
  Future<Database> get _db => AppDatabase.instance.db;
}

class PerfilRepository extends _Repo {
  Future<Perfil> obter() async {
    final d = await _db;
    final r = await d.query('perfil', where: 'id = 1');
    return Perfil.fromMap(r.first);
  }

  Future<void> salvar(Perfil p) async {
    final d = await _db;
    await d.insert('perfil', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

class ExercicioRepository extends _Repo {
  Future<List<Exercicio>> listar() async {
    final d = await _db;
    final r = await d.query('exercicio', orderBy: 'nome COLLATE NOCASE');
    return r.map(Exercicio.fromMap).toList();
  }

  Future<int> inserir(Exercicio e) async {
    final d = await _db;
    return d.insert('exercicio', e.toMap());
  }

  Future<void> atualizar(Exercicio e) async {
    final d = await _db;
    await d.update('exercicio', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  /// Falha se o exercício estiver em algum treino ou série (protege o histórico).
  Future<void> excluir(int id) async {
    final d = await _db;
    await d.delete('exercicio', where: 'id = ?', whereArgs: [id]);
  }
}

class TreinoRepository extends _Repo {
  /// [modelosProntos]: null = todos, true = só modelos, false = só os do usuário.
  Future<List<Treino>> listar({bool? modelosProntos}) async {
    final d = await _db;
    final r = await d.query(
      'treino',
      where: modelosProntos == null ? null : 'modelo_pronto = ?',
      whereArgs: modelosProntos == null ? null : [modelosProntos ? 1 : 0],
      orderBy: 'id',
    );
    return r.map((m) => Treino.fromMap(m)).toList();
  }

  /// Treino com a lista de exercícios planejados.
  Future<Treino?> obter(int id) async {
    final d = await _db;
    final r = await d.query('treino', where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty) return null;
    final itens = await d.rawQuery(
      'SELECT te.*, e.nome AS exercicio_nome '
      'FROM treino_exercicio te JOIN exercicio e ON e.id = te.exercicio_id '
      'WHERE te.treino_id = ? ORDER BY te.ordem',
      [id],
    );
    return Treino.fromMap(r.first, exercicios: itens.map(TreinoExercicio.fromMap).toList());
  }

  Future<int> inserir(Treino t) async {
    final d = await _db;
    return d.transaction((txn) async {
      final id = await txn.insert('treino', t.toMap());
      for (var i = 0; i < t.exercicios.length; i++) {
        await txn.insert('treino_exercicio', t.exercicios[i].toMap(treinoId: id, ordem: i));
      }
      return id;
    });
  }

  Future<void> atualizar(Treino t) async {
    final d = await _db;
    await d.transaction((txn) async {
      await txn.update('treino', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
      await txn.delete('treino_exercicio', where: 'treino_id = ?', whereArgs: [t.id]);
      for (var i = 0; i < t.exercicios.length; i++) {
        await txn.insert('treino_exercicio', t.exercicios[i].toMap(treinoId: t.id!, ordem: i));
      }
    });
  }

  Future<void> excluir(int id) async {
    final d = await _db;
    await d.delete('treino', where: 'id = ?', whereArgs: [id]);
  }
}

class SessaoRepository extends _Repo {
  /// Começa uma sessão de treino e devolve o id.
  Future<int> iniciar(Treino t) async {
    final d = await _db;
    return d.insert(
      'sessao',
      Sessao(treinoId: t.id, nomeTreino: t.nome, inicio: agora()).toMap(),
    );
  }

  /// Sessão que ficou aberta (para o botão "Retomar treino"), se houver.
  Future<Sessao?> emAndamento() async {
    final d = await _db;
    final r = await d.query(
      'sessao',
      where: "status = 'em_andamento'",
      orderBy: 'id DESC',
      limit: 1,
    );
    return r.isEmpty ? null : Sessao.fromMap(r.first);
  }

  Future<int> registrarSerie(Serie s) async {
    final d = await _db;
    return d.insert('serie', s.toMap());
  }

  Future<void> atualizarSerie(Serie s) async {
    final d = await _db;
    await d.update('serie', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<List<Serie>> listarSeries(int sessaoId) async {
    final d = await _db;
    final r = await d.query(
      'serie',
      where: 'sessao_id = ?',
      whereArgs: [sessaoId],
      orderBy: 'exercicio_id, numero',
    );
    return r.map(Serie.fromMap).toList();
  }

  Future<void> concluir(int sessaoId) async {
    final d = await _db;
    final r = await d.query('sessao', where: 'id = ?', whereArgs: [sessaoId]);
    if (r.isEmpty) return;
    final inicio = DateTime.parse(r.first['inicio'] as String);
    final fim = DateTime.now();
    await d.update(
      'sessao',
      {
        'fim': fim.toIso8601String().substring(0, 19),
        'status': 'concluida',
        'duracao_seg': fim.difference(inicio).inSeconds,
      },
      where: 'id = ?',
      whereArgs: [sessaoId],
    );
  }

  Future<void> cancelar(int sessaoId) async {
    final d = await _db;
    await d.update('sessao', {'status': 'cancelada', 'fim': agora()},
        where: 'id = ?', whereArgs: [sessaoId]);
  }

  /// Sessões concluídas, da mais recente para a mais antiga.
  Future<List<Sessao>> historico({int limite = 50}) async {
    final d = await _db;
    final r = await d.query(
      'sessao',
      where: "status = 'concluida'",
      orderBy: 'inicio DESC',
      limit: limite,
    );
    return r.map(Sessao.fromMap).toList();
  }

  /// "Última vez": a série feita mais recente deste exercício.
  /// Use [excluirSessaoId] para ignorar a sessão atual.
  Future<Serie?> ultimaCarga(int exercicioId, {int? excluirSessaoId}) async {
    final d = await _db;
    final r = await d.query(
      'serie',
      where: excluirSessaoId == null
          ? 'exercicio_id = ? AND feita = 1'
          : 'exercicio_id = ? AND feita = 1 AND sessao_id != ?',
      whereArgs: excluirSessaoId == null ? [exercicioId] : [exercicioId, excluirSessaoId],
      orderBy: 'feita_em DESC, id DESC',
      limit: 1,
    );
    return r.isEmpty ? null : Serie.fromMap(r.first);
  }
}

class PesoRepository extends _Repo {
  /// Um registro por dia: se já existir peso na data, ele é substituído.
  Future<void> registrar(double pesoKg, {String? data}) async {
    final d = await _db;
    await d.insert(
      'registro_peso',
      RegistroPeso(data: data ?? hoje(), pesoKg: pesoKg).toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Do mais antigo para o mais novo. [desde] = "yyyy-MM-dd".
  Future<List<RegistroPeso>> listar({String? desde}) async {
    final d = await _db;
    final r = await d.query(
      'registro_peso',
      where: desde == null ? null : 'data >= ?',
      whereArgs: desde == null ? null : [desde],
      orderBy: 'data',
    );
    return r.map(RegistroPeso.fromMap).toList();
  }

  Future<RegistroPeso?> ultimo() async {
    final d = await _db;
    final r = await d.query('registro_peso', orderBy: 'data DESC', limit: 1);
    return r.isEmpty ? null : RegistroPeso.fromMap(r.first);
  }

  Future<void> excluir(String data) async {
    final d = await _db;
    await d.delete('registro_peso', where: 'data = ?', whereArgs: [data]);
  }
}

class MedidaRepository extends _Repo {
  Future<int> registrar(Medida m) async {
    final d = await _db;
    return d.insert('medida', m.toMap());
  }

  /// [tipo]: cintura | quadril | braco | peito. Do mais antigo para o mais novo.
  Future<List<Medida>> listar({String? tipo}) async {
    final d = await _db;
    final r = await d.query(
      'medida',
      where: tipo == null ? null : 'tipo = ?',
      whereArgs: tipo == null ? null : [tipo],
      orderBy: 'data, id',
    );
    return r.map(Medida.fromMap).toList();
  }

  Future<Medida?> ultima(String tipo) async {
    final d = await _db;
    final r = await d.query(
      'medida',
      where: 'tipo = ?',
      whereArgs: [tipo],
      orderBy: 'data DESC, id DESC',
      limit: 1,
    );
    return r.isEmpty ? null : Medida.fromMap(r.first);
  }

  Future<void> excluir(int id) async {
    final d = await _db;
    await d.delete('medida', where: 'id = ?', whereArgs: [id]);
  }
}

class MetaRepository extends _Repo {
  Future<Meta?> obterAtiva() async {
    final d = await _db;
    final r = await d.query('meta', where: 'ativa = 1', orderBy: 'id DESC', limit: 1);
    return r.isEmpty ? null : Meta.fromMap(r.first);
  }

  /// Salva uma nova meta e desativa as anteriores.
  Future<int> salvar(Meta m) async {
    final d = await _db;
    return d.transaction((txn) async {
      await txn.update('meta', {'ativa': 0});
      return txn.insert('meta', Meta(
        pesoInicialKg: m.pesoInicialKg,
        pesoMetaKg: m.pesoMetaKg,
        dataInicio: m.dataInicio,
        dataAlvo: m.dataAlvo,
      ).toMap());
    });
  }
}

class CalculoMetaRepository extends _Repo {
  Future<int> inserir(CalculoMeta c) async {
    final d = await _db;
    return d.insert('calculo_meta', c.toMap());
  }

  Future<List<CalculoMeta>> listar({int limite = 50}) async {
    final d = await _db;
    final r = await d.query('calculo_meta', orderBy: 'data DESC, id DESC', limit: limite);
    return r.map(CalculoMeta.fromMap).toList();
  }
}

class XpRepository extends _Repo {
  Future<EstadoXp> obter() async {
    final d = await _db;
    final r = await d.query('estado_xp', where: 'id = 1');
    return EstadoXp.fromMap(r.first);
  }

  Future<void> salvar(EstadoXp e) async {
    final d = await _db;
    await d.insert('estado_xp', e.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

class ConquistaRepository extends _Repo {
  Future<List<Conquista>> listar() async {
    final d = await _db;
    final r = await d.query('conquista', orderBy: 'chave');
    return r.map(Conquista.fromMap).toList();
  }

  Future<void> desbloquear(String chave) async {
    final d = await _db;
    await d.insert(
      'conquista',
      Conquista(chave: chave, desbloqueadaEm: agora()).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

/// Configurações simples chave/valor (ex.: cor_accent = violeta).
class ConfigRepository extends _Repo {
  Future<String?> ler(String chave) async {
    final d = await _db;
    final r = await d.query('config', where: 'chave = ?', whereArgs: [chave]);
    return r.isEmpty ? null : r.first['valor'] as String;
  }

  Future<void> gravar(String chave, String valor) async {
    final d = await _db;
    await d.insert('config', {'chave': chave, 'valor': valor},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
