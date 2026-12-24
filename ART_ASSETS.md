# ART_ASSETS.md — Inventário de ativos

River Raiders 3D. Todos os modelos são **originais**, gerados proceduralmente por
`tools/build_assets.py` (Blender 5.3 headless) e exportados como glTF 2.0 binário (`.glb`).
Todo o áudio é **original**, sintetizado por `tools/gen_audio.py` (stdlib Python).
Nenhum asset de River Raid (Atari) ou de terceiros foi copiado.

Convenções: ver `MODELING_GUIDE.md`. Fontes editáveis: regeneráveis pelo script
(o repositório preserva os `.blend` futuros; hoje a fonte autoritativa é o script).

## 3D — `assets/3d/exported/`

| Arquivo | Categoria | Utilização | Poly (aprox.) | Estado |
|---|---|---|---|---|
| raptor_x.glb | Aeronave jogador | `scenes/player/RaptorX.tscn` | 1,2k tris | Gerado/importado |
| enemy_interceptor/bomber/drone.glb | Inimigos | Ondas | 280–620 tris | Gerado/importado |
| boss_canyon_guardian/leviathan_core.glb | Chefes | Fases 1–3 / 4–5 | 0,8–1,2k tris | Gerado/importado |
| boss_turret_pod/pylon.glb | Partes de chefe | Destrutíveis | ~250 tris | Gerado/importado |
| tree_jungle_a/b, palm_tree, tree_pine, bush, cactus, desert_shrub.glb | Vegetação | Margens e platôs | 210–480 tris | Gerado/importado |
| rock_a/b, ice_rock, ice_spike, mesa_rock, crystal_neon.glb | Rochas/cristais | Obstáculos e decoração | 110–220 tris | Gerado/importado |
| bridge_stone/wood/metal.glb | Pontes | Travessias (38 m) | 1,1–1,3k tris | Gerado/importado |
| watchtower, tower_comms, radar_dish, factory_block, neon_sign, fuel_depot.glb | Estruturas | Margens e platôs | 260–900 tris | Gerado/importado |
| buoy.glb | Objeto | Marcador de rio | 200 tris | Gerado/importado |
| pickup_fuel/energy.glb | Coletáveis | Combustível / energia | 220–300 tris | Gerado/importado |
| terrain_{jungle,desert,ice,industrial,neon}_{0,1}.glb | Cenário | Chunks com penhascos, cascatas e vegetação | 22–42k tris | Gerado/importado |

## Áudio — `assets/audio/`

SFX (`sfx/`, WAV mono 44,1 kHz): laser, enemy_laser, missile, explosion_small,
explosion_big, hit_player, hit_enemy, pickup_fuel, pickup_energy, alarm_low_fuel,
boss_alarm, ui_hover, ui_click, ui_confirm, splash, victory, defeat, engine_loop (loop 3 s).
Música (`music/`, OGG estéreo): menu_theme, biome_jungle, biome_desert, biome_ice,
biome_industrial, biome_neon, boss_theme (loops 26–51 s).
Ambiência (`ambience/`, OGG estéreo, 18 s): ambient_{jungle,desert,ice,industrial,neon}.
Gerador: `python3 tools/gen_audio.py` (stdlib + `ffmpeg` com libvorbis).

## Interface — `assets/ui/`

`biome_0..4.jpg`: miniaturas da seleção de missão, capturadas do próprio jogo
(`tools/capture_screenshots.tscn -- level=0,1,2,3,4 nohud=1 width=480 tag=biome`).

## Evidência de geração/validação

- Blender: `blender --background --factory-startup --python tools/build_assets.py` → 43 GLB.
- Godot: `godot4 --headless --path . --import` seguido da suíte `tests/test_runner.tscn`
  → PASS 44 / FAIL 0 em 2026-12-24 (inclui corredor de voo livre, orientação da Raptor-X,
  tiros que acertam bombardeiro e chefes, dificuldade,
  loop completo do motor e presença de músicas e ambiências).
- Capturas em jogo revisadas nos 5 biomas (OpenGL). Forward+ **PENDENTE** (sem Vulkan neste host).
- Renderizações de referência (turntable): **PENDENTE**.