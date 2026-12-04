# 02_modelos_e_banco.md: Etapa 2 (modelos + banco local)

> **Para quem validar a Etapa 2 (antes da Etapa 3):** leia `AGENTS.md`, o `01_definicao.md` e este arquivo. **Primeira tarefa:** colocar estes arquivos no projeto Flutter, rodar `flutter pub add sqflite path` e compilar (`flutter analyze`). O código Dart foi escrito sem Flutter disponível: o schema SQL foi testado no SQLite, mas o Dart **não foi compilado**. Corrija erros de compilação se houver, sem mudar a estrutura.

## Arquivos
```
lib/data/models.dart         (modelos: toMap / fromMap)
lib/data/app_database.dart   (abre o ritmo.db, cria as tabelas e os dados iniciais)
lib/data/repositories.dart   (CRUD de cada entidade)
```
Uso: `final pesos = PesoRepository(); await pesos.registrar(78.4);`. O banco abre sozinho na primeira chamada (`AppDatabase.instance`).

## Tabelas (SQLite)
| Tabela | Para quê |
|---|---|
| `perfil` (1 linha) | nome, altura, nascimento, sexo, nível de atividade, treinos por semana (1 a 7) |
| `exercicio` | catálogo de exercícios (nome, grupo) |
| `treino` + `treino_exercicio` | treinos A/B/C e modelos prontos; exercícios com séries, reps e carga planejadas |
| `sessao` + `serie` | cada execução de treino e suas séries (kg, reps, feita, observação) |
| `registro_peso` | um peso por dia (data única) |
| `medida` | cintura, quadril, braço, peito, com data |
| `meta` + `calculo_meta` | meta de peso e prazo; histórico de TMB, gasto, déficit |
| `estado_xp` (1 linha) | xp total, nível, streak, última data qualificante, fuso, penalidade pendente |
| `conquista` | chave + data de desbloqueio |
| `config` | chave/valor (ex.: `cor_accent` = `violeta`) |

Dados iniciais criados no primeiro uso: perfil vazio, estado de XP zerado, cor `violeta`.

## Decisões desta etapa
- Datas em texto ISO (`yyyy-MM-dd`), no fuso local do celular. Um registro de peso por dia (gravar de novo no mesmo dia substitui).
- Apagar um treino remove seus exercícios planejados, mas **o histórico de sessões é mantido** (a sessão guarda o nome do treino).
- Não dá para apagar um exercício que já está em treino ou série (protege o histórico).
- `ultimaCarga(exercicioId, excluirSessaoId)` devolve a série mais recente feita, para mostrar "Última vez" na sessão.
- Só a estrutura de XP/streak está aqui. As **regras** (fórmulas, bônus, penalidade) ficam na Etapa 7.
- Foram usados `INSERT OR REPLACE` e `CHECK` (funcionam em Androids antigos); sem upsert.

## Ainda não existe (próximas etapas)
Telas e tema (Etapa 3), treinos e modelos prontos (Etapa 4), gráficos (5), cálculos de TMB (6), regras de XP (7).

## Testes já executados (04/12/2026)
- Schema SQL rodado no SQLite: 13 tabelas, chaves estrangeiras, "última carga", um peso por dia, apagar treino mantém o histórico.
- `dart analyze` em `lib/data`: sem problemas, **contra stubs do sqflite escritos de memória** (a API real pode diferir em detalhes).
- Não executado: `flutter analyze` e testes no Flutter real.

## Critérios para marcar a Etapa 2 como Concluída
1. `flutter analyze` sem erros.
2. O app abre, cria o `ritmo.db` e as 13 tabelas (confirmar em log ou teste).
3. Teste de CRUD passando: registrar peso duas vezes no mesmo dia (fica 1 registro), criar treino com exercícios, iniciar e concluir sessão, `ultimaCarga` devolvendo a série anterior.
Informe os comandos rodados e os resultados.

## Assinatura
- **Etapa 2**: escrita por Claude (Anthropic), 03/12/2026. Status: **em validação** (falta compilar e testar no Flutter).
