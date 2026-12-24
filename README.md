# TESTE DE DESENVOLVIMENTO DE LONGA DURAÇÃO COM MODELO Qwen4 35B

Teste de desenvolvimento de longa duração com modelo Qwen4 35B com esforço extra alto. Inferência llama.cpp com contexto de 1M de tokens.

## ESTUDO DE CASO ESCOLHIDO

Desenvolvimento de game com as tecnologias Godot, Blender e MCP. O objetivo é criar um jogo 3D com mecânicas de combate, exploração e narrativa, utilizando inteligência artificial para gerar conteúdo dinâmico e interativo.

### JUSTIVICATIVA

Trata-se de um estudo de caso que envolve múltiplas disciplinas de desenvolvimento de jogos, incluindo design, programação, arte e áudio. A escolha do modelo Qwen4 35B com esforço extra alto permite explorar a capacidade do modelo em lidar com tarefas complexas e gerar soluções criativas para os desafios do desenvolvimento de jogos.

## AGRADECIMENTOS ESPECIAIS

Centro de Supercomputação para Inovação Industrial do SENAI CIMATEC por
possibilitar a realização do experimento e fornecer infraestrutura de
computação de alto desempenho para treinamento e execução do modelo de
linguagem.


## PREPARAÇÃO DO AMBIENTE

### FERRAMENTAS NECESSÁRIAS

- vscode

- godot

-blender

### PROCEDIMENTO

1 - instalação das extensões: Blender Python Code Templates e Blender Development

2 - criar as skills conforme o arquivo docs/memorial-skills.md

3 - criar os agentes especializados com base nas skills usando o arquivo docs/memorial-agents.md

4 - usar o Qwen4 35B esforço extra alto inferência llama.cpp com contexto de 1M de tokens para gerar conteúdo dinâmico e interativo para o desenvolvimento do jogo.

INÍCIO 11:05 2024-06-10
TÉRMINO 11:00 2024-06-17

---

## River Raiders 3D — jogo

Jogo arcade 3D original inspirado no clássico River Raid, implementado em
**Godot 4.5 / GDScript** com assets 3D low-poly gerados por **Blender 5.3**
(headless) e áudio original sintetizado proceduralmente.

### Executar

```bash
# abrir no editor (importa os assets na primeira vez)
godot4 --path . -e

# ou executar a cena principal
godot4 --path .

# suíte de testes headless (exit 0 = tudo passa)
godot4 --headless --path . --scene res://tests/test_runner.tscn
```

### Conteúdo do slice jogável

- 5 missões/biomas data-driven: Emerald River, Red Canyon, Frozen Passage,
  Industrial Frontier, Neon Delta (`scripts/level/level_database.gd`).
- Raptor-X com combustível, integridade, energia, canhão e míssil; respawn com
  invulnerabilidade; câmera com shake.
- 3 classes de inimigos + diretor de ondas com dificuldade progressiva.
- 2 chefes em duas fases com partes destrutíveis (Canyon Guardian, Leviathan Core).
- Streaming modular de chunks fluviais com pool e shader de água animada.
- HUD, pause, settings com remapeamento de teclas, seleção de missão,
  tela de resultados com classificação, salvamento persistente.

### Controles

Teclado: `A/D` ou setas (lateral), `W/S` (velocidade), `Espaço` (canhão),
`Shift` (míssil), `Esc` (pausa). Gamepad: analógico esquerdo, `A` (canhão),
`RB` (míssil), `Start` (pausa). Remapeável em Configurações.

### Regenerar assets

```bash
blender --background --python tools/build_assets.py   # 34 GLB low-poly
python3 tools/gen_audio.py                            # SFX + música
```

Documentação: [`handoff.md`](handoff.md), [`ART_ASSETS.md`](ART_ASSETS.md),
[`MODELING_GUIDE.md`](MODELING_GUIDE.md), [`CHANGELOG.md`](CHANGELOG.md) e
[`docs/memorial-game.md`](docs/memorial-game.md).

##  Licença

MIT License — Copyright 2026 William da Silva Vianna. Consulte
[`LICENSE`](LICENSE).