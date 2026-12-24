# CHANGELOG

## 2026-12-24 — Slice jogável inicial (vertical slice)

### Adicionado
- Projeto Godot 4.5 (`project.godot`) com autoloads: `EventBus`, `SaveManager`,
  `AudioManager`, `GameManager`, `EffectsManager`.
- Missão completa: 5 biomas data-driven (`scripts/level/level_database.gd`),
  streaming de chunks fluviais com pool (`level_manager.gd`, `chunk.gd`),
  shader de água animada (`assets/shaders/water.gdshader`).
- Raptor-X: movimento com inclinação, combustível, integridade, energia,
  canhão + míssil, respawn com invulnerabilidade (`scripts/player/player_controller.gd`).
- Inimigos: Interceptor/Bomber/Drone com padrões próprios (`enemy_base.gd`) e
  diretor de ondas com dificuldade progressiva (`wave_director.gd`).
- Chefes em 2 fases com partes destrutíveis: Canyon Guardian e Leviathan Core
  (`boss_base.gd`, `boss_part.gd`).
- UI: HUD (score/vidas/barras/progresso/objetivo/boss), pause, settings com
  remapeamento de teclas, menu principal com fundo 3D animado, seleção de missão
  e tela de resultados com classificação (`scripts/ui/*`).
- Salvamento persistente (configurações, binds, recordes, desbloqueio).
- 34 modelos low-poly originais via Blender headless (`tools/build_assets.py`).
- 21 faixas SFX/música originais via síntese procedural (`tools/gen_audio.py`).
- Suíte de testes headless (`tests/test_runner.tscn`).
- Documentação: `ART_ASSETS.md`, `MODELING_GUIDE.md`, `handoff.md`.

### Corrigido
- `change_scene_to_file()` chamado durante `_ready()` falhava com "Parent node
  is busy" (detected no primeiro launch com display); trocado por
  `call_deferred` em `main.gd`, `game_manager.gd`, `main_menu.gd` e
  `mission_select.gd`. Jogo validado em execução real (OpenGL 4.6/radeonsi).
- Revisão completa (2026-12-24): volume "master" sem clamp gerava `-inf` dB;
  opção de Qualidade não tinha efeito (agora controla sombras do sol).
  Suíte revalidada: 33/33 PASS, execução de 60 s sem erros de script.

- Coletáveis flutuavam na altura da água (inalcançáveis) e reabastecer
  desligava o motor; spawn de inimigos/chefe gerava erros `!is_inside_tree()`.

### Pendente conhecido
- Renderizações de referência (turntable) — requer GPU/EEVEE.
- Validação visual (capturas de tela por bioma) — requer execução com display.
- Importação de assets headless incompleta neste host (ver `handoff.md`).