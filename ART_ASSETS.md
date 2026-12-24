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
| raptor_x.glb | Aeronave jogador | `scenes/player/RaptorX.tscn` | ~400 tris | Gerado/importado |
| enemy_interceptor.glb | Inimigo | Interceptor (perseguição) | ~120 tris | Gerado/importado |
| enemy_bomber.glb | Inimigo | Bomber (rota/ataque pesado) | ~300 tris | Gerado/importado |
| enemy_drone.glb | Inimigo | Drone (enxame/evasivo) | ~200 tris | Gerado/importado |
| boss_canyon_guardian.glb | Chefe | Fase 2/3/4 (plataforma + 4 torres) | ~1500 tris | Gerado/importado |
| boss_leviathan_core.glb | Chefe | Fase 4/5 (fortaleza + núcleo) | ~1500 tris | Gerado/importado |
| boss_turret_pod.glb | Chefe (parte) | Partes destrutíveis do Guardian | ~150 tris | Gerado/importado |
| boss_pylon.glb | Chefe (parte) | Partes destrutíveis do Leviathan | ~120 tris | Gerado/importado |
| tree_jungle_a/b.glb | Vegetação | Fase 1 dispersão | ~80 tris cada | Gerado/importado |
| palm_tree.glb | Vegetação | Fases 1/menu | ~120 tris | Gerado/importado |
| tree_pine.glb | Vegetação | Fase 3 | ~90 tris | Gerado/importado |
| desert_shrub.glb | Vegetação | Fase 2 | ~60 tris | Gerado/importado |
| rock_a/b.glb | Rochas | Obstetos/decoração | ~80 tris | Gerado/importado |
| ice_rock.glb / ice_spike.glb | Gelo | Fase 3 | ~80/120 tris | Gerado/importado |
| mesa_rock.glb | Rocha | Fase 2 (butte) | ~120 tris | Gerado/importado |
| crystal_neon.glb | Cristal | Fase 5 (emissivo) | ~60 tris | Gerado/importado |
| bridge_wood.glb | Estrutura | Fases 1/3 (travessia rio) | ~300 tris | Gerado/importado |
| bridge_metal.glb | Estrutura | Fases 2/4/5 | ~400 tris | Gerado/importado |
| tower_comms.glb | Estrutura | Antena/comunicação | ~200 tris | Gerado/importado |
| radar_dish.glb | Estrutura | Radar | ~150 tris | Gerado/importado |
| factory_block.glb | Estrutura | Fase 4 | ~300 tris | Gerado/importado |
| neon_sign.glb | Estrutura | Fase 5 (emissivo) | ~60 tris | Gerado/importado |
| fuel_depot.glb | Estrutura | Postos de combustível | ~200 tris | Gerado/importado |
| buoy.glb | Objeto | Marcador de rio (afunda) | ~60 tris | Gerado/importado |
| pickup_fuel.glb | Coletável | Combustível (+35) | ~80 tris | Gerado/importado |
| pickup_energy.glb | Coletável | Energia (+40) | ~80 tris | Gerado/importado |
| terrain_jungle/desert/ice/industrial/neon.glb | Terreno | Margens por bioma (canal de rio recavado) | ~2k tris cada | Gerado/importado |

## Áudio — `assets/audio/`

SFX (`sfx/`): laser, enemy_laser, missile, explosion_small, explosion_big, hit_player,
pickup_fuel, pickup_energy, alarm_low_fuel, boss_alarm, ui_click, ui_confirm, splash,
engine_loop (loop 2 s).
Música (`music/`): menu_theme, biome_jungle, biome_desert, biome_ice, biome_industrial,
biome_neon, boss_theme (loops 20–24 s).

## Evidência de geração/validação

- Blender: `blender --background --python tools/build_assets.py` → 34 GLB (log de build).
- Godot: `godot4 --headless --path . --import` → 112 recursos importados; suíte
  `tests/test_runner.tscn` → PASS 31 / FAIL 0 em 2026-12-24 (inclui verificação
  de proporção do `raptor_x.glb` e smoke da cena de jogo).
- Renderizações de referência (turntable): **PENDENTE** — exige contexto GL/EEVEE,
  indisponível em headless neste host.