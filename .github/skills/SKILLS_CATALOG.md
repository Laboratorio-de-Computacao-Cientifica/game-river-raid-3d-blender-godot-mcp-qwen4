# Catálogo de Agent Skills — River Raiders 3D

Versão do catálogo: **1.0.0** — primeira versão funcional; criada conforme `docs/memorial-skills.md`.

| Skill | Versão | Responsabilidade / quando acionar | Auxiliares | Relacionadas | Validação |
|---|---|---|---|---|---|
| `game-design-gdd` | 1.0.0 | Regras, loop, progressão, balanceamento e escopo do jogo | — | `godot-gameplay`, `level-design-3d`, `enemy-ai-combat`, `game-testing` | Estrutura/conteúdo revisados; carregamento Copilot não testado |
| `game-art-direction` | 1.0.0 | Identidade visual, paleta, leitura e consistência entre biomas | — | `blender-low-poly`, `game-ui-ux`, `shaders-vfx`, `asset-pipeline` | Estrutura/conteúdo revisados; Art Bible ausente |
| `godot-architecture` | 1.0.0 | Cenas, nós, estado, Resources, sinais e serviços globais | — | `gdscript-engineering`, `godot-gameplay`, `game-testing` | Estrutura/conteúdo revisados; projeto Godot ausente |
| `gdscript-engineering` | 1.0.0 | Implementação e revisão segura de GDScript | — | `godot-architecture`, `godot-gameplay`, `game-testing` | Estrutura/conteúdo revisados; runtime não testado |
| `godot-gameplay` | 1.0.0 | Movimento, combate, recursos e protótipos jogáveis | — | `game-design-gdd`, `godot-architecture`, `enemy-ai-combat`, `game-testing` | Estrutura/conteúdo revisados; projeto Godot ausente |
| `blender-low-poly` | 1.0.0 | Modelagem otimizada e legível para gameplay | — | `game-art-direction`, `blender-procedural`, `asset-pipeline` | Estrutura/conteúdo revisados; asset não inspecionado |
| `blender-procedural` | 1.0.0 | Automação reprodutível com Python no Blender | — | `blender-mcp-automation`, `asset-pipeline`, `procedural-world-generation` | Estrutura/conteúdo revisados; exemplos não necessários |
| `blender-mcp-automation` | 1.0.0 | Operações Blender via ferramentas MCP expostas na sessão | — | `blender-procedural`, `blender-low-poly`, `asset-pipeline` | Estrutura/conteúdo revisados; conexão MCP não testada |
| `asset-pipeline` | 1.0.0 | Exportação e importação de assets Blender → Godot | — | `blender-low-poly`, `blender-mcp-automation`, `game-performance` | Estrutura/conteúdo revisados; pipeline não executado |
| `level-design-3d` | 1.0.0 | Layout, rota, obstáculos, ritmo e legibilidade dos níveis | — | `game-design-gdd`, `procedural-world-generation`, `game-testing` | Estrutura/conteúdo revisados; playtest pendente |
| `procedural-world-generation` | 1.0.0 | Geração de ambiente determinística e limitada | — | `level-design-3d`, `blender-procedural`, `game-performance` | Estrutura/conteúdo revisados; benchmark pendente |
| `enemy-ai-combat` | 1.0.0 | Estados, ataques, contra-jogo e chefes | — | `game-design-gdd`, `godot-gameplay`, `level-design-3d`, `game-testing` | Estrutura/conteúdo revisados; playtest pendente |
| `shaders-vfx` | 1.0.0 | Shaders, água, efeitos e feedback visual | — | `game-art-direction`, `godot-gameplay`, `game-performance` | Estrutura/conteúdo revisados; renderer não testado |
| `game-ui-ux` | 1.0.0 | HUD, menus, acessibilidade e feedback de interface | — | `game-design-gdd`, `game-art-direction`, `godot-architecture`, `game-testing` | Estrutura/conteúdo revisados; teste visual pendente |
| `game-audio` | 1.0.0 | Design, integração, mixagem e proveniência de áudio | — | `godot-gameplay`, `game-ui-ux`, `game-art-direction` | Estrutura/conteúdo revisados; teste de mix pendente |
| `game-testing` | 1.0.0 | Testes, regressão, critérios e evidências | — | Todas as Skills que implementam mudanças | Estrutura/conteúdo revisados; projeto/harness ausente |
| `game-performance` | 1.0.0 | Profiling e otimização com métricas reproduzíveis | — | `godot-architecture`, `shaders-vfx`, `procedural-world-generation` | Estrutura/conteúdo revisados; benchmark pendente |
| `game-documentation` | 1.0.0 | Documentação, decisões, rastreabilidade e handoff | — | Todas as Skills | Estrutura/conteúdo e links locais revisados |

## Uso
Escolha a Skill pela responsabilidade, não por uma sequência fixa. Confirme sempre o estado atual do projeto. Em particular, valide a versão-alvo do Godot e as ferramentas MCP realmente expostas antes de recomendar operações dependentes delas.
