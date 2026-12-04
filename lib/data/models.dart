/// Modelos do app Ritmo (Etapa 2).
/// Datas são texto ISO-8601: "yyyy-MM-dd" (dia) ou "yyyy-MM-ddTHH:mm:ss" (data e hora).
library;

typedef Linha = Map<String, Object?>;

double? _d(Object? v) => (v as num?)?.toDouble();

class Perfil {
  final String nome;
  final double? alturaCm;
  final String? nascimento; // yyyy-MM-dd
  final String? sexo; // 'M' ou 'F'
  final String nivelAtividade; // sedentario | leve | moderada | alta
  final int treinosPorSemana; // 1 a 7

  const Perfil({
    this.nome = '',
    this.alturaCm,
    this.nascimento,
    this.sexo,
    this.nivelAtividade = 'moderada',
    this.treinosPorSemana = 3,
  });

  Linha toMap() => {
        'id': 1,
        'nome': nome,
        'altura_cm': alturaCm,
        'nascimento': nascimento,
        'sexo': sexo,
        'nivel_atividade': nivelAtividade,
        'treinos_por_semana': treinosPorSemana,
      };

  factory Perfil.fromMap(Linha m) => Perfil(
        nome: (m['nome'] as String?) ?? '',
        alturaCm: _d(m['altura_cm']),
        nascimento: m['nascimento'] as String?,
        sexo: m['sexo'] as String?,
        nivelAtividade: (m['nivel_atividade'] as String?) ?? 'moderada',
        treinosPorSemana: (m['treinos_por_semana'] as int?) ?? 3,
      );
}

class Exercicio {
  final int? id;
  final String nome;
  final String? grupo; // ex.: peito, costas, pernas

  const Exercicio({this.id, required this.nome, this.grupo});

  Linha toMap() => {'id': id, 'nome': nome, 'grupo': grupo};

  factory Exercicio.fromMap(Linha m) => Exercicio(
        id: m['id'] as int?,
        nome: m['nome'] as String,
        grupo: m['grupo'] as String?,
      );
}

/// Exercício dentro de um treino (planejado).
class TreinoExercicio {
  final int? id;
  final int exercicioId;
  final String? exercicioNome; // só vem preenchido nas consultas com JOIN
  final int series;
  final int reps;
  final double? cargaKg;

  const TreinoExercicio({
    this.id,
    required this.exercicioId,
    this.exercicioNome,
    this.series = 3,
    this.reps = 10,
    this.cargaKg,
  });

  Linha toMap({required int treinoId, required int ordem}) => {
        'id': id,
        'treino_id': treinoId,
        'exercicio_id': exercicioId,
        'ordem': ordem,
        'series': series,
        'reps': reps,
        'carga_kg': cargaKg,
      };

  factory TreinoExercicio.fromMap(Linha m) => TreinoExercicio(
        id: m['id'] as int?,
        exercicioId: m['exercicio_id'] as int,
        exercicioNome: m['exercicio_nome'] as String?,
        series: (m['series'] as int?) ?? 3,
        reps: (m['reps'] as int?) ?? 10,
        cargaKg: _d(m['carga_kg']),
      );
}

class Treino {
  final int? id;
  final String nome;
  final String? descricao;
  final bool modeloPronto;
  final String? criadoEm;
  final List<TreinoExercicio> exercicios;

  const Treino({
    this.id,
    required this.nome,
    this.descricao,
    this.modeloPronto = false,
    this.criadoEm,
    this.exercicios = const [],
  });

  Linha toMap() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'modelo_pronto': modeloPronto ? 1 : 0,
        'criado_em': criadoEm ?? DateTime.now().toIso8601String().substring(0, 19),
      };

  factory Treino.fromMap(Linha m, {List<TreinoExercicio> exercicios = const []}) => Treino(
        id: m['id'] as int?,
        nome: m['nome'] as String,
        descricao: m['descricao'] as String?,
        modeloPronto: (m['modelo_pronto'] as int?) == 1,
        criadoEm: m['criado_em'] as String?,
        exercicios: exercicios,
      );
}

