# TESTE DE DESENVOLVIMENTO DE LONGA DURAÇÃO COM MODELO Qwen4 35B

Teste de desenvolvimento de longa duração com modelo Qwen4 35B com esforço extra alto. Inferência llama.cpp com contexto de 1M de tokens.

## ESTUDO DE CASO ESCOLHIDO

Desenvolvimento de game com as tecnologias Godot, Blender e MCP. O objetivo é criar um jogo 3D com mecânicas de combate, exploração e narrativa, utilizando inteligência artificial para gerar conteúdo dinâmico e interativo. O jogo foi inspirado no River Ride do Atari, mas com ambientação e mecânicas próprias. O estudo de caso envolve a criação de cinco biomas distintos, cada um com inimigos, obstáculos e desafios únicos, culminando em chefes de fase.

### JUSTIFICATIVA

Trata-se de um estudo de caso que envolve múltiplas disciplinas de desenvolvimento de jogos, incluindo design, programação, arte e áudio. A escolha do modelo Qwen4 35B com esforço extra alto permite explorar a capacidade do modelo em lidar com tarefas complexas e gerar soluções criativas para os desafios do desenvolvimento de jogos.

## PREPARAÇÃO DO AMBIENTE

Esta preparação serve para **reproduzir o experimento**, isto é, desenvolver o
jogo com agentes de IA. Para apenas jogar, vá direto ao
[Começo rápido](#1-começo-rápido).

### FERRAMENTAS NECESSÁRIAS

| Ferramenta | Papel no experimento |
|---|---|
| [Visual Studio Code](https://code.visualstudio.com/) com GitHub Copilot Chat (modo *Agent*) | Ambiente onde os agentes trabalham |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) com o modelo Qwen4 35B | Inferência: esforço extra alto, contexto de 1M de tokens |
| [Godot](https://godotengine.org/download) 4.5 | Motor do jogo |
| [Blender](https://www.blender.org/download/) 5.3 | Modelagem 3D |
| Python 3 e [FFmpeg](https://ffmpeg.org/download.html) | Geração do áudio |

### PROCEDIMENTO

1. **Instalar as extensões do VS Code**:
   [Blender Development](https://marketplace.visualstudio.com/items?itemName=jacqueslucke.blender-development)
   (liga o editor ao Blender) e
   [Blender Python Code Templates](https://marketplace.visualstudio.com/items?itemName=blenderfreetimeprojects.blender-python-code-templates)
   (modelos de código).

   ```bash
   code --install-extension jacqueslucke.blender-development
   code --install-extension blenderfreetimeprojects.blender-python-code-templates
   ```

2. **Criar as skills** (guias de procedimento) com o prompt de
   [`docs/memorial-skills.md`](docs/memorial-skills.md). Elas ficam em
   `.github/skills/` ([catálogo](.github/skills/SKILLS_CATALOG.md)).

3. **Criar os agentes especializados**, baseados nas skills, com o prompt de
   [`docs/memorial-agents.md`](docs/memorial-agents.md). Eles ficam em
   `.github/agents/` ([catálogo](.github/agents/AGENT_CATALOG.md)).

4. **Desenvolver o jogo** com o Qwen4 35B (esforço extra alto, llama.cpp,
   contexto de 1M de tokens), partindo do pedido descrito em
   [`docs/memorial-game.md`](docs/memorial-game.md).

---

# River Raiders 3D — Guia do projeto

Jogo arcade 3D de voo e combate sobre rios. É um projeto **original**, inspirado
no clássico River Raid (Atari): os modelos 3D e os sons são gerados por código
deste próprio repositório.

![Raptor-X enfrentando inimigos no Red Canyon](docs/images/destaque.jpg)

## Por onde começar?

| Quero... | Vá para |
|---|---|
| Jogar | [Começo rápido](#1-começo-rápido) e [Como jogar](#2-como-jogar) |
| Ver o jogo | [Galeria de capturas](#galeria-de-capturas) |
| Entender o código | [Como o jogo funciona](#4-como-o-jogo-funciona-por-dentro) |
| Entender a arte | [Como a arte é feita](#5-como-a-arte-é-feita) |
| Mudar alguma coisa | [Sua primeira modificação](#7-sua-primeira-modificação) |
| Resolver um erro | [Problemas comuns](#10-problemas-comuns-e-limitações) |

## Índice

1. [Começo rápido](#1-começo-rápido)
2. [Como jogar](#2-como-jogar)
3. [Os cinco biomas](#3-os-cinco-biomas)
4. [Como o jogo funciona por dentro](#4-como-o-jogo-funciona-por-dentro)
5. [Como a arte é feita](#5-como-a-arte-é-feita)
6. [Áudio](#6-áudio)
7. [Sua primeira modificação](#7-sua-primeira-modificação)
8. [Testes e capturas de tela](#8-testes-e-capturas-de-tela)
9. [Estrutura do projeto](#9-estrutura-do-projeto)
10. [Problemas comuns e limitações](#10-problemas-comuns-e-limitações)
11. [Agentes e skills](#11-agentes-e-skills)
12. [Glossário](#12-glossário)
13. [Documentação de referência](#13-documentação-de-referência)

---

## 1. Começo rápido

### O que instalar

| Programa | Versão usada | Precisa para |
|---|---|---|
| [Godot](https://godotengine.org/download) | 4.5 | **Jogar** e editar o jogo |
| [Git](https://git-scm.com/downloads) | qualquer recente | Baixar o projeto |
| [Blender](https://www.blender.org/download/) | 5.3 | Só para regenerar os modelos 3D |
| Python | 3 | Só para regenerar o áudio |
| [FFmpeg](https://ffmpeg.org/download.html) | qualquer recente, com `libvorbis` | Só para regenerar o áudio |

> Nos comandos abaixo o executável se chama `godot4`. Na sua instalação ele pode
> se chamar `godot` ou ter outro nome: basta trocar.

### Três passos

```bash
# 1. Baixar o projeto
git clone https://github.com/Laboratorio-de-Computacao-Cientifica/game-river-raid-3d-blender-godot-mcp-qwen4.git
cd game-river-raid-3d-blender-godot-mcp-qwen4

# 2. Importar os assets (só na primeira vez ou quando modelos mudarem)
godot4 --headless --path . --import

# 3. Jogar
godot4 --path .
```

**Por que o passo 2?** O Godot converte modelos e sons para um formato interno,
guardado na pasta `.godot/`. Essa pasta não vai para o Git, então cada cópia do
projeto precisa criá-la.

Para abrir o **editor** em vez do jogo: `godot4 --path . -e` (e tecle `F5` para
jogar).

No Linux, os passos 2 e 3 também podem ser feitos com os scripts da raiz:

```bash
./start.sh   # inicia em segundo plano (importa os assets na primeira vez)
./stop.sh    # encerra o jogo iniciado pelo start.sh
```

O log fica em `.godot/game.log`. Se o Godot tiver outro nome:
`GODOT=/caminho/do/godot ./start.sh`.

## 2. Como jogar

Você pilota o caça **Raptor-X**. Avance pelo rio, abata inimigos, não deixe o
combustível acabar e derrote o chefe no fim da missão.

### Controles

| Ação | Teclado | Gamepad |
|---|---|---|
| Mover para os lados | `A` / `D` ou `←` / `→` | Analógico esquerdo |
| Acelerar / frear | `W` / `S` ou `↑` / `↓` | Analógico esquerdo (invertido, [veja](#10-problemas-comuns-e-limitações)) |
| Canhão | `Espaço` | `A` |
| Míssil | `Shift` | `RB` |
| Pausar | `Esc` | `Start` |

As teclas podem ser trocadas em **Configurações**, no menu principal ou na
pausa. Os menus também funcionam com setas e `Enter`, ou com o gamepad.

### O que aparece na tela

| Indicador | Significado |
|---|---|
| PONTOS (canto superior esquerdo) | Sua pontuação |
| Aviõezinhos abaixo dos pontos | Vidas restantes; a quantidade inicial depende da [dificuldade](#dificuldade) |
| COMBUSTÍVEL | Cai o tempo todo. Zerou, o motor desliga e a integridade cai |
| INTEGRIDADE | A "saúde" da aeronave. Zerou, perde uma vida |
| ENERGIA | Gasta pelo míssil; recarrega aos poucos |
| Trilha inferior | O avião marca quanto da missão já passou; o losango vermelho é o chefe |
| Bordas vermelhas | Você sofreu dano |

### Dificuldade

Escolha no menu principal, no botão **Dificuldade** (cada clique passa para o
próximo nível). A escolha fica salva e vale para as próximas missões.

| | Fácil | Normal | Difícil |
|---|---|---|---|
| Vidas | 5 | 3 | 2 |
| Dano que você sofre | 60% | 100% | 150% |
| Resistência dos inimigos e chefes | 70% | 100% | 135% |
| Quantidade de inimigos e ritmo de tiro | 70% | 100% | 135% |
| Consumo de combustível | 75% | 100% | 120% |

Recordes e classificação são os mesmos para os três níveis.

### Recursos e armas

| Item | Efeito |
|---|---|
| Barril de combustível | +35 de combustível |
| Célula de energia (azul) | +40 de energia |
| Canhão | Dano 12, disparo rápido, sem custo |
| Míssil | Dano 45, custa 25 de energia; projétil ciano com rastro e impacto ampliado |

Ao perder uma vida você volta com integridade cheia, pelo menos 25 de
combustível e 2,5 segundos de invulnerabilidade.

### Inimigos

| Inimigo | Vida | Pontos | Comportamento |
|---|---|---|---|
| Interceptor (vermelho) | 30 | 100 | Persegue e atira |
| Bomber (verde-oliva) | 80 | 250 | Lento, resistente, atira três de uma vez |
| Drone | 15 | 75 | Não atira: joga-se contra você |

A vida dos inimigos aumenta nas fases mais avançadas. Um tiro inimigo tira 12 de
integridade; uma colisão tira 25. Os valores desta seção são os da dificuldade
Normal. Os inimigos se aproximam da sua altura, então basta alinhar e atirar.

### Chefes

1. O núcleo começa protegido por um **escudo**.
2. Destrua as **quatro torres** (ou pilares) para o escudo cair.
3. Atire no **núcleo** exposto.

O Leviathan Core, das fases 4 e 5, ainda chama drones na segunda etapa. A barra
**Ameaça crítica** soma a resistência das torres e do núcleo.

### Progressão e classificação

Cada vitória libera mais uma missão. A nota depende da pontuação:

| Missão | B | A | S |
|---|---|---|---|
| 1 | 3.500 | 5.000 | 6.250 |
| 2 | 5.250 | 7.500 | 9.375 |
| 3 | 7.000 | 10.000 | 12.500 |
| 4 | 8.750 | 12.500 | 15.625 |
| 5 | 10.500 | 15.000 | 18.750 |

Abaixo de B a nota é C.

## 3. Os cinco biomas

| 1. Emerald River (floresta) | 2. Red Canyon (deserto) |
|---|---|
| ![Emerald River](docs/images/emerald-river.jpg) | ![Red Canyon](docs/images/red-canyon.jpg) |
| **3. Frozen Passage (gelo)** | **4. Industrial Frontier (indústria)** |
| ![Frozen Passage](docs/images/frozen-passage.jpg) | ![Industrial Frontier](docs/images/industrial-frontier.jpg) |
| **5. Neon Delta (futurista)** | **Chefes** |
| ![Neon Delta](docs/images/neon-delta.jpg) | Canyon Guardian: fases 1 a 3<br>Leviathan Core: fases 4 e 5 |

Cada bioma define céu, sol, neblina, cor da água, terreno, objetos, inimigos e
música em um único arquivo:
[`scripts/level/level_database.gd`](scripts/level/level_database.gd).

## Galeria de capturas

Imagens de 1280×720 geradas pelo próprio jogo em tela virtual (renderizador
OpenGL). Inimigos e posições foram preparados por script; nas três imagens de
chefe, o chefe foi aproximado da câmera para que o modelo apareça.

### Menu e seleção

| | |
|---|---|
| ![Menu principal](docs/images/gallery/01-menu-principal.jpg)<br>**1. Menu principal:** o Raptor-X sobrevoa o rio ao fundo. | ![Seleção de missão](docs/images/gallery/02-selecao-de-missao.jpg)<br>**2. Seleção de missão:** cada cartão mostra recorde e classificação; só a primeira começa liberada. |
| ![Configurações](docs/images/gallery/03-configuracoes.jpg)<br>**3. Configurações:** volumes, sensibilidade, qualidade gráfica e remapeamento de teclas. | |

### Voo e combate nos cinco biomas

| | |
|---|---|
| ![Início no Emerald River](docs/images/gallery/04-emerald-decolagem.jpg)<br>**4. Início da missão 1:** o HUD mostra pontos, vidas, combustível, integridade, energia e o objetivo. | ![Combate no Emerald River](docs/images/gallery/05-emerald-combate.jpg)<br>**5. Combate no Emerald River:** inimigos surgem perto de uma ponte, com boias no rio. |
| ![Torre e combustível no Emerald River](docs/images/gallery/06-emerald-torre-e-combustivel.jpg)<br>**6. Margens do Emerald River:** torre de vigia, cascata e um barril de combustível para recolher. | ![Voo no Red Canyon](docs/images/gallery/07-red-canyon-voo.jpg)<br>**7. Red Canyon:** paredões avermelhados, cactos e cascatas. |
| ![Combate no Red Canyon](docs/images/gallery/08-red-canyon-combate.jpg)<br>**8. Combate no Red Canyon:** inimigos sob fogo, com fumaça dos impactos. | ![Ponte no Frozen Passage](docs/images/gallery/09-frozen-passage-voo.jpg)<br>**9. Frozen Passage:** uma ponte metálica cruza o rio entre pinheiros nevados. |
| ![Míssil no Frozen Passage](docs/images/gallery/10-frozen-passage-missil.jpg)<br>**10. Míssil no gelo:** interceptor e bomber à frente; a energia caiu com o disparo. | ![Voo no Industrial Frontier](docs/images/gallery/11-industrial-voo.jpg)<br>**11. Industrial Frontier:** fábricas, antenas e postes de luz ao entardecer. |
| ![Combate no Industrial Frontier](docs/images/gallery/12-industrial-combate.jpg)<br>**12. Combate industrial:** inimigos no caminho e um barril de combustível à direita. | ![Voo no Neon Delta](docs/images/gallery/13-neon-delta-voo.jpg)<br>**13. Neon Delta:** cidade noturna com prédios iluminados e letreiros. |
| ![Combate no Neon Delta](docs/images/gallery/14-neon-delta-combate.jpg)<br>**14. Combate no Neon Delta:** explosões e fumaça contra o fundo neon. | |

### Chefes

| | |
|---|---|
| ![Canyon Guardian com escudo](docs/images/gallery/15-chefe-canyon-guardian.jpg)<br>**15. Canyon Guardian:** o escudo ainda protege o núcleo; a barra "Ameaça crítica" está cheia. | ![Núcleo exposto](docs/images/gallery/16-chefe-nucleo-exposto.jpg)<br>**16. Núcleo exposto:** com as torres destruídas, o escudo cai. |
| ![Leviathan Core](docs/images/gallery/17-chefe-leviathan-core.jpg)<br>**17. Leviathan Core:** o chefe final aguarda no Neon Delta. | |

### Pausa e resultados

| | |
|---|---|
| ![Menu de pausa](docs/images/gallery/18-pausa.jpg)<br>**18. Pausa:** continuar, reiniciar, configurar ou voltar ao menu. | ![Missão concluída](docs/images/gallery/19-vitoria.jpg)<br>**19. Missão concluída:** pontuação, tempo, abates, recursos e classificação (dados de exemplo). |
| ![Missão fracassada](docs/images/gallery/20-derrota.jpg)<br>**20. Missão fracassada:** resumo da tentativa (dados de exemplo). | |

## 4. Como o jogo funciona por dentro

### Três ideias do Godot

- **Nó (node):** a peça básica: uma malha, uma luz, um som.
- **Cena:** um conjunto de nós salvo para reutilizar (o avião, um inimigo).
- **Autoload:** um nó criado na abertura do jogo e acessível de qualquer lugar.

### Os cinco autoloads

| Autoload | Cuida de |
|---|---|
| `EventBus` | Avisos entre partes do jogo |
| `SaveManager` | Configurações, recordes e fases liberadas |
| `AudioManager` | Efeitos, música e volumes |
| `GameManager` | Estado da missão, pontos, vidas e troca de telas |
| `EffectsManager` | Explosões reaproveitadas |

### Avisos em vez de dependências

O avião não conhece o painel (HUD). Ele só **emite um sinal**, e quem se
interessar escuta:

```gdscript
# No avião (player_controller.gd)
EventBus.fuel_changed.emit(fuel)

# No painel (hud.gd)
EventBus.fuel_changed.connect(_on_fuel)
```

Assim dá para mudar o painel sem tocar no avião.

```mermaid
flowchart LR
    P["Raptor-X"] -->|"fuel_changed"| B["EventBus"]
    E["Inimigo"] -->|"enemy_killed"| B
    B --> H["HUD"]
```

### Fluxo das telas

```mermaid
stateDiagram-v2
    [*] --> Menu
    Menu --> Selecao: Seleção de Missão
    Menu --> Jogo: Novo Jogo ou Continuar
    Selecao --> Jogo: Decolar
    Jogo --> Pausa: Esc
    Pausa --> Jogo: Continuar
    Jogo --> Resultados: vitória ou derrota
    Resultados --> Jogo: jogar de novo
    Resultados --> Menu
```

### Um rio longo sem carregar tudo

O rio é dividido em **blocos (chunks) de 80 metros**. Só alguns existem de cada
vez: o que ficou para trás é reaproveitado lá na frente. É o que se chama de
*pool*.

```mermaid
flowchart LR
    T["Bloco que ficou para trás"] -->|"volta para o pool"| M["LevelManager"]
    M -->|"sorteia o conteúdo"| F["Bloco à frente"]
    F -->|"o jogador passa"| T
```

Cada bloco recebe um dos dois terrenos do bioma (alternados), água, árvores nas
margens, pontes, coletáveis e obstáculos. Perto do fim da missão, o diretor de
ondas para e o chefe aparece.

| Quer entender... | Leia |
|---|---|
| Voo, combustível e armas | [`scripts/player/player_controller.gd`](scripts/player/player_controller.gd) |
| Blocos do rio | [`scripts/level/chunk.gd`](scripts/level/chunk.gd) |
| Céu, luz e progressão da fase | [`scripts/level/level_manager.gd`](scripts/level/level_manager.gd) |
| Inimigos e ondas | [`scripts/enemies/`](scripts/enemies/) |
| Chefes | [`scripts/bosses/`](scripts/bosses/) |

## 5. Como a arte é feita

Nenhum modelo foi desenhado à mão: um script Python constrói tudo dentro do
Blender, sem abrir a janela (modo *headless*).

```mermaid
flowchart LR
    A["tools/build_assets.py"] -->|"Blender headless"| B["43 modelos .glb"]
    B -->|"Godot importa"| C["Cenas 3D"]
    C -->|"ArtKit aplica shaders"| D["Imagem final"]
```

```bash
blender --background --factory-startup --python tools/build_assets.py  # cerca de 2 minutos
godot4 --headless --path . --import
```

### De onde vem o realismo

| Técnica | Onde | O que faz |
|---|---|---|
| Cor por vértice | `build_assets.py` | Pinta camadas de rocha, areia e neve sem texturas |
| Shader de terreno | `terrain.gdshader` | Grão da rocha e margem molhada |
| Shader de água | `water.gdshader` | Ondulações, profundidade, espuma e reflexo do céu |
| Shader de cascata | `waterfall.gdshader` | Água descendo os penhascos |
| Shader de folhagem | `foliage.gdshader` | Vento e luz atravessando as folhas |
| Shader de céu | `sky.gdshader` | Degradê, nuvens, sol e estrelas |
| Ambiente | `level_manager.gd` | Sombras, neblina, brilho e partículas |

Os shaders ficam em [`assets/shaders/`](assets/shaders/).

### Regra dos eixos (importante!)

No Blender, o eixo **Z é a altura**; no Godot, é o **Y**. O exportador converte,
desde que o modelo seja montado assim:

| No script do Blender | Convenção |
|---|---|
| Altura | `+Z` |
| Comprimento do rio | `Y` |
| Nariz do avião do jogador | `+Y` |
| Frente de inimigos e chefes | `-Y` |

Trocar `Y` por `Z` deixa o terreno em pé, como uma parede no meio do rio. Isso
já aconteceu, e hoje um teste automático protege o corredor de voo.

Mais detalhes em [`MODELING_GUIDE.md`](MODELING_GUIDE.md) e
[`ART_ASSETS.md`](ART_ASSETS.md).

> **Sobre o MCP:** as ferramentas MCP do Blender não estavam disponíveis nas
> sessões de desenvolvimento registradas em [`handoff.md`](handoff.md); os
> modelos foram feitos com o Blender headless.

## 6. Áudio

Todo o som é sintetizado por [`tools/gen_audio.py`](tools/gen_audio.py), sem
amostras externas (Python padrão mais FFmpeg para compactar em OGG):

```bash
python3 tools/gen_audio.py                 # cerca de 40 segundos em 16 núcleos
godot4 --headless --path . --import
```

| Grupo | Quantidade | O que há |
|---|---|---|
| Efeitos (`sfx/`, WAV) | 18 | Armas, explosões, impactos, coletas, alarmes, interface, vitória, derrota e motor |
| Músicas (`music/`, OGG estéreo) | 7 | Menu, uma por bioma e chefe; cada uma com acordes, baixo, percussão e melodia próprios |
| Ambiências (`ambience/`, OGG estéreo) | 5 | Água e pássaros na floresta, vento no deserto e no gelo, máquinas na indústria, tráfego no neon |

No jogo, [`audio_manager.gd`](scripts/core/audio_manager.gd) faz a transição
suave entre músicas, sobe o tom do motor quando você acelera e passa tudo por
um limitador para evitar distorção. Há três canais de volume (geral, música e
efeitos) em **Configurações**; a ambiência segue o volume de efeitos.

## 7. Sua primeira modificação

Três experimentos, do mais fácil ao mais completo. Para desfazer, volte o valor
original.

### Nível 1: gastar menos combustível

Em [`level_database.gd`](scripts/level/level_database.gd), dentro de
`_emerald_river()`:

```gdscript
l.fuel_drain = 1.6   # troque por 0.8 e o combustível dura o dobro
```

Rode `godot4 --path .` e jogue a fase 1.

### Nível 2: mudar a cor da água

No mesmo lugar (os três números são vermelho, verde e azul, de 0 a 1):

```gdscript
l.water_shallow = Color(0.6, 0.1, 0.6)   # água roxa
```

### Nível 3: repintar o avião

Em [`build_assets.py`](tools/build_assets.py), no dicionário `C`:

```python
"orange": "#f2721c"   # troque por "#1c7ff2" (azul)
```

Depois gere os modelos, importe e jogue (comandos na
[seção 5](#5-como-a-arte-é-feita)). A mesma cor é usada em outros detalhes, como
os depósitos de combustível.

## 8. Testes e capturas de tela

```bash
godot4 --headless --path . --scene res://tests/test_runner.tscn
```

São 44 verificações (níveis, modelos, movimento, tiros, coletáveis, salvamento,
áudio, chefes, dificuldade e menus). O resultado esperado é `PASS: 44  FAIL: 0`.

> ⚠️ **Os testes gravam no seu arquivo de salvamento** e podem registrar um
> recorde fictício de 12.345 pontos na fase 1.

Para fotografar um bioma (`level` de 0 a 4):

```bash
godot4 --path . res://tools/capture_screenshots.tscn -- level=0 frames=150 tag=emerald
# a imagem vai para a pasta _capture/
```

## 9. Estrutura do projeto

```text
├── project.godot       # configuração do projeto e autoloads
├── assets/
│   ├── 3d/exported/    # modelos .glb (gerados)
│   ├── audio/          # efeitos, músicas e ambiências (gerados)
│   ├── ui/             # miniaturas da seleção de missão
│   └── shaders/        # efeitos visuais
├── scenes/             # cenas do Godot
├── scripts/            # código do jogo (GDScript)
│   ├── core/           # autoloads
│   ├── level/          # biomas e blocos do rio
│   ├── player/ enemies/ bosses/ combat/ collectibles/
│   └── gameplay/ main/ ui/ effects/
├── tests/              # testes automáticos
├── tools/              # geradores de arte e áudio, capturas
├── docs/               # memoriais, protocolos e imagens
├── images/             # referências visuais (o jogo não as usa)
├── blender/            # arquivo .blend de estudo (o gerador não o usa)
└── .github/            # agentes, skills e instruções do Copilot
```

## 10. Problemas comuns e limitações

| Sintoma | Explicação |
|---|---|
| `switching to OpenGL 3` no terminal | A placa ou o driver não oferece o Vulkan exigido. O jogo funciona, sem a sombra de contato (SSAO) |
| Aviso de `SSAO can only be enabled...` | Consequência do item acima; pode ignorar |
| Erros com `leaked` ao fechar | Mensagens de limpeza no encerramento |
| Jogo abre com modelos faltando | Faça a importação (passo 2 do [começo rápido](#1-começo-rápido)) |
| Jogo lento | Em Configurações, escolha a qualidade **Baixa** (desliga sombras e brilho) |

**Limitações conhecidas:**

- As rochas e boias do rio ficam abaixo da altura de voo: hoje são só cenário.
- No gamepad, o analógico acelera para baixo e freia para cima.
- Desempenho medido só em um computador (AMD Radeon integrada, 1280×720,
  OpenGL): 51 a 59 FPS em cenas de combate. Falta um balanceamento com jogadores.

## 11. Agentes e skills

O repositório também é um experimento de **desenvolvimento com agentes de IA**:

- **Agentes** ([catálogo](.github/agents/AGENT_CATALOG.md)): 12 especialistas,
  como Producer, Game Designer, Gameplay Programmer, Art Director, Blender
  Technical Artist e QA.
- **Skills** ([catálogo](.github/skills/SKILLS_CATALOG.md)): guias de
  procedimento que o agente carrega conforme a tarefa (design, Godot, arte,
  áudio, testes, documentação).

O **Producer** escolhe o menor time capaz de resolver o pedido, define os
critérios de aceite e junta os resultados.

## 12. Glossário

| Termo | Significado |
|---|---|
| Asset | Qualquer arquivo de arte ou som usado no jogo |
| Bioma | Tipo de ambiente de uma fase |
| Chunk | Bloco de cenário carregado de cada vez |
| GDScript | A linguagem de programação do Godot |
| GLB (glTF) | Formato de modelo 3D usado entre Blender e Godot |
| Headless | Programa rodando sem janela, pela linha de comando |
| Low-poly | Modelo com poucos polígonos e faces visíveis |
| Pool | Objetos reaproveitados em vez de criados de novo |
| Seed | Número que faz um sorteio se repetir do mesmo jeito |
| Shader | Pequeno programa que roda na placa de vídeo e define a aparência |
| Sinal | Aviso que um nó emite e outros escutam |

## 13. Documentação de referência

| Documento | Conteúdo |
|---|---|
| [`docs/memorial-game.md`](docs/memorial-game.md) | Memorial de design (o pedido original) |
| [`handoff.md`](handoff.md) | Estado atual, pendências e decisões |
| [`CHANGELOG.md`](CHANGELOG.md) | Histórico de alterações |
| [`MODELING_GUIDE.md`](MODELING_GUIDE.md) | Padrões de modelagem |
| [`ART_ASSETS.md`](ART_ASSETS.md) | Inventário de modelos e áudio |
| [`docs/QUALITY_STANDARDS.md`](docs/QUALITY_STANDARDS.md) | Critérios de qualidade |

## Agradecimentos

Ao Centro de Supercomputação para Inovação Industrial do SENAI CIMATEC, pela
infraestrutura de computação de alto desempenho.

## Licença

MIT License — Copyright 2026 William da Silva Vianna.
