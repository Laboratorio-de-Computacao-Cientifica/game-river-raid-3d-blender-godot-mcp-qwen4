---
name: level-design-3d
description: Projete fases 3D legíveis e jogáveis em corredores fluviais para River Raiders 3D. Use para rotas, obstáculos, combates, pontes, marcos, ritmo, dificuldade, biomas e playtests.
---

# Level Design 3D

## Missão e acionamento
Projetar espaços que comuniquem escolhas de navegação e permitam gameplay arcade justo e aprendível.

## Entradas e autoridade
Confira GDD aprovado, mapas, câmera, limites de movimento, colisões e direção dos biomas. Os cinco biomas em [memorial-game.md](../../../docs/memorial-game.md) são provisórios até aprovação. Siga [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina objetivo do segmento, decisão esperada, desafio, espaço de recuperação e transição.
2. Esboce largura/curvas do rio e margens seguras conforme envelope da aeronave e câmera reais.
3. Posicione obstáculos, inimigos, pontes, marcos e recursos com visibilidade e tempo de reação suficientes.
4. Ritme calmaria, navegação, combate e recuperação; teste acúmulo de perigos para evitar leitura impossível.
5. Valide justiça, folgas de colisão, linhas de visão, rotas alternativas, navegação visual e progressão num blockout jogável.
6. Adapte paleta e marcos ao bioma aprovado.

## Entregas e critérios de aceite
Entregue layout/especificação com propósito, dimensões/premissas, encontros, riscos e checks de playtest. Aceite quando jogadores leem a rota, identificam ameaças e conseguem recuperar erros na velocidade prevista.

## Limites e colaboração
Não decida regras finais ou direção visual isoladamente. Render estático não comprova jogabilidade. Coordene mecânicas com `game-design-gdd`, geração com `procedural-world-generation`, assets com `blender-low-poly` e validação com `game-testing`.