/// Uma execução de treino (em andamento, concluída ou cancelada).
class Sessao {
  final int? id;
  final int? treinoId;
  final String? nomeTreino; // cópia do nome, para o histórico não perder se o treino for apagado
  final String inicio;
  final String? fim;
  final String status; // em_andamento | concluida | cancelada
  final int? duracaoSeg;

  const Sessao({
    this.id,
    this.treinoId,
    this.nomeTreino,
    required this.inicio,
    this.fim,
    this.status = 'em_andamento',
    this.duracaoSeg,
  });

  Linha toMap() => {
        'id': id,
        'treino_id': treinoId,
        'nome_treino': nomeTreino,
        'inicio': inicio,
        'fim': fim,
        'status': status,
        'duracao_seg': duracaoSeg,
      };

  factory Sessao.fromMap(Linha m) => Sessao(
        id: m['id'] as int?,
        treinoId: m['treino_id'] as int?,
        nomeTreino: m['nome_treino'] as String?,
        inicio: m['inicio'] as String,
        fim: m['fim'] as String?,
        status: (m['status'] as String?) ?? 'em_andamento',
        duracaoSeg: m['duracao_seg'] as int?,
      );
}

class Serie {
  final int? id;
  final int sessaoId;
  final int exercicioId;
  final int numero; // 1, 2, 3...
  final double? kg;
  final int? reps;
  final bool feita;
  final String? observacao;
  final String? feitaEm;

  const Serie({
    this.id,
    required this.sessaoId,
    required this.exercicioId,
    required this.numero,
    this.kg,
    this.reps,
    this.feita = false,
    this.observacao,
    this.feitaEm,
  });

  Linha toMap() => {
        'id': id,
        'sessao_id': sessaoId,
        'exercicio_id': exercicioId,
        'numero': numero,
        'kg': kg,
        'reps': reps,
        'feita': feita ? 1 : 0,
        'observacao': observacao,
        'feita_em': feitaEm,
      };

  factory Serie.fromMap(Linha m) => Serie(
        id: m['id'] as int?,
        sessaoId: m['sessao_id'] as int,
        exercicioId: m['exercicio_id'] as int,
        numero: m['numero'] as int,
        kg: _d(m['kg']),
        reps: m['reps'] as int?,
        feita: (m['feita'] as int?) == 1,
        observacao: m['observacao'] as String?,
        feitaEm: m['feita_em'] as String?,
      );
}

class RegistroPeso {
  final int? id;
  final String data; // yyyy-MM-dd (um registro por dia)
  final double pesoKg;

  const RegistroPeso({this.id, required this.data, required this.pesoKg});

  Linha toMap() => {'id': id, 'data': data, 'peso_kg': pesoKg};

  factory RegistroPeso.fromMap(Linha m) => RegistroPeso(
        id: m['id'] as int?,
        data: m['data'] as String,
        pesoKg: _d(m['peso_kg'])!,
      );
}

class Medida {
  final int? id;
  final String data;
  final String tipo; // cintura | quadril | braco | peito
  final double valorCm;

  const Medida({this.id, required this.data, required this.tipo, required this.valorCm});

  Linha toMap() => {'id': id, 'data': data, 'tipo': tipo, 'valor_cm': valorCm};

  factory Medida.fromMap(Linha m) => Medida(
        id: m['id'] as int?,
        data: m['data'] as String,
        tipo: m['tipo'] as String,
        valorCm: _d(m['valor_cm'])!,
      );
}

class Meta {
  final int? id;
  final double pesoInicialKg;
  final double pesoMetaKg;
  final String dataInicio;
  final String? dataAlvo;
  final bool ativa;

  const Meta({
    this.id,
    required this.pesoInicialKg,
    required this.pesoMetaKg,
    required this.dataInicio,
    this.dataAlvo,
    this.ativa = true,
  });

