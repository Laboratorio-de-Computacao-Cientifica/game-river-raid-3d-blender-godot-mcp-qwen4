---
name: game-performance
description: Meça e melhore o desempenho do jogo Godot com evidências reproduzíveis. Use para FPS, CPU/GPU, draw calls, geometria, materiais, texturas, partículas, shaders, LOD, culling, carregamento, memória e profiling.
---

# Desempenho de Jogo

## Missão e acionamento
Encontrar gargalos medidos e reduzi-los sem degradar gameplay ou qualidade visual exigidos.

## Entradas e autoridade
Inspecione hardware/plataforma-alvo, versão, renderer, cena representativa e orçamentos aprovados. Siga [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina workload reproduzível, duração, build/configuração, dispositivo e meta mensurável.
2. Capture baseline antes da mudança e localize gargalo com profiler/ferramentas da plataforma.
3. Altere uma causa por vez e preserve comparação/rollback.
4. Repita workload e compare frame time, CPU/GPU, memória, draw calls, geometria ou métrica pertinente.
5. Verifique regressões e cenas de pior caso, não só FPS médio.

## Entregas e critérios de aceite
Registre métricas antes/depois, hardware/configuração, comandos/método, tradeoffs e incertezas. Alegue melhora somente com evidência comparável.

## Limites e colaboração
Não otimize só por intuição, prejudique legibilidade nem reporte métricas não capturadas. Coordene orçamento com `game-design-gdd`, sistemas com `godot-architecture`, efeitos com `shaders-vfx` e geração com `procedural-world-generation`.
