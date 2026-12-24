# RIVER RAIDERS 3D
## Memorial Técnico, Conceitual e Planejamento de Desenvolvimento de um Jogo 3D inspirado em River Raid (Atari)

**Versão:** 1.0  
**Status:** Planejamento e especificação inicial  
**Engine:** Godot 4.x  
**Modelagem 3D:** Blender  
**Integração de modelagem:** Blender MCP  
**Linguagem principal:** GDScript  
**Plataformas prioritárias:** Linux e Windows  
**Estilo visual:** 3D Low-Poly Premium / Stylized Realistic  
**Gênero:** Arcade, ação, aventura e exploração aérea.

---

# 1. VISÃO GERAL DO PROJETO

## 1.1. Apresentação

O projeto River Raiders 3D tem como objetivo desenvolver um jogo eletrônico completo, inspirado na mecânica clássica do jogo River Raid, originalmente lançado para Atari 2600.

A proposta consiste em reinterpretar a experiência original em uma produção tridimensional contemporânea, preservando elementos fundamentais da jogabilidade clássica, como:

- Navegação aérea sobre rios e cânions.
- Deslocamento contínuo pelo cenário.
- Desvio de obstáculos.
- Destruição de alvos inimigos.
- Gerenciamento de combustível ou energia.
- Coleta de recursos.
- Sistema de pontuação.
- Progressão por diferentes regiões e níveis de dificuldade.

Entretanto, o projeto não deve se limitar à reprodução visual do jogo original.

A intenção é construir uma experiência moderna, visualmente rica e tecnicamente elaborada, com cenários tridimensionais, aeronaves detalhadas, vegetação, água animada, iluminação dinâmica, efeitos de partículas, animações e ambientação sonora.

O jogo deverá possuir identidade visual própria, com personagens, aeronaves, cenários, modelos, texturas, efeitos e interface originais.

A referência ao River Raid deverá ocorrer principalmente no conceito de jogabilidade e na inspiração histórica, evitando reproduzir diretamente seus elementos artísticos protegidos.

## 1.2. Objetivos gerais

1. Desenvolver um jogo completo utilizando Godot 4.x.
2. Implementar cenários tridimensionais com profundidade e ambientação.
3. Utilizar Blender para modelagem e produção dos ativos 3D.
4. Integrar Blender e os agentes de desenvolvimento através de MCP.
5. Criar diferentes biomas e ambientes de exploração.
6. Implementar mecânicas de combate e sobrevivência.
7. Desenvolver interface gráfica profissional.
8. Implementar efeitos visuais e sonoros.
9. Criar sistema de progressão e salvamento.
10. Produzir documentação técnica e artística.
11. Garantir que todos os elementos gráficos sejam finalizados e integrados.
12. Disponibilizar versões executáveis para Linux e Windows.

## 1.3. Filosofia de desenvolvimento

O projeto deverá seguir três princípios:

**Jogabilidade clássica:** controles simples, resposta rápida e progressão de dificuldade.

**Visual contemporâneo:** cenários 3D detalhados, cores vibrantes, iluminação sofisticada e animações.

**Produção profissional:** organização de código, separação de responsabilidades, documentação, testes e controle de qualidade.

---

# 2. DIRETRIZES ARTÍSTICAS E IDENTIDADE VISUAL

## 2.1. Conceito visual

O estilo escolhido será uma combinação de:

- Low-poly de alta qualidade.
- Stylized 3D.
- Cores vibrantes.
- Materiais PBR.
- Iluminação global.
- Sombras suaves.
- Efeitos atmosféricos.
- Elementos ambientais animados.

O estilo low-poly não deverá ser interpretado como uma modelagem simplificada ou rudimentar.

A proposta é utilizar modelos geometricamente otimizados, mas com acabamento visual elaborado, silhuetas reconhecíveis, materiais diferenciados e detalhes suficientes para transmitir qualidade.

A referência estética deve aproximar-se de jogos modernos com identidade artística própria, utilizando cenários amplos e visualmente expressivos.

## 2.2. Paleta de cores

A identidade cromática deverá variar conforme o bioma.

| Elemento | Paleta sugerida |
|---|---|
| Florestas | Verde-esmeralda, verde-limão e verde-escuro |
| Água | Azul-turquesa, azul-profundo e ciano |
| Cânions | Laranja, ocre, vermelho e marrom |
| Regiões congeladas | Azul-gelo, branco e azul-escuro |
| Regiões tecnológicas | Ciano, violeta, azul e magenta |
| Aeronave do jogador | Laranja, branco e grafite |
| Interface | Grafite, branco e ciano |

## 2.3. Referências artísticas para o projeto

As seguintes referências deverão orientar a criação dos ativos, sem constituírem modelos para reprodução literal.

### Referência A — Cenários naturais

Pesquisar referências visuais de:

- Low-poly nature environments.
- Stylized tropical jungle.
- Stylized river canyon.
- 3D arcade environments.
- Low-poly waterfalls.
- Stylized mountain landscapes.

Objetivo: criar cenários com profundidade, vegetação, rios, montanhas e formações rochosas.

### Referência B — Aeronaves

Pesquisar referências de:

- Stylized military aircraft.
- Low-poly futuristic fighter aircraft.
- 3D arcade aircraft.
- Sci-fi aircraft concept art.
- Aircraft orthographic modeling reference.

