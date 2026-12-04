# 01_definicao.md: App RITMO (treinos + emagrecimento), versão 2

> **Para a próxima IA:** antes de qualquer alteração, leia `AGENTS.md` e as instruções específicas da ferramenta (`CLAUDE.md` ou `.github/copilot-instructions.md`, quando aplicável) e depois leia este arquivo inteiro. Os materiais visuais estão em `design/references/`: consulte o `README.md`, o painel `ritmo-mvp-overview.webp` e o detalhe `workouts-screen.png`; não é necessário anexar imagens que não estejam nesse diretório. A **Etapa 2** (código em `lib/data/`, branch `etapa-2`) está **em validação**: foi escrita, mas ainda não compilada; a primeira tarefa é compilar e testar (veja `02_modelos_e_banco.md`). Não refaça decisões já definidas nem marque etapa como concluída sem cumprir seus critérios. Ao finalizar, atualize a seção 10 e registre a assinatura na seção 12.

## 1. Objetivo
App **pessoal**, para **Android**, de treinos e emagrecimento: registrar treinos e cargas, acompanhar peso/medidas, calcular meta calórica e gamificar com XP e streak. **Offline**, dados salvos no celular, sem login. Português do Brasil.

## 2. Tecnologia (sugestão, pode trocar com justificativa)
Flutter + Dart (Android primeiro) · `sqflite` (banco) · `shared_preferences` (cor/config) · `provider` (estado) · `fl_chart` (gráficos) · `flutter_local_notifications`. Sem servidor, sem anúncios, sem cripto.

## 3. Telas (barra inferior com 5 abas)
Seguir o layout das imagens (tema escuro, destaque neon, cards arredondados).

| Aba | Conteúdo |
|---|---|
| **Home** | Saudação, streak + nível/XP, peso atual com % da meta, próximo treino + "Começar treino", semana, atalhos "Registrar peso" e "Novo treino" |
| **Treinos** | Abas Meus treinos / Exemplos / Histórico. Lista de treinos, treino em andamento (só no próprio card, sem banner repetido), modelos prontos, Criar |
| **Sessão** (abre ao começar) | Exercício atual, séries (kg × reps), carga da última vez, cronômetro de descanso (+15s, +30s, pular), observação, próximos exercícios, "Registrar série", "Finalizar treino" |
| **Progresso** | Filtro 1S/1M/3M/1A, gráfico de peso, IMC, % da meta, medidas com histórico, registrar peso |
| **Metas** | Meta de peso e prazo, TMB, gasto, déficit, meta calórica, dados para o cálculo, projeção da data, histórico de cálculos |
| **Perfil** | Nome, nível/XP, totais, conquistas, Dados pessoais, Notificações, **Aparência**, Backup e exportar, Sobre o app |

**Semana na Home:** mostrar "Treinos na semana: X de Y" e os 7 dias (planejado = contorno, feito = check). **Y é a meta semanal do usuário (1 a 7)**, definida no primeiro uso; não fixo.
**Ícones a corrigir no layout:** Tema = sol/lua ou paleta (o raio já significa XP); Backup = nuvem/seta; Registrar peso = balança; Sobre = "i". O triângulo do layout parece a letra "A".
Fotos de progresso e modo claro ficam fora do MVP.

## 4. Aparência: cor do app
**Perfil > Aparência** abre uma tela com 6 presets e um preview ao vivo. A escolha é salva e muda o app na hora.

| Preset | Cor | Texto sobre o botão |
|---|---|---|
| Violeta (**padrão**) | `#9D00FF` | branco |
| Cyan | `#00F0FF` | escuro |
| Lima | `#3FFF00` | escuro |
| Magenta | `#FF007F` | escuro |
| Laranja | `#FF5E00` | escuro |
| Lemon | `#FFFF66` | escuro |

Texto escuro = `#050A1C` (só o Violeta aceita branco com boa legibilidade).

**Tokens (fixos):** fundo `#0A0E27` · superfície `#0F1436` · marca `#5B36A6` · dado/tempo `#00F0FF` · sucesso `#3FFF00` · streak/fogo `#FF5E00` · alerta/déficit `#FF007F` · conquista `#FFFF66`.
**Tokens do preset:** `accent` (botões, anel, aba ativa), `accentGlow` (accent a ~50%), `onAccent` (texto sobre accent).
**Regra:** o usuário muda só o `accent`. Fundo, superfícies e cores semânticas (sucesso, streak, alerta) **não mudam**. Nada de cor fixa no código: tudo via tema.

## 5. Gamificação: XP + streak (regras fechadas)
**Níveis (lineares até o 100)**
```
XP_limite(nivel) = round(1.000.000 * (nivel - 1) / 99)
XP do avanço     = XP_limite(nivel seguinte) - XP_limite(nivel atual)
```
Nível 1 a 100 (cerca de 10.101 XP por nível). XP ganho nunca é removido. Meta de retenção: o mais rápido possível para o nível 100 é ~7 meses, e fica mais fácil com o tempo (o streak aumenta o XP/dia).