  Linha toMap() => {
        'id': id,
        'peso_inicial_kg': pesoInicialKg,
        'peso_meta_kg': pesoMetaKg,
        'data_inicio': dataInicio,
        'data_alvo': dataAlvo,
        'ativa': ativa ? 1 : 0,
      };

  factory Meta.fromMap(Linha m) => Meta(
        id: m['id'] as int?,
        pesoInicialKg: _d(m['peso_inicial_kg'])!,
        pesoMetaKg: _d(m['peso_meta_kg'])!,
        dataInicio: m['data_inicio'] as String,
        dataAlvo: m['data_alvo'] as String?,
        ativa: (m['ativa'] as int?) == 1,
      );
}

/// Histórico dos cálculos da tela Metas (TMB, gasto, déficit).
class CalculoMeta {
  final int? id;
  final String data;
  final double pesoKg;
  final double alturaCm;
  final int idade;
  final String sexo;
  final String nivelAtividade;
  final double tmb;
  final double gasto;
  final int deficit;
  final double metaKcal;

  const CalculoMeta({
    this.id,
    required this.data,
    required this.pesoKg,
    required this.alturaCm,
    required this.idade,
    required this.sexo,
    required this.nivelAtividade,
    required this.tmb,
    required this.gasto,
    required this.deficit,
    required this.metaKcal,
  });

  Linha toMap() => {
        'id': id,
        'data': data,
        'peso_kg': pesoKg,
        'altura_cm': alturaCm,
        'idade': idade,
        'sexo': sexo,
        'nivel_atividade': nivelAtividade,
        'tmb': tmb,
        'gasto': gasto,
        'deficit': deficit,
        'meta_kcal': metaKcal,
      };

  factory CalculoMeta.fromMap(Linha m) => CalculoMeta(
        id: m['id'] as int?,
        data: m['data'] as String,
        pesoKg: _d(m['peso_kg'])!,
        alturaCm: _d(m['altura_cm'])!,
        idade: m['idade'] as int,
        sexo: m['sexo'] as String,
        nivelAtividade: m['nivel_atividade'] as String,
        tmb: _d(m['tmb'])!,
        gasto: _d(m['gasto'])!,
        deficit: m['deficit'] as int,
        metaKcal: _d(m['meta_kcal'])!,
      );
}

/// Estado de XP e streak (uma linha só). As regras de cálculo ficam na Etapa 7.
class EstadoXp {
  final int xpTotal;
  final int nivel;
  final int streakDias;
  final String? ultimaDataQualificante; // yyyy-MM-dd
  final String? timezone;
  final int penalidadePendentePct; // 0 a 10

  const EstadoXp({
    this.xpTotal = 0,
    this.nivel = 1,
    this.streakDias = 0,
    this.ultimaDataQualificante,
    this.timezone,
    this.penalidadePendentePct = 0,
  });

  Linha toMap() => {
        'id': 1,
        'xp_total': xpTotal,
        'nivel': nivel,
        'streak_dias': streakDias,
        'ultima_data_qualificante': ultimaDataQualificante,
        'timezone': timezone,
        'penalidade_pendente_pct': penalidadePendentePct,
      };

  factory EstadoXp.fromMap(Linha m) => EstadoXp(
        xpTotal: (m['xp_total'] as int?) ?? 0,
        nivel: (m['nivel'] as int?) ?? 1,
        streakDias: (m['streak_dias'] as int?) ?? 0,
        ultimaDataQualificante: m['ultima_data_qualificante'] as String?,
        timezone: m['timezone'] as String?,
        penalidadePendentePct: (m['penalidade_pendente_pct'] as int?) ?? 0,
      );
}

class Conquista {
  final String chave;
  final String? desbloqueadaEm; // null = ainda bloqueada

  const Conquista({required this.chave, this.desbloqueadaEm});

  Linha toMap() => {'chave': chave, 'desbloqueada_em': desbloqueadaEm};

  factory Conquista.fromMap(Linha m) => Conquista(
        chave: m['chave'] as String,
        desbloqueadaEm: m['desbloqueada_em'] as String?,
      );
}
