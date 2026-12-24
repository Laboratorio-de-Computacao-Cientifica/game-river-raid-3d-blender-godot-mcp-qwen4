# HANDOFF — River Raiders 3D

**Data:** 2026-12-24 · **Agente responsável:** River Raiders Producer (implementação direta nesta sessão)
**Formato:** `docs/AGENT_HANDOFF_PROTOCOL.md`

```text
Tarefa: Criar o jogo conforme docs/memorial-game.md, usando as imagens de
referência de images/ e Blender para modelagem; detalhado.
Agente responsável: Producer (executou integração de todas as especialidades).
Resultado: Implementado (slice jogável completo) — ver Evidência abaixo.

Arquivos criados:
  project.godot, icon.svg, .gitignore (seção Godot)
  tools/build_assets.py, tools/gen_audio.py
  scripts/core/{event_bus,save_manager,audio_manager,game_manager,effects_manager}.gd
  scripts/player/player_controller.gd, scripts/combat/projectile.gd
  scripts/enemies/{enemy_base,wave_director}.gd
  scripts/bosses/{boss_base,boss_part}.gd
  scripts/level/{level_resource,level_database,chunk,level_manager,obstacle}.gd
  scripts/effects/explosion.gd, scripts/collectibles/pickup.gd
  scripts/gameplay/{game,camera_rig}.gd, scripts/main/main.gd
  scripts/ui/{hud,pause_menu,settings_menu,main_menu,mission_select,results_screen}.gd
  scenes/** (13 cenas .tscn mínimas), assets/shaders/water.gdshader
  assets/3d/exported/*.glb (34), assets/audio/{sfx,music}/*.wav (21)
  tests/test_runner.{gd,tscn}
  ART_ASSETS.md, MODELING_GUIDE.md, CHANGELOG.md, handoff.md, seção README

Arquivos alterados: .gitignore, README.md (seção jogo; uma linha de timestamp
pré-existente do responsável foi preservada, não revertida).

Skills consultadas: nenhuma carregada (convenções internas Godot/Blender
aplicadas diretamente; economia de contexto do repositório).

Testes realizados:
  1) Blender headless: `blender --background --python tools/build_assets.py`
     → 34 GLB exportados (log de build).
  2) Áudio: `python3 tools/gen_audio.py` → 21 WAV.
  3) Import Godot: `godot4 --headless --path . --import` → 112 recursos
     importados em .godot/imported (após excluir images/ e blender/ do scan).
  4) Suíte: `godot4 --headless --path . --scene res://tests/test_runner.tscn`
     → PASS: 31  FAIL: 0, exit 0 (autoloads, banco de níveis, proporção do GLB
     raptor_x, movimento/combustível do jogador, projétil×inimigo, pickup,
     save roundtrip, chunk fora do canal de rio, streams de áudio, smoke da
     cena de jogo (chunks+HUD+progresso), fases do chefe, 5 cenas de menu).

Resultado dos testes: verde (31/31) sem SCRIPT ERROR no log.

Pendências:
  - Playtest visual (capturas por bioma, legibilidade, mixagem): PENDENTE —
    requer execução com display/GPU.
  - Renderizações de referência (turntables): PENDENTE — requer EEVEE/GL.
  - Blender MCP: as ferramentas MCP não estavam expostas nesta sessão; a
    modelagem foi feita via Blender headless reprodutível (alternativa
    documentada em MODELING_GUIDE.md). Se o MCP for exposto, revalidar o
    fluxo e opcionalmente migrar edição manual para o MCP.
  - Expansões futuras do memorial (multiplayer, conquistas, etc.): fora do
    escopo deste slice.

Riscos:
  - Import headless travou enquanto images/ (JPEGs de referência) e
    blender/river-raid.blend1 estavam no scan; contornado com .gdignore nas
    duas pastas. Se reverter, o import volta a travar neste host.
  - Processos Godot órfãos de tentativas anteriores permanecem ativos (o
    sandbox desta sessão não permite kill); estão ociosos, mas o responsável
    pode querer reiniciá-los.
  - Dificuldade/economia de combustível não balanceados em playtest real.

Próxima ação recomendada: abrir o projeto no Godot 4.5 com display
(`godot4 --path . -e`), jogar a Fase 1 e registrar capturas por bioma para
revisão de Art Direction (Agente Art Director) e balanceamento (QA).

Atualização 2026-12-24 (execução): jogo lançado com sucesso via
`godot4 --path . --rendering-driver opengl3` (OpenGL 4.6, radeonsi). Bug
corrigido no caminho: `change_scene_to_file()` em `_ready()` falhava com
"Parent node is busy"; trocado por `call_deferred` (main/game_manager/main_menu/
mission_select). Playtest humano (input, mixagem, legibilidade) segue PENDENTE.
```

## Decisões registradas

- **ADR-001 — Modelagem via Blender headless**: MCP indisponível na sessão;
  `tools/build_assets.py` é a fonte autoritativa (determinística por seed).
- **ADR-002 — Níveis data-driven em código** (`LevelDatabase`): única fonte de
  verdade; `.tres` não usados para evitar duplicação.
- **ADR-003 — UI construída em código** a partir de cenas-raiz mínimas: reduz
  risco sintático de `.tscn` e mantém convenções de tema centralizadas.
- **ADR-004 — `images/` e `blender/` excluídos do scan do editor** via
  `.gdignore`: são material de referência, não assets do jogo.

## Estado por área

| Área | Estado |
|---|---|
| Core (autoloads/save/áudio/eventos) | Implementado, testado |
| Jogador/armas/combustível | Implementado, testado (lógica), playtest pendente |
| Inimigos/chefes | Implementado, testado (fases do chefe), playtest pendente |
| Níveis/chunks/água | Implementado, smoke testado |
| UI completa | Implementada, cenas constroem sem erro |
| Assets 3D/áudio | Gerados e importados |
| Validação visual/áudio final | PENDENTE (requer display) |