**Bônus de streak** (soma, sem juros compostos)
```
bonus = min(dias_de_streak, 100) / 100
multiplicador = 1 + bonus          (teto 2,00x no dia 100+)
XP final = round(XP-base elegível * multiplicador)
```
Dia 1 = 1,01x, dia 7 = 1,07x, dia 50 = 1,50x, dia 100+ = 2,00x. Base de referência: 2.740 XP/dia.

**Dias perdidos** (nenhuma ação qualificadora até o fim do dia local)
- 1 dia perdido: streak reinicia, sem penalidade.
- 2+ dias perdidos: penalidade temporária só no XP elegível do dia do retorno:
```
penalidadePct = min(10, diasPerdidos - 1)
multiplicadorRetorno = 1 - penalidadePct / 100     (mínimo 0,90x)
```
- Após a ação do retorno: limpar a penalidade e começar nova streak no dia 1. Nunca XP negativo; nunca tirar XP, nível ou conquistas.
- **Inconsistência a resolver:** o quadro original diz "1,01x no retorno" para 1 dia perdido, mas a fórmula dá 1,00x. **[PROPOSTA]** usar 1,00x no dia do retorno e começar o +1% no dia seguinte.

**Regras operacionais**
- Data local do celular; streak sobe no máximo 1 vez por dia; multiplicador fixado no dia.
- Abrir o app não conta. Variação diária de peso nunca entra como critério de streak ou punição.
- Persistir: `xpTotal`, `level`, `currentStreakDays`, `lastQualifyingDate`, `timezone`, penalidade pendente.
- Mostrar XP em formato compacto quando grande (ex.: "850,7 mil / 1 mi").

**[PROPOSTA] Valores de XP por ação** (vindos da conversa com o DeepSeek; calibrados para o dia típico de 2.740)

| Ação | XP |
|---|---|
| Treino concluído | 2.400 |
| Cada exercício concluído | +25 |
| Primeiro treino do dia | +70 |
| Registrar peso (1×/dia) | +120 |
| Registrar medidas (1×/semana) | +400 |
| Bater a meta semanal de treinos | +1.500 |
| Teto diário de XP-base | 5.000 |

Dia típico = treino 2.400 + 6 exercícios 150 + primeiro treino 70 + peso 120 = 2.740. O teto diário evita "farmar" XP.

**[PROPOSTA] Outras decisões em aberto**
1. **Ação qualificadora da streak:** concluir treino nos dias planejados (peso e medidas dão XP, mas não mantêm a streak).
2. **Dias de descanso:** no primeiro uso o usuário informa quantos treinos por semana faz; os dias de folga preservam a streak sem penalidade.
3. **Escudo de streak** (1 falha protegida por mês) e **ranks a cada 10 níveis** (Bronze, Prata, Ouro, Platina, Diamante, Mestre, Lenda): opcionais, ficam para a Fase 2 se o Michael quiser.

## 6. Cálculos (Etapa 6)
TMB (Mifflin-St Jeor: peso, altura, idade, sexo) · Gasto = TMB × fator de atividade · Meta calórica = Gasto − déficit (padrão 500 kcal) · Projeção da data da meta · IMC = peso / altura². **Tudo calculado a partir dos dados reais do usuário.**

## 7. Dados do layout são só exemplo (não copiar números)
O layout tem números incoerentes, que o app deve calcular de verdade: "Nível 7 · 1.240/2.000 XP" (não segue a fórmula); "62% da meta" (84,2 → 78,4 → 74,0 dá 57%); IMC 25,1 (78,4 kg e 1,78 m dá 24,7); "média semanal −0,45 kg" com filtro 1M, mas o gráfico cobre ~7 semanas; data "segunda, 1 de dezembro" com o 4º dia da semana como hoje; sessão "3 de 6 exercícios" com "a seguir 2 de 6".

## 8. Modelos de dados (resumo, detalhar na Etapa 2)
`Perfil` (inclui treinos por semana), `Exercicio`, `Treino` (+ `TreinoExercicio`), `Sessao` (+ `Serie`: kg, reps, feita), `RegistroPeso`, `Medida`, `Meta`, `CalculoMeta`, `Conquista`, `EstadoXp` (xp, nível, streak, penalidade), `Config` (cor, notificações).

## 9. Estrutura de pastas
```
lib/
  main.dart
  core/        (tema, tokens de cor, utilitários de data)
  data/        (sqflite, modelos, repositórios)
  features/    home/ treinos/ sessao/ progresso/ metas/ perfil/ gamificacao/
  widgets/     (cards, barras, botões)
```