Objetivo: desenvolver uma aeronave original, com identidade visual marcante, geometria bem definida e detalhes de acabamento.

### Referência C — Água

Pesquisar referências de:

- Stylized animated water shader.
- Real-time river simulation.
- Low-poly river environment.
- Waterfall 3D environment.
- Stylized ocean and river materials.

Objetivo: desenvolver água com movimentação, transparência parcial, reflexos e variação cromática.

### Referência D — Interface

Pesquisar referências de:

- Modern arcade game HUD.
- Sci-fi aircraft cockpit interface.
- Minimalist game menu.
- Arcade mission selection screen.
- Stylized game score interface.

Objetivo: criar uma interface original, moderna e integrada à identidade do jogo.

---

# 3. REFERÊNCIAS PARA PRODUÇÃO DE MODELOS 3D

Esta seção deverá orientar os agentes responsáveis pela utilização do Blender MCP.

As imagens de referência deverão ser reunidas em uma biblioteca própria do projeto.

Cada modelo importante deverá possuir, sempre que possível:

- Vista frontal.
- Vista lateral.
- Vista superior.
- Vista traseira.
- Perspectiva isométrica.
- Detalhes de materiais.
- Referências de escala.

## 3.1. Aeronave principal

**Nome provisório:** Raptor-X

Descrição:

A aeronave será o principal elemento visual do jogo.

Deverá apresentar aparência futurista, esportiva e tecnológica, com design inspirado em aeronaves de combate, mas sem reproduzir um modelo real específico.

Características:

- Fuselagem aerodinâmica.
- Asas laterais.
- Cabine de pilotagem.
- Canopy translúcido.
- Turbinas traseiras.
- Entradas de ar.
- Iluminação de navegação.
- Detalhes metálicos.
- Elementos gráficos e identificação visual.
- Sistema visual de propulsão.

A aeronave deverá possuir materiais distintos para:

1. Fuselagem.
2. Canopy.
3. Asas.
4. Turbinas.
5. Componentes metálicos.
6. Luzes.
7. Elementos emissivos.

**Entregáveis Blender:**

- `raptor_x.blend`
- `raptor_x.glb`
- Texturas e materiais necessários.
- Modelo com origem e escala padronizadas.
- Versão otimizada para o jogo.

O modelo deverá ter geometria suficientemente detalhada para ser reconhecido visualmente durante a movimentação da câmera.

## 3.2. Aeronaves inimigas

Criar pelo menos três classes de aeronaves inimigas:

**Interceptor**

- Pequeno.
- Rápido.
- Alta mobilidade.

**Bomber**

- Maior.
- Movimentação mais lenta.
- Capacidade ofensiva elevada.

**Drone**

- Pequeno e futurista.
- Movimentação variável.
- Comportamento de perseguição.

Cada classe deverá possuir modelo, materiais, animações e comportamento próprios.

## 3.3. Elementos ambientais

Criar uma biblioteca de modelos reutilizáveis:

| Categoria | Modelos |
|---|---|
| Vegetação | Árvores, arbustos, palmeiras e plantas |
| Rochas | Pedras, paredões e formações geológicas |
| Água | Rios, cachoeiras e corredeiras |
| Construções | Pontes, bases, torres e instalações |
| Objetos | Boias, plataformas e estruturas |
| Efeitos | Explosões, fumaça e partículas |
| Tecnologia | Torres de comunicação, radares e antenas |

## 3.4. Biblioteca de ativos

Todos os ativos deverão ser organizados por categorias.

```text
assets/
├── 3d/
│   ├── aircraft/
│   │   ├── player/
│   │   ├── enemies/
│   │   └── props/
│   ├── environment/
│   │   ├── vegetation/
│   │   ├── rocks/
│   │   ├── water/
│   │   ├── buildings/
│   │   └── terrain/
│   ├── effects/
│   └── collectibles/
├── materials/
├── textures/
├── shaders/
├── animations/
└── references/
    ├── aircraft/
    ├── environments/
    ├── water/
    ├── interface/
    └── lighting/
```

---

# 4. MODELAGEM 3D COM BLENDER E INTEGRAÇÃO MCP

## 4.1. Objetivo da integração

O Blender deverá funcionar como ferramenta de produção de conteúdo tridimensional integrada ao fluxo de desenvolvimento agêntico.

Os agentes poderão utilizar o MCP disponibilizado pelo ambiente para executar tarefas de modelagem, organização, edição e exportação de modelos.

A disponibilidade efetiva das operações dependerá das ferramentas expostas pelo servidor MCP instalado.

O projeto deverá identificar inicialmente quais operações estão disponíveis, sem presumir funcionalidades que não tenham sido verificadas.

## 4.2. Responsabilidades do Blender

O Blender será utilizado para:

1. Criar modelos tridimensionais.
2. Editar geometria.
3. Criar materiais.
4. Aplicar texturas.
5. Criar UV Mapping.
6. Desenvolver animações.
7. Criar sistemas de partículas quando apropriado.
8. Construir cenários modulares.
9. Criar iluminação para renderização de referências.
10. Exportar modelos para Godot.
11. Produzir imagens de referência.
12. Gerar thumbnails dos ativos.
13. Criar variações dos modelos.
14. Organizar coleções e cenas.

## 4.3. Pipeline de produção

O fluxo esperado será:

```mermaid
flowchart TD
    A[Especificação do ativo] --> B[Agente de modelagem]
    B --> C[Blender MCP]
    C --> D[Criação da geometria]
    D --> E[Materiais e texturas]
    E --> F[UV Mapping]
    F --> G[Animações]
    G --> H[Validação do modelo]
    H --> I[Exportação GLB]
    I --> J[Importação Godot]
    J --> K[Teste visual]
    K --> L{Aprovado?}
    L -->|Não| C
    L -->|Sim| M[Integração ao jogo]
```

## 4.4. Regras de modelagem

Todos os modelos deverão seguir padrões consistentes:

- Aplicar transformações quando necessário.
- Utilizar nomenclatura padronizada.
- Manter escalas coerentes.
- Configurar corretamente a origem dos objetos.
- Evitar geometria desnecessária.
- Controlar a quantidade de polígonos.
- Utilizar materiais reutilizáveis.
- Separar componentes animáveis.
- Evitar texturas excessivamente grandes.
- Verificar normais e faces.
- Verificar transparências.
- Testar a importação no Godot.

## 4.5. Formato de exportação

O formato prioritário será glTF 2.0 Binary (`.glb`).

Arquivos `.blend` deverão ser preservados como fontes editáveis.

Os modelos finais deverão ser organizados em:

```text
assets/3d/
├── source/
│   └── *.blend
└── exported/
    └── *.glb
```

O agente deverá preservar os arquivos-fonte e nunca sobrescrever modelos aprovados sem autorização ou controle de versão.

## 4.6. Validação dos modelos

Antes da integração ao Godot, verificar:

- Integridade geométrica.
- Escala.
- Orientação.
- Materiais.
- Texturas.
- Normais.
- Animações.
- Quantidade de polígonos.
- Desempenho.
- Compatibilidade com glTF.

Cada modelo deverá ter uma ficha técnica documentando suas características.

---

# 5. CONCEPÇÃO DA JOGABILIDADE

## 5.1. Perspectiva

O jogo deverá utilizar uma câmera tridimensional com perspectiva superior inclinada.

A aeronave será apresentada em primeiro plano, enquanto o cenário se deslocará continuamente, proporcionando a sensação de voo em direção ao horizonte.

A movimentação do jogador deverá ocorrer principalmente no eixo horizontal, com possibilidade de pequenos ajustes verticais quando a fase exigir.

O eixo de profundidade deverá ser utilizado para produzir a sensação de deslocamento e progressão.

A câmera deverá acompanhar o jogador de maneira suave.

## 5.2. Controles

| Ação | Teclado | Gamepad |
|---|---|---|
| Mover esquerda | A / ← | Analógico esquerdo |
| Mover direita | D / → | Analógico esquerdo |
| Mover para frente | W / ↑ | Analógico esquerdo |
| Mover para trás | S / ↓ | Analógico esquerdo |
| Disparar | Espaço | Botão principal |
| Arma especial | Shift | Botão secundário |
| Pausar | Esc | Start |

Os controles deverão ser configuráveis.

## 5.3. Mecânicas fundamentais

O jogador deverá:

- Controlar a aeronave.
- Desviar de obstáculos.
- Destruir alvos.
- Coletar recursos.
- Gerenciar combustível.
- Gerenciar integridade da aeronave.
- Evitar colisões.
- Completar objetivos.
- Alcançar pontos de extração.

## 5.4. Combustível

O combustível deverá funcionar como uma mecânica estratégica.

Sua quantidade será apresentada por uma barra visual no HUD.

O jogador poderá encontrar postos de abastecimento distribuídos pelo cenário.

O combustível deverá diminuir progressivamente durante o voo.

A velocidade de consumo poderá aumentar em determinadas condições, como utilização de propulsão especial.

O esgotamento do combustível deverá provocar uma condição de falha ou encerramento da missão, com possibilidade de resgate ou tolerância configurável em determinadas fases.

## 5.5. Sistema de combate

O sistema deverá incluir:

- Disparo principal.
- Munição ou energia.
- Arma especial.
- Projéteis com animações.
- Impactos.
- Explosões.
- Danos nos inimigos.
- Destruição de estruturas.
- Indicadores de acerto.

Os disparos deverão apresentar efeitos visuais e sonoros.

## 5.6. Sistema de pontuação

A pontuação deverá considerar:

- Inimigos destruídos.
- Estruturas destruídas.
- Recursos coletados.
- Combustível restante.
- Integridade restante.
- Tempo de conclusão.
- Objetivos especiais.

O sistema deverá apresentar resultados ao término de cada missão.

---

# 6. ESTRUTURA DAS FASES

O jogo deverá possuir inicialmente cinco fases principais, com possibilidade de expansão.

Cada fase deverá apresentar características visuais, ambientais e mecânicas próprias.

## FASE 1 — EMERALD RIVER

**Bioma:** Floresta tropical.

**Objetivo:** Introduzir o jogador às mecânicas básicas.

Características ambientais:

- Rio tropical.
- Vegetação densa.
- Palmeiras.
- Árvores de grande porte.
- Cachoeiras.
- Montanhas.
- Pontes.
- Pequenas instalações inimigas.

Elementos de jogabilidade:

- Obstáculos naturais.
- Primeiros inimigos.
- Coleta de combustível.
- Alvos terrestres.
- Tutorial integrado.

Objetivo final:

Alcançar uma instalação de comunicação localizada no final do percurso.

**Referência visual:**

Criar um ambiente tropical com água azul-turquesa, vegetação exuberante, montanhas e iluminação diurna.

## FASE 2 — RED CANYON

**Bioma:** Cânion desértico.

Características ambientais:

- Paredões rochosos.
- Formações geológicas.
- Areia.
- Pequenos cursos d'água.
- Pontes metálicas.
- Instalações militares.
- Túneis e passagens estreitas.

Elementos de jogabilidade:

- Obstáculos mais próximos.
- Inimigos mais rápidos.
- Torres de defesa.
- Rotas alternativas.
- Combate mais intenso.

Objetivo final:

Destruir uma base inimiga instalada no interior do cânion.

**Referência visual:**

Cânions com paredes laranja e vermelhas, sombras pronunciadas e iluminação solar intensa.

## FASE 3 — FROZEN PASSAGE

**Bioma:** Região montanhosa congelada.

Características ambientais:

- Montanhas nevadas.
- Rios congelados.
- Lagos.
- Icebergs.
- Cavernas.
- Geleiras.
- Neblina.

Elementos de jogabilidade:

- Áreas com visibilidade reduzida.
- Obstáculos de gelo.
- Correntes de vento.
- Mudanças na velocidade.
- Inimigos especializados.

Objetivo final:

Desativar uma estação de controle instalada em uma região montanhosa.

**Referência visual:**

Ambiente predominantemente branco e azul, com iluminação fria, reflexos no gelo e efeitos atmosféricos.

## FASE 4 — INDUSTRIAL FRONTIER

**Bioma:** Complexo industrial.

Características ambientais:

- Instalações tecnológicas.
- Torres.
- Pontes metálicas.
- Tubulações.
- Fábricas.
- Plataformas.
- Sistemas de iluminação.

Elementos de jogabilidade:

- Drones.
- Defesas automáticas.
- Obstáculos móveis.
- Portões.
- Sistemas de energia.
- Áreas de combate intenso.

Objetivo final:

Destruir o reator central de uma instalação inimiga.

**Referência visual:**

Ambiente tecnológico com iluminação industrial, fumaça, estruturas metálicas e elementos luminosos.

## FASE 5 — NEON DELTA

**Bioma:** Região futurista.

Características ambientais:

- Rios artificiais.
- Cidades tecnológicas.
- Plataformas flutuantes.
- Estruturas futuristas.
- Torres de comunicação.
- Sistemas de defesa.
- Iluminação neon.

Elementos de jogabilidade:

- Inimigos avançados.
- Chefes de fase.
- Obstáculos móveis.
- Sistemas de defesa inteligentes.
- Maior velocidade.
- Combate avançado.

Objetivo final:

Destruir a central de comando inimiga e concluir a campanha.

**Referência visual:**

Cenário futurista com predominância de azul, violeta e ciano, reflexos na água e iluminação volumétrica.

---

# 7. CHEFES DE FASE

O jogo deverá possuir pelo menos dois confrontos especiais.

## 7.1. Chefe da fase 2 — Canyon Guardian

Uma grande plataforma militar equipada com sistemas defensivos.

Características:

- Estrutura tridimensional.
- Torres automáticas.
- Núcleos vulneráveis.
- Sistema de danos progressivos.
- Explosão final.

## 7.2. Chefe da fase 5 — Leviathan Core

Uma grande estrutura tecnológica instalada sobre o rio.

Características:

- Modelo 3D exclusivo.
- Múltiplas partes destrutíveis.
- Sistemas de defesa.
- Ataques sequenciais.
- Animações de destruição.
- Sequência cinematográfica de encerramento.

Os chefes deverão possuir comportamento próprio, com estados de ataque, defesa, vulnerabilidade e destruição.

---

# 8. AMBIENTAÇÃO E ELEMENTOS GRÁFICOS

## 8.1. Água

A água é um dos elementos visuais mais importantes do projeto.

Deverá possuir:

- Movimento contínuo.
- Variação de tonalidade.
- Ondulações.
- Reflexos.
- Transparência parcial.
- Espuma em regiões específicas.
- Animações nas cachoeiras.
- Interação visual com projéteis e explosões quando pertinente.

A implementação poderá utilizar shaders personalizados no Godot.

## 8.2. Vegetação

A vegetação deverá possuir diversidade geométrica.

Não utilizar apenas cópias idênticas de uma árvore.

Criar variações de:

- Altura.
- Formato.
- Cor.
- Densidade.
- Inclinação.
- Distribuição.

Implementar instanciamento para melhorar o desempenho.

## 8.3. Rochas e terrenos

Os terrenos deverão apresentar:

- Variação geométrica.
- Diferentes materiais.
- Texturas coerentes.
- Desníveis.
- Erosão estilizada.
- Sombras.
- Transições entre biomas.

## 8.4. Efeitos visuais

Criar biblioteca de efeitos:

- Explosões pequenas.
- Explosões grandes.
- Fumaça.
- Faíscas.
- Fogo.
- Rastro de projéteis.
- Propulsão da aeronave.
- Impacto na água.
- Destruição de estruturas.
- Efeitos de energia.
- Efeitos de coleta.

Os efeitos deverão utilizar sistemas de partículas do Godot sempre que apropriado.

## 8.5. Iluminação

A iluminação deverá ser utilizada para valorizar a composição dos cenários.

