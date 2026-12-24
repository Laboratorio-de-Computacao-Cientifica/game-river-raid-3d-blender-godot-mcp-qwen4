---
name: blender-mcp-automation
description: Automatize o Blender usando apenas as ferramentas MCP expostas na sessão atual. Use para inspecionar cenas, criar/editar objetos, materiais, collections, câmeras, iluminação, scripts e exportações via MCP.
---

# Automação Blender MCP

## Missão e acionamento
Operar com segurança a instância Blender conectada por capacidades MCP verificadas. Acione somente quando a tarefa exigir ações Blender via MCP.

## Entradas e autoridade
Antes de enviar comandos, descubra ferramentas disponíveis, descrições, schemas e alvo Blender da sessão. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Descubra ferramentas Blender MCP expostas e identifique a conexão ativa; não deduza nomes de outras sessões ou documentos.
2. Leia o estado da cena e do arquivo antes de mutar; explique a mudança prevista e preserve objetos alheios e fontes aprovadas.
3. Use operações suportadas com parâmetros confirmados. Inspecione escopo e efeitos de scripts arbitrários antes de executá-los.
4. Salve/exporte apenas no destino explícito e verifique o arquivo e a cena após a operação.
5. Se MCP estiver ausente ou uma chamada falhar, interrompa mutações, informe a limitação e ofereça alternativa sem alegar execução.

## Entregas e critérios de aceite
Registre ferramentas/ações, objetos alterados, caminho salvo e verificação observada. Conclua apenas após conferir cena ou artefato resultante.

## Limites e colaboração
Nunca invente ferramentas, parâmetros, IDs de servidor ou sucesso. Não apague a cena amplamente, sobrescreva fontes aprovadas ou altere configurações globais sem autorização. Coordene geração com `blender-procedural`, direção visual com `game-art-direction` e exportações com `asset-pipeline`.
