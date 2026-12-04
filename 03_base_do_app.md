# 03_base_do_app.md: Etapa 3 (navegação, tema, cor do app)

> **Para quem validar a Etapa 3:** leia `AGENTS.md`, `01_definicao.md`, `02_modelos_e_banco.md` e este arquivo. O código foi escrito sem Flutter disponível: a lógica de cores foi testada em Dart puro, mas **os widgets nunca foram compilados**. Primeira tarefa: compilar, corrigir e rodar.

## Como montar o projeto Flutter
O repositório ainda não tem as pastas do Android. Na raiz do repositório:
```
flutter create --project-name ritmo --platforms android .
flutter pub add provider sqflite path
```
Depois do `flutter create`: confira se `lib/main.dart` ainda é o do Ritmo (se virou o exemplo do contador, restaure com `git checkout -- lib/main.dart`) e apague `test/widget_test.dart` (é do exemplo e vai falhar). Requer **Flutter 3.27 ou mais novo** (usa `withValues`, `WidgetState` e `ListTile.minTileHeight`).

## Arquivos desta etapa
```
lib/main.dart                         (inicia o banco/cor e o app)
lib/core/tokens.dart                  (cores fixas, 6 presets, cálculo de contraste; Dart puro)
lib/core/accent_controller.dart       (cor escolhida; lê e grava config.cor_accent)
lib/core/app_theme.dart               (tema escuro a partir do preset)
lib/widgets/ritmo_card.dart           (card padrão)
lib/widgets/tela_vazia.dart           (tela provisória)
lib/features/shell/app_shell.dart     (5 abas, NavigationBar)
lib/features/{home,treinos,progresso,metas}/   (telas vazias navegáveis)
lib/features/perfil/perfil_page.dart  (lista; "Aparência" funciona, o resto avisa "em breve")
lib/features/perfil/aparencia_page.dart (prévia + 6 cores)
test/tokens_test.dart                 (6 testes da lógica de cores)
```

## O que foi decidido
- Só o `accent` muda com a escolha do usuário. Fundo, superfícies e cores de sucesso, streak e alerta são fixos (seção 4 do `01_definicao.md`).
- O texto sobre o destaque é escolhido pelo maior contraste: branco só no Violeta, escuro nos outros. Todos passam de 4,5:1.
- A cor fica salva em `config.cor_accent` (ids: violeta, cyan, lima, magenta, laranja, lemon). Se a leitura falhar, o app abre em Violeta.
- Home, Treinos, Progresso e Metas são telas vazias com o aviso da etapa em que serão feitas. Perfil só tem a lista e a Aparência.
- Ícones conforme o `01_definicao.md`: Aparência = paleta, Backup = nuvem, Sobre = "i".

## Testes já executados (04/12/2026)
- `dart analyze` em `lib/core/tokens.dart`, `lib/core/accent_controller.dart`, `lib/data` e `test`: sem problemas, contra shims do Flutter e do sqflite escritos de memória.
- 6 testes de `test/tokens_test.dart` passando, rodados com um shim simples do `flutter_test`.
- Contrastes: Violeta 5,42, Cyan 13,98, Lima 14,55, Magenta 5,21, Laranja 6,42, Lemon 18,51 (texto sobre o preset); texto apagado 7,64 no fundo e 7,19 na superfície.
- **Não executado:** `flutter analyze`, `flutter test`, `flutter run`. Os widgets (`app_theme`, `ritmo_card`, `tela_vazia`, `features/*`, `main`) nunca foram compilados.

## Critérios para marcar a Etapa 3 como Concluída
1. `flutter analyze` sem erros e `flutter test` passando.
2. O app abre no celular ou emulador com as 5 abas e o tema escuro.
3. Em Perfil > Aparência, tocar numa cor muda botão, barra e aba ativa na hora.
4. Fechar e reabrir o app mantém a cor escolhida.
5. Em Lima, Lemon e Cyan o texto do botão "Começar treino" está legível (escuro).
Informe os comandos rodados e os resultados.

## Ainda não existe
Treinos e sessão (Etapa 4), progresso (5), metas e cálculos (6), XP e streak (7), notificações e backup (8).

## Assinatura
- **Etapa 3**: escrita por Claude (Anthropic), 04/12/2026. Status: **em validação** (falta compilar e testar no Flutter).
