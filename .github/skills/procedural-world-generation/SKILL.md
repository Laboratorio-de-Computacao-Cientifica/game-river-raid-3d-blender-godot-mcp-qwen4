---
name: procedural-world-generation
description: Planeje e implemente ambientes fluviais procedurais reproduzíveis. Use para terreno, trechos de rio, vegetação, cânions, gelo, estruturas industriais/futuristas, seeds, chunks e desempenho.
---

# Geração Procedural de Mundos

## Missão e acionamento
Gerar variedade ambiental controlada sem comprometer a legibilidade do gameplay autoral.

## Entradas e autoridade
Inspecione versão real do engine/projeto, arquitetura de cenas, regras de fase, plataforma e formato atual de seed/dados. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Decida se geração procedural atende melhor que layout autoral; prefira autoria para encontros críticos.
2. Especifique entradas, seed determinística, limites, propriedade da saída, restrições e orçamento de recursos.
3. Separe geometria navegável/colisões de decoração; preserve corredores e linhas de visão.
4. Para streaming, gere segmentos limitados e defina ciclo de vida, limpeza, continuidade e regeneração determinística.
5. Valide repetibilidade, bordas, sobreposições, colisões, custo geométrico/draw calls e memória em sessões longas.
6. Registre seed e parâmetros para reproduzir bugs.

## Entregas e critérios de aceite
Entregue especificação/implementação, contrato de seed/parâmetros, observações de desempenho e checks reproduzíveis. Rotas devem ser jogáveis, repetir para a mesma seed e respeitar orçamentos medidos.

## Limites e colaboração
Não proceduralize sem necessidade nem obscureça marcos com aleatoriedade. Não alegue otimização sem medições. Coordene topologia com `level-design-3d`, arquitetura com `godot-architecture`, assets com `blender-procedural` e profiling com `game-performance`.
