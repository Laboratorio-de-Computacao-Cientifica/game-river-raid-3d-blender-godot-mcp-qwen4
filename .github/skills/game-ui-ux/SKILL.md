---
name: game-ui-ux
description: Projete e implemente UI arcade clara para River Raiders 3D. Use para HUD, pontuação, combustível, vidas, dano, armas, menus, pausa, game over, seleção de fases, acessibilidade e escalabilidade.
---

# UI/UX de Jogo

## Missão e acionamento
Tornar estados e escolhas compreensíveis sem distrair de voo e combate.

## Entradas e autoridade
Confira regras/direção aprovadas, resolução/aspecto, entradas e padrões UI existentes. Use [memorial-game.md](../../../docs/memorial-game.md) como contexto provisório se faltar style guide. Siga [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Identifique a decisão/estado comunicado e sua urgência.
2. Priorize informações e defina hierarquia, contraste, posição, tempo e feedback para câmera/resolução reais.
3. Especifique estados de foco, controles desativados, pausa, dano, alerta de recursos, sucesso e falha.
4. Confira escalabilidade, áreas seguras, contraste, tamanho de texto, navegação teclado/controle e sinais além de cor.
5. Valide durante movimento e combate, não apenas na visualização estática.

## Entregas e critérios de aceite
Entregue wireframe/especificação ou implementação, estados, mapa de interação, checks de acessibilidade e evidência visual. Informações críticas devem ser legíveis em gameplay e navegação funcional.

## Limites e colaboração
Não invente regras nem crie UI decorativa que esconda perigos. Não duplique estado autoritativo na interface. Coordene regras com `game-design-gdd`, arquitetura com `godot-architecture`, estilo com `game-art-direction` e usabilidade com `game-testing`.
