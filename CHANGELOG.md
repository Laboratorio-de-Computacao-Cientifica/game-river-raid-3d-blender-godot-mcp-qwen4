# CHANGELOG

## 2026-12-24 — Níveis de dificuldade e correção dos tiros nas naves grandes

### Corrigido
- Núcleo dos chefes nunca era atingido (ficava acima da linha de tiro) e torres eram
  atingidas só em parte do balanço; os chefes não podiam ser derrotados.
- Torre destruída continuava absorvendo os tiros destinados à torre atrás dela.
- Bombardeiro podia ficar acima da linha de tiro e tinha hitbox menor que as asas.
- Rajada do núcleo dos chefes passava por cima do jogador.

### Adicionado
- Dificuldade Fácil, Normal (equilíbrio anterior) e Difícil, escolhida no menu principal.

### Alterado
- Inimigos convergem para a altura do jogador; hitboxes seguem o tamanho dos modelos.
- A barra do chefe soma torres e núcleo.

## 2026-12-24 — Áudio novo e redesenho das interfaces

### Corrigido
- Música e motor repetiam só um trecho (4,9 s de 24 s; 0,4 s de 2 s): o fim do loop
  era calculado pelo tamanho do WAV já comprimido (QOA).
- Seleção de missão, configurações e resultados saíam da tela; a pausa ficava sob o HUD;
  as configurações abertas pelo menu principal ficavam atrás dos botões.
- Cliques de interface não tocavam durante a pausa.

### Alterado
- `tools/gen_audio.py` reescrito: efeitos em 44,1 kHz com filtros e reverberação,
  músicas em OGG estéreo com estrutura própria e ambiência por bioma (requer `ffmpeg`).
- Novos sons: acerto em inimigo, foco de botão, vitória e derrota.
- `AudioManager`: crossfade, tom do motor conforme a velocidade, limitador no Master.
- Menus e HUD redesenhados (`ui_kit.gd`), com navegação por teclado e gamepad, textos
  em português, fundo 3D real (`menu_backdrop.gd`) e miniaturas por missão.
- Projéteis com halo, explosões com clarão e onda de choque; rochas sem musgo nos
  biomas industrial e neon.

## 2026-12-24 — Revisão de arte e correção da parede no rio

### Corrigido
- Terrenos exportados em pé: cada chunk colocava uma parede de 80 m atravessada no
  rio. A geometria agora é horizontal, e um teste protege o corredor de voo.
- Raptor-X voava de ré (nariz em +Z); canhões dos chefes apontavam para longe do jogador.
- Partículas de explosão e propulsão sem `draw_pass_1` (invisíveis).
- HUD: objetivo sobreposto à barra de combustível e objetivo inicial que nunca aparecia.

### Alterado
- `tools/build_assets.py` reescrito: cânions em estratos com cascatas e vegetação
  (2 variações por bioma), cores por vértice, nova Raptor-X, inimigos, chefes, pontes
  em arco/treliça, torre de vigia, cacto e arbustos.
- Shaders novos: rocha (`terrain`), folhagem com vento, cascata e céu com nuvens/estrelas;
  água reescrita (ondulações, profundidade, espuma nas margens).
- Iluminação por bioma: céu, tonemap ACES, glow, neblina, SSAO (Forward+) e partículas
  ambientais (neve, pólen, poeira, brasas).

### Documentação e repositório
- `README.md` reorganizado como guia didático, com capturas em `docs/images/`.
- `.gitignore` enxuto (Godot, Blender, Python); removidas regras de firmware.
- Ferramenta de capturas: `tools/capture_screenshots.tscn`.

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