## 10. Mapa de etapas
| # | Etapa | Entregáveis | Status |
|---|---|---|---|
| 1 | Definição e arquitetura | Este arquivo | **Concluída** |
| 2 | Modelos + banco local | Modelos, SQLite, CRUD (inclui XP e config) | **Em validação** (código escrito, ainda não compilado) |
| 3 | Base do app | 5 abas, tema escuro, tokens, Aparência com seletor de cor | **Em validação** (código escrito, ainda não compilado; ver 03_base_do_app.md) |
| 4 | Treinos | Lista, criar/editar, modelos prontos, sessão com cronômetro e carga anterior, histórico | Pendente |
| 5 | Progresso | Peso, gráfico, medidas, IMC | Pendente |
| 6 | Metas e cálculos | TMB, déficit, meta calórica, projeção | Pendente |
| 7 | Gamificação | XP, níveis, streak, penalidade, conquistas (fechar as [PROPOSTA]) | Pendente |
| 8 | Polimento | Notificações, erros, backup/exportar, Perfil completo | Pendente |
| 9 | Empacotamento | .apk, checklist de testes | Pendente |

**Nota de status:** a publicação dos designs e a inclusão das instruções de trabalho são entregas documentais, não implementação de etapa do app. Portanto, a Etapa 2 permanece **Pendente**; nenhum código do produto foi implementado ou testado nesta passagem.

**Etapa 2:** código escrito em `lib/data/` e schema SQL validado no SQLite, mas o app ainda não foi compilado nem testado no Flutter. Por isso o status é **Em validação**, e só vira Concluída com os critérios de `02_modelos_e_banco.md`.

## 11. Passagem de bastão
1. **Antes de começar:** leia `AGENTS.md` e as instruções aplicáveis da ferramenta (`CLAUDE.md`, `.github/copilot-instructions.md`); leia este mapa e os materiais em `design/references/`. Os arquivos de instrução ajudam agentes compatíveis, mas não há garantia técnica de que toda IA ou ferramenta os leia automaticamente.
2. **Prepare a etapa:** confirme em qual branch está, examine o histórico e o trabalho anterior, identifique escopo e dependências, divida o trabalho em entregas pequenas e defina critérios de conclusão e testes. Crie uma branch própria para a etapa, baseada no trabalho anterior apropriado; não sobrescreva nem descarte trabalho existente.
3. **Implemente e valide:** não declare a etapa concluída até o app compilar e os testes definidos passarem. Se não houver infraestrutura ou testes possíveis, registre a limitação; não reporte validação que não ocorreu.
4. **Se houver bloqueio ou trabalho incompleto:** deixe a branch em estado seguro e registre o que foi feito, arquivos alterados, testes executados e resultados, bloqueio exato e próximo passo recomendado. Não comece uma etapa dependente sobre trabalho incompleto sem avisar Michael.
5. **Atualize e passe adiante:** atualize a tabela da seção 10 apenas com status sustentados pelas evidências. Adicione na seção 12 uma assinatura breve com etapa/entrega, agente, data, branch/commit e testes ou bloqueios. Entregue a Michael um resumo e indique à próxima IA a branch de origem e o próximo passo.
6. **Branches e main:** cada etapa deve ficar em branch própria, construída sobre o trabalho anterior. Não faça merge, push para `main` ou qualquer alteração na `main` sem autorização explícita de Michael.

## 12. Assinaturas
- **Etapa 1**: concluída por Claude (Anthropic), 03/12/2026. Versão 2 revisada com a conversa do DeepSeek.
- **Entrega documental — referências visuais**: índice e imagens preparados/publicados na branch `docs/visual-references`, em `design/references/` (README, painel geral e detalhe de Treinos); 03/12/2026.
- **Entrega documental — regras e handoff de IA**: `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md` e este mapa registrados na branch `docs/ai-handoff-rules`; 03/12/2026. Sem implementação do app; Etapa 2 permanece pendente.
- **Etapa 2 (em validação)**: modelos, SQLite e repositórios em `lib/data/`; Claude (Anthropic), 03/12/2026; branch `etapa-2` (criada a partir de `docs/ai-handoff-rules`). Testado: schema SQL executado no SQLite (13 tabelas, chaves estrangeiras, "última carga", um peso por dia). Não executado: `flutter analyze`, compilação e testes Dart (sem Flutter disponível). Próximo passo: compilar, corrigir e rodar os critérios do `02_modelos_e_banco.md`.
- **Etapa 3 (em validação)**: base do app (5 abas, tema escuro, tokens, Aparência com seletor de cor) em `lib/core`, `lib/widgets`, `lib/features`, `lib/main.dart`; Claude (Anthropic), 04/12/2026; branch `etapa-3` (a criar a partir de `etapa-2`). Executado: `dart analyze` e 6 testes da lógica de cores (`test/tokens_test.dart`) em Dart puro, com shims do Flutter/sqflite; contrastes: Violeta 5,42:1 (texto branco), demais presets com texto escuro entre 5,21:1 e 18,51:1. Não executado: `flutter analyze`, `flutter test` e `flutter run`; os widgets nunca foram compilados nem vistos na tela.
