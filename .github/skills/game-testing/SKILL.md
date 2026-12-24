---
name: game-testing
description: Planeje e execute verificações focadas para o jogo Godot. Use para testes unitários, integração, cenas, gameplay, colisões, progressão, regressão, assets, critérios de aceite e bugs.
---

# Testes de Jogo

## Missão e acionamento
Produzir evidência reproduzível do comportamento solicitado e detectar regressões no menor escopo útil.

## Entradas e autoridade
Inspecione versão, ferramentas de teste instaladas, cenas, requisitos e convenções antes de escolher framework. Siga [Definition of Done](../../../docs/agentic/DEFINITION-OF-DONE.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Converta critérios de aceite em checagens observáveis.
2. Prefira ferramentas existentes; confirme instalação/compatibilidade de GUT ou alternativa antes de usar.
3. Use testes unitários para regras isoladas, integração para contratos e playtests controlados para sensação/legibilidade.
4. Inclua casos-limite/regressões relevantes; mantenha testes independentes e repetíveis.
5. Execute checagens e registre comandos, versões, resultado, saída relevante e casos não testados.
6. Relate bugs com passos, esperado/observado, reprodução e evidência.

## Entregas e critérios de aceite
Apresente matriz concisa e evidências. Marque checagens indisponíveis como `PENDENTE`; nunca use `PASS` sem resultado observado. Todo critério aplicável requer evidência ou justificativa pendente.

## Limites e colaboração
Não mude código apenas para satisfazer teste fraco nem instale ferramentas sem autorização. Não invente saídas. Coordene aceite com `game-design-gdd`, implementação com Skill responsável e desempenho com `game-performance`.
