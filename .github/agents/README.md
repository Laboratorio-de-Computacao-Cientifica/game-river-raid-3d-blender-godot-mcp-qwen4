# Agentes especializados do River Raiders 3D

Os perfis desta pasta permitem ao GitHub Copilot do VS Code selecionar especialistas por responsabilidade. As regras globais continuam em [copilot-instructions.md](../copilot-instructions.md).

## Como usar

1. Abra o Agent Picker no chat do Copilot.
2. Selecione o especialista correspondente à tarefa.
3. Para trabalhos médios ou grandes, selecione `River Raiders Producer` para planejar e delegar.
4. Consulte o catálogo em [AGENT_CATALOG.md](AGENT_CATALOG.md) e o modelo operacional em [../docs/AGENT_OPERATING_MODEL.md](../../docs/AGENT_OPERATING_MODEL.md).

## Coordenador

- `river-raiders-producer.agent.md`: coordena escopo, especialistas, dependências, revisão e handoff.

## Especialistas

- `game-designer.agent.md`
- `technical-architect.agent.md`
- `gameplay-programmer.agent.md`
- `combat-ai-engineer.agent.md`
- `art-director.agent.md`
- `blender-technical-artist.agent.md`
- `world-level-designer.agent.md`
- `ui-ux-designer.agent.md`
- `vfx-audio-artist.agent.md`
- `qa-performance-engineer.agent.md`
- `documentation-curator.agent.md`

Cada agente declara aliases de ferramenta do VS Code e, nos perfis técnicos, o servidor MCP `context7` (ver catálogo). Skills são referenciadas no corpo do perfil e devem ser carregadas apenas quando relevantes.
