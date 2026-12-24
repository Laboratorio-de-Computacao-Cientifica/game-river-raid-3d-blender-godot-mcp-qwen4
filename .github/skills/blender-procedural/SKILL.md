---
name: blender-procedural
description: Gere cenas e assets Blender reproduzíveis com Python. Use para malhas, collections, vegetação, rochas, materiais, layouts, parâmetros e operações repetíveis em lote.
---

# Blender Procedural

## Missão e acionamento
Automatizar criação repetível de assets com Python no Blender, preservando inspeção e dados-fonte.

## Entradas e autoridade
Antes de executar, confira versão do Blender, arquivo ativo, datablocks, collection-alvo, unidades e APIs Python disponíveis. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina contrato determinístico: parâmetros, seed, collection/destino, contagens esperadas e comportamento ao repetir.
2. Inspecione cena e nomes; não presuma objetos, collections ou APIs.
3. Torne o script idempotente quando possível: isole saídas, não apague dados alheios nem sobrescreva arquivos aprovados.
4. Use seed explícita e registre parâmetros e versão do Blender.
5. Valide contagens, transforms, geometria, materiais e exportações; apresente erros em vez de ocultá-los.
6. Teste em escopo pequeno, depois gere o lote completo e salve apenas no destino autorizado.

## Entregas e critérios de aceite
Forneça script/procedimento reproduzível, parâmetros, caminhos e evidências. Repetir as mesmas entradas deve produzir a estrutura esperada sem danificar dados não relacionados.

## Limites e colaboração
Não rode scripts destrutivos em cenas desconhecidas nem assuma conexão MCP. Obtenha autorização antes de instalar dependências ou alterar preferências globais. Use `blender-mcp-automation` apenas com ferramentas confirmadas; coordene estilo com `game-art-direction` e exportação com `asset-pipeline`.