Implementar:

- Luz direcional.
- Luzes pontuais.
- Luzes emissivas.
- Sombras.
- Ambient Occlusion.
- Iluminação global quando viável.
- Fog.
- Variação atmosférica.

As configurações deverão equilibrar qualidade visual e desempenho.

---

# 9. INTERFACE GRÁFICA — UI/UX

A interface deverá possuir identidade própria, evitando aparência de protótipo.

## 9.1. Menu principal

Elementos:

- Logotipo do jogo.
- Fundo animado.
- Aeronave em movimento.
- Efeitos de iluminação.
- Botão New Game.
- Botão Continue.
- Botão Mission Select.
- Botão Settings.
- Botão Credits.
- Botão Exit.

O menu deverá possuir animações de transição e efeitos sonoros.

## 9.2. HUD durante o gameplay

Informações obrigatórias:

- Pontuação.
- Combustível.
- Integridade.
- Energia.
- Arma selecionada.
- Quantidade de vidas.
- Progresso da missão.
- Objetivo atual.

O HUD deverá ser legível, discreto e integrado à estética futurista.

## 9.3. Tela de pausa

Deverá apresentar:

- Resume.
- Restart Mission.
- Settings.
- Return to Main Menu.

## 9.4. Tela de conclusão

Apresentar:

- Nome da missão.
- Pontuação.
- Tempo.
- Inimigos destruídos.
- Recursos coletados.
- Bônus.
- Classificação.
- Próxima missão.

## 9.5. Configurações

Implementar:

- Volume geral.
- Música.
- Efeitos sonoros.
- Resolução.
- Modo de tela.
- Qualidade gráfica.
- Sensibilidade dos controles.
- Remapeamento de teclas.

As preferências deverão ser persistidas.

---

# 10. SISTEMA DE ÁUDIO

O projeto deverá possuir identidade sonora.

## 10.1. Música

Produzir ou utilizar trilhas com licenciamento adequado:

- Música do menu.
- Música da floresta.
- Música do deserto.
- Música da região congelada.
- Música industrial.
- Música futurista.
- Música de chefes.
- Música de vitória.
- Música de derrota.

## 10.2. Efeitos sonoros

Criar sons específicos para:

- Motor.
- Propulsão.
- Disparos.
- Explosões.
- Colisões.
- Coleta de combustível.
- Coleta de energia.
- Destruição de inimigos.
- Alertas.
- Interface.
- Mudanças de fase.

## 10.3. Áudio ambiental

Cada bioma deverá possuir sons ambientais próprios.

Exemplos:

- Floresta: pássaros, vento e água.
- Deserto: vento e ruídos ambientais.
- Região congelada: vento forte e gelo.
- Complexo industrial: máquinas e estruturas.
- Região futurista: sons eletrônicos e ambientes tecnológicos.

O sistema deverá utilizar buses independentes para música, efeitos e ambiente.

---

# 11. ARQUITETURA TÉCNICA DO GODOT

## 11.1. Tecnologias

| Tecnologia | Utilização |
|---|---|
| Godot 4.x | Engine principal |
| GDScript | Programação |
| Blender | Modelagem 3D |
| Blender MCP | Integração agêntica |
| GLB/glTF | Intercâmbio de modelos |
| Godot Shader Language | Efeitos visuais |
| GPUParticles3D | Partículas |
| AnimationPlayer | Animações |
| AudioStreamPlayer | Áudio |
| Git | Versionamento |

## 11.2. Organização do projeto

```text
river-raiders-3d/
│
├── project.godot
├── README.md
├── handoff.md
├── CHANGELOG.md
├── LICENSE
├── .gitignore
│
├── assets/
│   ├── 3d/
│   ├── textures/
│   ├── materials/
│   ├── shaders/
│   ├── audio/
│   ├── fonts/
│   └── references/
│
├── scenes/
│   ├── main/
│   ├── menus/
│   ├── gameplay/
│   ├── player/
│   ├── enemies/
│   ├── bosses/
│   ├── environment/
│   ├── collectibles/
│   ├── effects/
│   └── ui/
│
├── scripts/
│   ├── core/
│   ├── managers/
│   ├── player/
│   ├── enemies/
│   ├── bosses/
│   ├── gameplay/
│   ├── environment/
│   ├── ui/
│   └── utilities/
│
├── resources/
│   ├── weapons/
│   ├── enemies/
│   ├── levels/
│   └── configuration/
│
├── tests/
│
├── docs/
│   ├── architecture/
│   ├── art_direction/
│   ├── modeling/
│   ├── gameplay/
│   └── testing/
│
└── exports/
    ├── linux/
    └── windows/
```

## 11.3. Gerenciadores principais

Criar os seguintes sistemas:

**GameManager**
- Controle do estado geral.
- Inicialização.
- Transição entre cenas.
- Controle da campanha.

**PlayerManager**
- Estado do jogador.
- Integridade.
- Energia.
- Combustível.
- Vidas.

**EnemyManager**
- Instanciação.
- Controle de inimigos.
- Dificuldade.

**LevelManager**
- Carregamento de fases.
- Progressão.
- Objetivos.
- Eventos ambientais.

**AudioManager**
- Música.
- Efeitos.
- Ambientes.

**UIManager**
- Menus.
- HUD.
- Mensagens.
- Transições.

