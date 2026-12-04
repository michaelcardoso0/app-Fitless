# Regras de trabalho para agentes de IA

Leia este arquivo antes de qualquer alteração. Leia também `01_definicao.md` inteiro, em especial as seções 10–11, e as instruções específicas da ferramenta/IA usada. As referências visuais estão em `design/references/`.

## Planejamento antes de programar

1. Confirme a branch atual e o estado do trabalho anterior. Continue somente sobre a branch aprovada da etapa anterior; crie uma branch própria para a nova etapa, sem trabalhar diretamente na `main`.
2. Antes de programar, entenda o escopo, as dependências e o que já existe. Divida a etapa em entregas pequenas e registre critérios verificáveis de conclusão e os testes necessários.
3. Não prometa nem inicie uma entrega que não possa concluir com segurança dentro do escopo. Se uma dependência ou decisão bloquear o trabalho, pare e comunique o bloqueio antes de avançar.

## Conclusão e bloqueios

4. Só marque uma etapa como concluída se o app compilar e todos os testes definidos para ela passarem. Informe os comandos executados e os resultados; não invente testes nem declare sucesso sem evidência.
5. Se não for possível concluir, deixe a branch em estado seguro e registre: objetivo e progresso; arquivos alterados; testes executados e resultados; bloqueio exato; risco/impacto; e próximo passo recomendado. Não esconda trabalho incompleto.
6. Não comece outra etapa dependente de trabalho incompleto sem avisar Michael e receber orientação. Não mude o status da etapa para concluída enquanto houver pendências.

## Branches e autorização

7. Faça o trabalho em uma branch própria, derivada da branch de trabalho anterior aprovada. Preserve o histórico; não rebaseie, force-push ou descarte trabalho alheio sem autorização.
8. **Não faça merge na `main` sem autorização explícita do Michael.** Não altere `main`, configurações, permissões ou dados remotos como atalho.
9. Ao finalizar, atualize o mapa e a assinatura em `01_definicao.md` somente com o que foi de fato entregue. Se o trabalho for documental e não pertencer a uma etapa numerada, registre-o como atividade documental; não marque etapas de produto como concluídas.
10. Entregue um handoff claro para Michael e para a próxima IA: branch de origem e branch de trabalho, arquivos, critérios/testes/resultados, pendências e próximo passo.

## Compatibilidade e limites

`AGENTS.md` é a instrução central para agentes de código compatíveis. As instruções de Claude e GitHub Copilot apontam para estas mesmas regras. Arquivos no repositório não conseguem obrigar tecnicamente toda IA, ferramenta ou sessão a lê-los ou obedecê-los: confirme que as instruções foram carregadas; se não foram, leia-as manualmente antes de trabalhar. Em caso de conflito, preserve o escopo autorizado pelo usuário e peça esclarecimento em vez de violar a regra de não fazer merge na `main`.
