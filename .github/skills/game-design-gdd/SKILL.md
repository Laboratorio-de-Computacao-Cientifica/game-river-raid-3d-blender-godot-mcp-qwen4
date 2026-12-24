---
name: game-design-gdd
description: Defina, revise e balanceie o design de River Raiders 3D. Use para GDD, loop principal, controles, armas, recursos, progressão, inimigos, fases, escopo do MVP e conflitos entre regras.
---

# Game Design e GDD

## Missão e acionamento
Definir a experiência do jogador e as regras do jogo. Acione quando uma tarefa alterar ações do jogador, condições de vitória/derrota ou ritmo de conteúdo.

## Entradas e autoridade
1. Leia o workspace e os documentos aprovados antes de propor mudanças.
2. Consulte [memorial-game.md](../../../docs/memorial-game.md) como brief e [memorial-skills.md](../../../docs/memorial-skills.md) como requisitos da biblioteca.
3. Siga a hierarquia em [copilot-instructions.md](../../copilot-instructions.md); memorial é contexto, não aprovação automática.
4. Se houver conflito com regra aprovada ou status incerto, registre a divergência e peça decisão antes de alterar a regra.

## Procedimento
1. Declare o objetivo do jogador, a decisão adicionada e o efeito no loop principal.
2. Especifique regras, estados, entradas, feedback, sucesso/fracasso, casos-limite e valores ajustáveis; separe aprovação de proposta.
3. Avalie acessibilidade, leitura, curva de aprendizado, dificuldade e interação com voo, combate, combustível, vidas e pontuação.
4. Delimite o menor incremento jogável e adie opções que não melhorem a experiência testável atual.
5. Coordene implementação com gameplay, arquitetura, fases, IA, UI/áudio ou QA somente quando necessário.

## Entregas e critérios de aceite
Entregue especificação concisa com propósito, comportamento do jogador, regras, critérios de aceite, decisões pendentes e sistemas afetados. Uma regra está pronta quando é inequívoca, testável durante o jogo e compatível com documentos aprovados. Registre decisões aceitas no log oficial, se existir.

## Limites e colaboração
Não implemente gameplay nem aprove mudanças de design silenciosamente. Crie nomes, layouts e conteúdo originais; não copie material protegido. Se o GDD não existir, identifique a proposta e use o memorial como contexto provisório. Encaminhe regras estáveis a `godot-gameplay`, `level-design-3d`, `enemy-ai-combat` ou `game-ui-ux`; peça a `game-testing` evidências dos critérios.