**SaveManager**
- Salvamento.
- Carregamento.
- Recordes.
- Configurações.

**EffectsManager**
- Explosões.
- Partículas.
- Efeitos reutilizáveis.

Os sistemas deverão possuir responsabilidades bem definidas, evitando dependências desnecessárias.

---

# 12. SISTEMA DE CÂMERA E CENÁRIO

A câmera deverá utilizar perspectiva 3D, com posicionamento que permita visualizar a aeronave, o rio e os obstáculos à frente.

Características:

- Acompanhamento suave.
- Pequena inclinação.
- Ajuste dinâmico de distância.
- Efeito de vibração em explosões.
- Transições cinematográficas.
- Ajuste de campo de visão.
- Profundidade visual.

O cenário deverá ser construído de forma modular.

Os módulos deverão ser gerados ou posicionados progressivamente, permitindo que o jogo apresente percursos extensos sem exigir que todo o cenário esteja carregado simultaneamente.

Implementar:

- Geração de segmentos.
- Reutilização de módulos.
- Descarte de segmentos distantes.
- Instanciamento de vegetação.
- Distribuição de obstáculos.
- Posicionamento de inimigos.
- Pontos de coleta.

A geração procedural deverá respeitar regras de jogabilidade, evitando obstáculos impossíveis ou trajetórias sem combustível suficiente.

---

# 13. INTELIGÊNCIA ARTIFICIAL DOS INIMIGOS

Os inimigos deverão possuir comportamentos diferenciados.

## 13.1. Interceptor

- Persegue o jogador.
- Realiza movimentos laterais.
- Dispara em intervalos.
- Tenta evitar colisões.

## 13.2. Bomber

- Mantém uma rota.
- Executa ataques.
- Apresenta maior resistência.
- Possui movimentação previsível.

## 13.3. Drone

- Patrulha regiões.
- Identifica o jogador.
- Realiza movimentos evasivos.
- Pode aparecer em grupos.

## 13.4. Sistema de dificuldade

A dificuldade deverá aumentar gradativamente.

Considerar:

- Quantidade de inimigos.
- Velocidade.
- Frequência de ataques.
- Resistência.
- Quantidade de obstáculos.
- Disponibilidade de recursos.

A dificuldade deverá ser configurável.

---

# 14. PROGRESSÃO E RECOMPENSAS

O jogador deverá receber recompensas pela conclusão das missões.

Implementar:

- Pontuação acumulada.
- Recordes.
- Medalhas.
- Classificação por missão.
- Desbloqueio de fases.
- Desbloqueio de aeronaves.
- Personalização visual.

A personalização poderá incluir:

- Pinturas.
- Cores.
- Decalques.
- Efeitos de propulsão.
- Elementos cosméticos.

As melhorias não deverão comprometer o equilíbrio da jogabilidade.

---

# 15. QUALIDADE GRÁFICA E OTIMIZAÇÃO

O projeto deverá buscar qualidade visual elevada sem comprometer a fluidez.

## 15.1. Diretrizes

- Utilizar LOD quando apropriado.
- Utilizar instanciamento.
- Evitar excesso de materiais.
- Controlar resolução das texturas.
- Otimizar sombras.
- Controlar quantidade de luzes dinâmicas.
- Utilizar shaders eficientes.
- Reutilizar efeitos.
- Evitar criação excessiva de objetos em tempo de execução.
- Utilizar pooling para projéteis e efeitos frequentes.

## 15.2. Meta de desempenho

Objetivo inicial:

- 60 FPS em computadores compatíveis.
- Resolução de referência de 1920 × 1080.
- Carregamento eficiente das fases.
- Ausência de travamentos perceptíveis.
- Transições suaves.

O desempenho deverá ser medido em equipamentos reais e não apenas estimado.

Criar configurações gráficas:

- Low.
- Medium.
- High.
- Ultra.

---

# 16. ESTRATÉGIA DE DESENVOLVIMENTO AGÊNTICO

O desenvolvimento deverá utilizar agentes especializados, com responsabilidades separadas.

## 16.1. Agente Orquestrador

Responsabilidades:

- Coordenar as etapas.
- Distribuir tarefas.
- Controlar dependências.
- Validar entregáveis.
- Atualizar documentação.
- Registrar pendências.

Não deverá implementar grandes funcionalidades sem antes estabelecer a sequência de execução.

## 16.2. Agente Godot

Responsabilidades:

- Implementar scripts.
- Criar cenas.
- Configurar nós.
- Implementar mecânicas.
- Integrar ativos.
- Criar interface.
- Implementar shaders.
- Realizar testes.

## 16.3. Agente Blender

Responsabilidades:

- Criar modelos.
- Editar geometria.
- Criar materiais.
- Criar texturas.
- Desenvolver animações.
- Exportar ativos.
- Validar modelos.

Deverá utilizar o Blender MCP disponível no ambiente.

## 16.4. Agente Art Director

Responsabilidades:

- Definir identidade visual.
- Avaliar coerência estética.
- Revisar paleta de cores.
- Validar modelos.
- Avaliar iluminação.
- Avaliar cenários.
- Garantir consistência visual.

## 16.5. Agente QA

Responsabilidades:

- Testar jogabilidade.
- Identificar bugs.
- Testar controles.
- Verificar colisões.
- Avaliar desempenho.
- Verificar integração dos ativos.
- Produzir relatórios.

