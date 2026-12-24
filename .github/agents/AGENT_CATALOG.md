---
description: "Documentação dos agentes; não é um agente."
tools: []
user-invocable: false
disable-model-invocation: true
---

# Catálogo de agentes

Os 12 agentes são invocáveis pelo usuário.

## Ferramentas

| Agentes | Ferramentas |
|---|---|
| River Raiders Producer | `read`, `search`, `edit`, `execute`, `todo`, `agent` |
| Game Designer, Art Director, Documentation Curator | `read`, `search`, `edit`, `todo` |
| Os outros oito especialistas | `read`, `search`, `edit`, `execute`, `todo`, `web`, `context7/*` |

`context7/*` depende de um servidor MCP `context7` configurado na máquina (hoje em `~/.copilot/mcp-config.json`, fora do repositório). Sem ele a entrada é ignorada e resta `web`. Nenhum servidor MCP de Blender ou Godot foi encontrado.

## Agentes

| Agente | Arquivo | Especialidade | Skills associadas | Estado |
|---|---|---|---|---|
| River Raiders Producer | `river-raiders-producer.agent.md` | Coordenação, escopo, integração e handoff | `game-design-gdd`, `godot-architecture`, `game-documentation`, `game-testing` | Criado; carregamento no Agent Picker pendente |
| Game Designer | `game-designer.agent.md` | GDD, loop, mecânicas, progressão e balanceamento | `game-design-gdd`, `level-design-3d`, `enemy-ai-combat`, `game-ui-ux`, `game-documentation` | Criado; carregamento no Agent Picker pendente |
| Technical Architect | `technical-architect.agent.md` | Arquitetura Godot e decisões técnicas | `godot-architecture`, `gdscript-engineering`, `game-performance`, `game-documentation` | Criado; carregamento no Agent Picker pendente |
| Gameplay Programmer | `gameplay-programmer.agent.md` | Implementação de gameplay em GDScript | `godot-gameplay`, `gdscript-engineering`, `godot-architecture`, `game-testing`, `game-performance` | Criado; carregamento no Agent Picker pendente |
| Combat AI Engineer | `combat-ai-engineer.agent.md` | IA e combate inimigo | `enemy-ai-combat`, `godot-gameplay`, `gdscript-engineering`, `game-design-gdd`, `game-testing` | Criado; carregamento no Agent Picker pendente |
| Art Director | `art-director.agent.md` | Identidade visual e consistência | `game-art-direction`, `blender-low-poly`, `asset-pipeline`, `game-ui-ux`, `shaders-vfx` | Criado; carregamento no Agent Picker pendente |
| Blender Technical Artist | `blender-technical-artist.agent.md` | Blender, Python, assets e exportação | `blender-low-poly`, `blender-procedural`, `blender-mcp-automation`, `asset-pipeline`, `game-art-direction` | Criado; sem servidor Blender MCP configurado |
| World and Level Designer | `world-level-designer.agent.md` | Biomas, layouts e geração procedural | `level-design-3d`, `procedural-world-generation`, `blender-procedural`, `game-art-direction`, `game-performance` | Criado; carregamento no Agent Picker pendente |
| UI/UX Designer | `ui-ux-designer.agent.md` | HUD, menus e acessibilidade | `game-ui-ux`, `game-art-direction`, `godot-gameplay`, `gdscript-engineering`, `game-testing` | Criado; carregamento no Agent Picker pendente |
| VFX and Audio Artist | `vfx-audio-artist.agent.md` | Efeitos visuais e sonoros | `shaders-vfx`, `game-audio`, `game-art-direction`, `asset-pipeline`, `game-performance` | Criado; carregamento no Agent Picker pendente |
| QA and Performance Engineer | `qa-performance-engineer.agent.md` | Testes, regressão e desempenho | `game-testing`, `game-performance`, `gdscript-engineering`, `godot-architecture`, `asset-pipeline` | Criado; carregamento no Agent Picker pendente |
| Documentation Curator | `documentation-curator.agent.md` | Documentação e rastreabilidade | `game-documentation`, `game-design-gdd`, `godot-architecture`, `game-art-direction` | Criado; carregamento no Agent Picker pendente |

O estado de carregamento real só pode ser informado após abertura e teste no Agent Picker do VS Code.
