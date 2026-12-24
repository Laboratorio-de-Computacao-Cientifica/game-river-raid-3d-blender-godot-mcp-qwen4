---
name: asset-pipeline
description: Integre assets-fonte do Blender ao Godot com segurança. Use para exportação GLB/glTF, nomes, escala/orientação, materiais, animações, colisões, reimportação, versionamento e validação.
---

# Pipeline de Assets

## Missão e acionamento
Tornar previsível e reversível a integração Blender→Godot. Acione ao exportar, importar, substituir ou depurar assets entre ferramentas.

## Entradas e autoridade
Inspecione `.blend`, configurações de exportação, versão/configuração do projeto Godot, saída do importer e Git. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md). Registre a ausência do projeto ou Asset Bible se aplicável.

## Procedimento
1. Preserve a fonte `.blend` e confirme o caminho de saída aprovado.
2. Confira unidades, eixos, origem, nomes, materiais, texturas, animações e estratégia de colisão.
3. Exporte glTF 2.0/GLB com opções compatíveis com a versão do Blender; registre opções de compatibilidade.
4. Importe no projeto Godot e confira escala, orientação, materiais, animações, colisões, warnings e estabilidade ao reimportar.
5. Revise mudanças no Git e garanta que substituições não removam conteúdo aprovado.

## Entregas e critérios de aceite
Registre fonte/saída, configurações, versões-alvo, evidências, limitações e rollback. Aceite somente se a saída existir e o resultado no engine atender ao brief.

## Limites e colaboração
Não presuma defaults de importer, eixo ou escala; inspecione. Não sobrescreva fontes nem versione caches sem política. Coordene modelagem com `blender-low-poly`, automação com `blender-procedural`/`blender-mcp-automation` e impacto no runtime com `game-performance`.
