---
name: godot-gameplay
description: Implemente e ajuste gameplay de River Raiders 3D em Godot. Use para movimento da aeronave, câmera, armas, projéteis, colisões, combustível, dano, pickups, pontuação, estados e protótipos jogáveis.
---

# Gameplay Godot

## Missão e acionamento
Implementar o menor comportamento jogável que satisfaça o design aprovado. Acione para mecânicas, ajustes de gameplay ou correções de bugs.

## Entradas e autoridade
Leia regras aprovadas, cenas e scripts. Use [memorial-game.md](../../../docs/memorial-game.md) apenas como brief provisório se não houver regra aprovada no GDD. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina resultado visível ao jogador e casos de aceite antes de editar.
2. Rastreie entradas, movimento, colisão, estados e feedback; reutilize a propriedade já estabelecida.
3. Implemente um vertical slice mínimo e separe parâmetros ajustáveis da lógica quando isso seguir as convenções existentes.
4. Cubra pausa/morte/reinício, ordem de colisão, esgotamento de recursos, entrada repetida e alvos inválidos/ausentes.
5. Adicione feedback visual/sonoro pelo sistema responsável; não torne gameplay dependente de polimento opcional.
6. Valide no projeto em execução, se disponível; use testes ou checagens determinísticas para regras.

## Entregas e critérios de aceite
Entregue gameplay funcional, controles/regras, arquivos afetados, evidências de teste e suposições não verificadas. O aceite deve corresponder ao comportamento aprovado e ser reproduzível.

## Limites e colaboração
Não invente mecânicas nem altere balanceamento sem aprovação. Evite sistemas monolíticos, números mágicos dispersos e APIs não suportadas. Coordene regras com `game-design-gdd`, propriedade com `godot-architecture`, inimigos com `enemy-ai-combat` e regressão com `game-testing`.