## 16.6. Agente Documentação

Responsabilidades:

- Atualizar README.
- Atualizar handoff.md.
- Registrar arquitetura.
- Documentar modelos.
- Documentar cenas.
- Registrar decisões técnicas.
- Manter changelog.

---

# 17. METODOLOGIA DE IMPLEMENTAÇÃO

O projeto deverá ser desenvolvido incrementalmente.

Cada etapa deverá ser concluída, testada e documentada antes da expansão para a seguinte.

## Etapa 1 — Preparação do ambiente

- Verificar versão do Godot.
- Verificar instalação do Blender.
- Identificar servidor Blender MCP.
- Descobrir ferramentas disponíveis.
- Testar comunicação MCP.
- Criar repositório.
- Criar estrutura de diretórios.
- Criar documentação inicial.

**Critério de conclusão:** ambiente funcional e documentação inicial aprovada.

## Etapa 2 — Identidade visual

- Criar logotipo.
- Definir paleta.
- Criar referências.
- Desenvolver aeronave principal.
- Criar materiais.
- Criar primeiros elementos ambientais.

**Critério de conclusão:** identidade visual aprovada e primeiros ativos exportados.

## Etapa 3 — Protótipo funcional

- Criar cena principal.
- Implementar movimentação.
- Implementar câmera.
- Criar cenário inicial.
- Implementar colisões.
- Implementar disparos.

**Critério de conclusão:** jogo básico jogável.

## Etapa 4 — Produção de ativos 3D

- Criar aeronaves inimigas.
- Criar vegetação.
- Criar rochas.
- Criar construções.
- Criar pontes.
- Criar elementos ambientais.
- Criar materiais e animações.

**Critério de conclusão:** biblioteca inicial de ativos aprovada.

## Etapa 5 — Desenvolvimento das fases

- Implementar os cinco biomas.
- Criar percursos.
- Criar obstáculos.
- Implementar inimigos.
- Implementar objetivos.
- Implementar chefes.

**Critério de conclusão:** campanha funcional.

## Etapa 6 — Interface e experiência

- Menu.
- HUD.
- Configurações.
- Pausa.
- Resultados.
- Progressão.
- Salvamento.

**Critério de conclusão:** todos os fluxos de navegação implementados.

## Etapa 7 — Efeitos e áudio

- Partículas.
- Explosões.
- Água.
- Iluminação.
- Música.
- Efeitos sonoros.
- Ambientes.

**Critério de conclusão:** experiência visual e sonora finalizada.

## Etapa 8 — Testes e otimização

- Testes funcionais.
- Testes de desempenho.
- Testes de resolução.
- Testes de controles.
- Testes de salvamento.
- Correções.
- Exportação.

**Critério de conclusão:** versão executável aprovada.

---

# 18. DOCUMENTAÇÃO E ENTREGÁVEIS

O projeto deverá produzir obrigatoriamente os seguintes documentos.

## README.md

Deverá conter:

- Apresentação.
- História e conceito.
- Características.
- Tecnologias.
- Requisitos.
- Instalação.
- Execução.
- Controles.
- Imagens.
- Estrutura.
- Créditos.

## handoff.md

Deverá conter:

- Estado atual.
- Etapas concluídas.
- Etapas pendentes.
- Arquivos criados.
- Decisões arquiteturais.
- Problemas conhecidos.
- Próximas tarefas.
- Instruções para continuidade por outro agente.

## CHANGELOG.md

Registrar todas as alterações relevantes.

## ART_ASSETS.md

Inventário de todos os ativos artísticos.

Cada registro deverá apresentar:

- Nome.
- Categoria.
- Arquivo-fonte.
- Arquivo exportado.
- Formato.
- Dimensões ou quantidade de polígonos, quando pertinente.
- Materiais.
- Animações.
- Fase de utilização.
- Estado de validação.

## MODELING_GUIDE.md

Documentar:

- Padrões Blender.
- Escalas.
- Nomenclatura.
- Materiais.
- Exportação.
- Pipeline MCP.
- Critérios de qualidade.

---

# 19. CRITÉRIOS DE ACEITAÇÃO

O projeto somente poderá ser considerado concluído quando atender aos seguintes requisitos.

### Jogabilidade

- [ ] Aeronave controlável.
- [ ] Movimentação funcional.
- [ ] Sistema de disparo.
- [ ] Colisões.
- [ ] Inimigos.
- [ ] Combustível.
- [ ] Integridade.
- [ ] Pontuação.
- [ ] Progressão.
- [ ] Chefes.
- [ ] Vitória e derrota.

### Conteúdo

- [ ] Cinco fases.
- [ ] Cinco biomas distintos.
- [ ] Aeronave principal modelada.
- [ ] Aeronaves inimigas modeladas.
- [ ] Cenários completos.
- [ ] Vegetação.
- [ ] Rochas.
- [ ] Construções.
- [ ] Água animada.
- [ ] Objetos interativos.

### Visual

- [ ] Materiais aplicados.
- [ ] Texturas adequadas.
- [ ] Iluminação configurada.
- [ ] Sombras.
- [ ] Partículas.
- [ ] Explosões.
- [ ] Animações.
- [ ] Interface personalizada.
- [ ] Transições.
- [ ] Efeitos ambientais.

### Áudio

