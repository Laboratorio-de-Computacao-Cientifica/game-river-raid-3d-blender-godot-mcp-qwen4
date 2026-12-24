---
name: blender-low-poly
description: Crie ou revise assets 3D low-poly otimizados e legíveis para River Raiders 3D. Use para aeronaves, inimigos, veículos, vegetação, rochas, pontes, estruturas, topologia, transforms, materiais e modelos para Godot.
---

# Blender Low-Poly

## Missão e acionamento
Produzir assets 3D originais com silhuetas claras em gameplay e integração confiável. Acione para modelagem ou revisão técnica de assets Blender.

## Entradas e autoridade
Inspecione `.blend`, collections, escala e transforms; consulte a direção de arte aprovada antes de editar. Use [memorial-game.md](../../../docs/memorial-game.md) como contexto provisório e consulte [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina papel do asset, câmera, distância de visão, dimensões, origem, eixo frontal e destino de exportação.
2. Faça blockout e revise a silhueta na escala real antes de detalhar.
3. Use geometria que contribua para forma/leitura; confira normais, shading, nomes, collections, transforms e materiais.
4. Preserve contraste entre jogador, inimigos e ambiente e a identidade aprovada da Raptor-X.
5. Teste pivôs de animação e proxies de colisão quando necessários; separe malha de render quando útil.
6. Exporte pelo pipeline aprovado e valide importação no Godot se houver projeto disponível.

## Entregas e critérios de aceite
Registre fonte, objetos alterados, escala/orientação, premissas de materiais, saída exportada e verificação. Aceite quando a silhueta for legível em gameplay, a cena organizada e o modelo importar sem transforms inesperados ou materiais ausentes.

## Limites e colaboração
Não sobrescreva fontes `.blend` aprovadas nem use modelos protegidos. Não declare exportação/importação validada sem inspecionar a saída real. Coordene direção visual com `game-art-direction`, automação com `blender-procedural`/`blender-mcp-automation` e formatos com `asset-pipeline`.
