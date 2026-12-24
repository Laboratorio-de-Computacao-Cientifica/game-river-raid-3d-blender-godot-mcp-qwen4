---
name: shaders-vfx
description: Crie shaders e efeitos visuais estilizados em tempo real. Use para rios, espuma, cachoeiras, explosões, fumaça, fogo, projéteis, impactos, gelo, lava, neon e feedback de dano.
---

# Shaders e VFX

## Missão e acionamento
Melhorar feedback de gameplay e atmosfera sem sacrificar legibilidade nem orçamento de frame.

## Entradas e autoridade
Inspecione renderer, versão real, materiais, direção de cor, hardware e duração do efeito. Confira documentação oficial para APIs/sintaxe dependentes da versão. Siga [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina propósito de gameplay, condições de início/fim, área na tela e prioridade sobre decoração.
2. Reutilize materiais/sistemas existentes; exponha apenas parâmetros necessários aos autores.
3. Não esconda perigos, silhuetas, projéteis, HUD ou avisos de ataque com VFX.
4. Limite partículas, overdraw, complexidade de shader, texturas e instâncias simultâneas.
5. Teste na câmera real, iluminação representativa, renderer utilizado e sobreposições de pior caso.

## Entregas e critérios de aceite
Registre caminho, renderer/versão, gatilho/duração, checks visuais e custo medido ou não medido. O efeito deve ser legível e respeitar o orçamento de frame aprovado.

## Limites e colaboração
Não presuma renderer nem use recursos não suportados. Evite efeitos fullscreen e partículas em excesso sem profiling. Coordene estilo com `game-art-direction`, integração com `godot-gameplay` e orçamentos com `game-performance`.