- [ ] Música do menu.
- [ ] Músicas das fases.
- [ ] Efeitos de disparo.
- [ ] Explosões.
- [ ] Motor.
- [ ] Coletáveis.
- [ ] Ambientes.
- [ ] Sons de interface.

### Sistemas

- [ ] Menu principal.
- [ ] Seleção de fases.
- [ ] Configurações.
- [ ] Pausa.
- [ ] Salvamento.
- [ ] Recordes.
- [ ] Tela de resultados.
- [ ] Créditos.

### Qualidade

- [ ] Testes funcionais.
- [ ] Desempenho validado.
- [ ] Exportação Linux.
- [ ] Exportação Windows.
- [ ] README completo.
- [ ] Handoff atualizado.
- [ ] Documentação técnica.

---

# 20. DIRETRIZES OBRIGATÓRIAS PARA OS AGENTES DE DESENVOLVIMENTO

Estas diretrizes deverão ser respeitadas durante toda a implementação.

1. Não entregar somente um protótipo funcional.
2. Não substituir modelos finais por cubos, esferas ou cilindros genéricos.
3. Não utilizar materiais sem acabamento como solução definitiva.
4. Não deixar cenários vazios.
5. Não deixar interfaces com aparência provisória.
6. Não utilizar modelos sem identidade visual.
7. Não criar fases visualmente idênticas.
8. Não utilizar apenas cores planas para representar todos os objetos.
9. Não ignorar a iluminação.
10. Não ignorar os efeitos sonoros.
11. Não deixar elementos de interface sem funcionalidade.
12. Não criar modelos sem documentação.
13. Não sobrescrever arquivos-fonte aprovados sem controle.
14. Não considerar uma etapa concluída sem executar testes.
15. Não afirmar que uma funcionalidade está implementada sem verificar sua execução.

## 20.1. Critério visual de qualidade

Cada fase deverá ser avaliada por meio de capturas de tela e inspeção visual.

As avaliações deverão considerar:

- Composição.
- Profundidade.
- Iluminação.
- Contraste.
- Variedade geométrica.
- Coerência cromática.
- Qualidade dos materiais.
- Densidade ambiental.
- Legibilidade da jogabilidade.

Os agentes deverão registrar imagens das fases em desenvolvimento para comparação com as referências artísticas.

## 20.2. Política de aprovação

O desenvolvimento deverá ocorrer de forma incremental.

Antes de avançar para uma nova etapa de grande impacto, o agente deverá apresentar:

1. O que foi implementado.
2. Quais arquivos foram modificados.
3. Quais modelos foram produzidos.
4. Quais testes foram realizados.
5. Quais problemas foram encontrados.
6. Quais decisões precisam de aprovação.

Alterações estruturais importantes deverão ser submetidas à aprovação do responsável pelo projeto.

---

# 21. RESULTADO FINAL ESPERADO

O resultado deverá ser um jogo arcade tridimensional completo, com identidade visual própria, inspirado na experiência clássica de River Raid.

O jogador deverá ter a sensação de estar controlando uma aeronave em um ambiente tridimensional vivo, com rios, montanhas, florestas, cânions, estruturas tecnológicas, efeitos ambientais e inimigos.

O produto final deverá possuir:

- Campanha com cinco fases.
- Modelagem 3D original.
- Aeronave detalhada.
- Inimigos variados.
- Chefes.
- Cenários ricos.
- Água animada.
- Vegetação.
- Iluminação.
- Partículas.
- Efeitos visuais.
- Interface profissional.
- Trilha sonora.
- Efeitos sonoros.
- Sistema de progressão.
- Salvamento.
- Configurações.
- Executáveis para Linux e Windows.

A experiência deverá transmitir a simplicidade e a diversão dos jogos clássicos de arcade, mas com uma apresentação visual contemporânea.

---

# 22. VISÃO DE EXPANSÃO FUTURA

Após a conclusão da primeira versão, poderão ser implementados:

- Novas aeronaves.
- Novos biomas.
- Campanha adicional.
- Modo sobrevivência.
- Modo contra o tempo.
- Ranking.
- Desafios diários.
- Personalização avançada.
- Multiplayer local.
- Novos chefes.
- Ambientes gerados proceduralmente.
- Novas armas.
- Sistema de conquistas.

Essas funcionalidades não deverão comprometer a conclusão da primeira versão.

---

# 23. DECLARAÇÃO FINAL DO PROJETO

River Raiders 3D deverá ser tratado como um projeto de desenvolvimento de jogo completo, e não como um exercício isolado de programação ou modelagem.

A produção deverá integrar engenharia de software, modelagem tridimensional, direção artística, animação, design de interface, áudio e testes.

O Blender, por meio de sua integração MCP, deverá participar ativamente da produção dos ativos 3D, enquanto o Godot será responsável pela execução, renderização em tempo real, física, interação, áudio e gerenciamento da experiência de jogo.

O objetivo é demonstrar a capacidade de utilizar ferramentas modernas de desenvolvimento agêntico para construir um produto de entretenimento digital completo.

**Princípio central: entregar um jogo visualmente atraente, tecnicamente organizado, funcional, documentado e efetivamente jogável.**

**Nome do projeto:** RIVER RAIDERS 3D  
**Documento:** Memorial Técnico e Planejamento  
**Versão:** 1.0  
**Engine:** Godot 4.x  
**Modelagem:** Blender + MCP  
**Status:** Aguardando início da implementação.