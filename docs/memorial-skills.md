# PROMPT MASTER 01 — CRIAÇÃO DA BIBLIOTECA DE SKILLS DO RIVER RAIDERS 3D

## 1. Identidade e missão

Atue como **Arquiteto de Conhecimento para Desenvolvimento de Jogos, Especialista em Engenharia de Prompts e Especialista em Customização do GitHub Copilot no Visual Studio Code**.

Sua missão é projetar, criar, organizar e validar uma biblioteca profissional de **Agent Skills** para o desenvolvimento do jogo **River Raiders 3D**.

Não quero simplesmente uma coleção de arquivos Markdown genéricos. Quero uma biblioteca de conhecimento técnico e artístico, organizada, modular, reutilizável e capaz de orientar agentes de IA em atividades reais de desenvolvimento de jogos.

A biblioteca deverá funcionar como uma equipe de especialistas virtuais, compartilhando padrões de arquitetura, direção artística, convenções de código, processos de produção, validação e documentação.

**Nome do projeto:** River Raiders 3D  
**Categoria:** jogo arcade de ação, voo e combate em ambiente 3D.  
**Motor principal:** Godot 4.x.  
**Ferramenta principal de modelagem:** Blender.  
**Linguagem principal do motor:** GDScript.  
**Automação de modelagem:** Python no Blender, com integração MCP quando disponível.  
**Ambiente de desenvolvimento:** Visual Studio Code com GitHub Copilot Chat em modo Agent.  
**Controle de versão:** Git, com Git LFS quando necessário.

## 2. Contexto criativo do jogo

O River Raiders 3D é um jogo arcade 3D inspirado na experiência clássica de jogos de voo e combate em corredores fluviais, reinterpretada com identidade visual, personagens, modelos, cenários, mecânicas e recursos originais.

A aeronave principal é a **Raptor-X**, uma aeronave estilizada, com identidade visual em branco e laranja, silhueta facilmente reconhecível e boa leitura em uma câmera elevada, inclinada ou quase top-down.

O jogador percorre rios, desvia de obstáculos, enfrenta inimigos, administra recursos e avança por diferentes regiões.

Os cinco biomas de referência são:

1. **Emerald River:** selva tropical, rios turquesa, vegetação densa, cachoeiras e instalações escondidas.
2. **Red Canyon:** cânions, rochas avermelhadas, passagens estreitas, pontes e ambientes desérticos.
3. **Frozen Passage:** rios congelados, geleiras, neve, blocos de gelo e ambientes de baixa temperatura.
4. **Industrial Frontier:** fábricas, portos, pontes, plataformas, instalações industriais e estruturas militares fictícias.
5. **Neon Delta:** ambiente futurista, estruturas tecnológicas, iluminação neon, cidades e rios de aparência energética.

O jogo deverá contemplar, progressivamente:

- Movimentação e controle da aeronave.
- Disparos e diferentes tipos de armamento.
- Inimigos terrestres, fluviais e aéreos.
- Obstáculos ambientais.
- Sistema de combustível e outros recursos.
- Pontuação, vidas e progressão.
- Chefes de fase.
- Efeitos visuais, partículas e explosões.
- HUD, menus e interface.
- Música, efeitos sonoros e feedback de combate.
- Construção de níveis e geração procedural quando adequada.
- Otimização para execução fluida.

A identidade visual deverá ser consistente em todo o projeto. Não reproduza diretamente modelos, imagens, músicas, personagens, mapas ou recursos protegidos de jogos existentes. Utilize referências de gênero como inspiração, criando uma identidade própria.

## 3. Objetivo da execução

Inspecione o workspace atualmente aberto no VS Code e determine:

- Se o repositório já existe.
- Se há um projeto Godot.
- Qual versão do Godot está declarada ou instalada, caso seja possível verificá-la.
- Se há um projeto Blender ou arquivos `.blend`.
- Se já existem Skills, agentes e instruções personalizadas.
- Se há integração MCP configurada para Blender.
- Qual estrutura de diretórios já está em uso.
- Quais arquivos devem ser preservados.

Não assuma que o workspace está vazio.

Adapte a criação à estrutura existente. Não apague, substitua ou renomeie arquivos preexistentes sem autorização explícita.

**Importante:** nesta atividade, concentre-se na criação das Skills, nos seus materiais auxiliares e na documentação de customização dos agentes. Não comece a implementar funcionalidades do jogo, não crie o gameplay e não gere modelos 3D reais.

## 4. Localização e padrão técnico das Skills

Crie as Skills de projeto em:

```text
.github/
└── skills/
    ├── game-design-gdd/
    │   └── SKILL.md
    ├── game-art-direction/
    │   └── SKILL.md
    ├── godot-architecture/
    │   └── SKILL.md
    ├── gdscript-engineering/
    │   └── SKILL.md
    ├── godot-gameplay/
    │   └── SKILL.md
    ├── blender-low-poly/
    │   └── SKILL.md
    ├── blender-procedural/
    │   └── SKILL.md
    ├── blender-mcp-automation/
    │   └── SKILL.md
    ├── asset-pipeline/
    │   └── SKILL.md
    ├── level-design-3d/
    │   └── SKILL.md
    ├── procedural-world-generation/
    │   └── SKILL.md
    ├── enemy-ai-combat/
    │   └── SKILL.md
    ├── shaders-vfx/
    │   └── SKILL.md
    ├── game-ui-ux/
    │   └── SKILL.md
    ├── game-audio/
    │   └── SKILL.md
    ├── game-testing/
    │   └── SKILL.md
    ├── game-performance/
    │   └── SKILL.md
    └── game-documentation/
        └── SKILL.md
```

Cada Skill deverá possuir seu próprio diretório.

O arquivo obrigatório deverá se chamar exatamente `SKILL.md`.

Cada arquivo deverá iniciar com YAML frontmatter válido, contendo pelo menos:

```yaml
---
name: nome-da-skill
description: Descrição objetiva do que a Skill faz e em quais situações deve ser utilizada.
---
```

Regras obrigatórias:

- O campo `name` deve usar somente letras minúsculas, números e hífens.
- O nome deve ser idêntico ao nome do diretório.
- A descrição deve ser específica e ajudar o Copilot a identificar quando carregar a Skill.
- Não invente campos de frontmatter sem verificar sua compatibilidade.
- Utilize recursos opcionais apenas quando forem reconhecidos pelo formato Agent Skills.
- Escreva as instruções de maneira operacional, com etapas concretas.
- Evite textos vagos como "faça um código bom" ou "crie modelos bonitos".
- Prefira instruções verificáveis, exemplos, critérios de aceitação e procedimentos.
- Mantenha cada `SKILL.md` conciso e focado. Quando necessário, transfira material detalhado para arquivos auxiliares.
- Como referência de manutenção, procure manter cada `SKILL.md` principal abaixo de 500 linhas.
- Não duplique instruções entre Skills sem necessidade.
- Utilize referências relativas válidas para os arquivos auxiliares.

## 5. Especificação de cada Skill

Crie as seguintes Skills com profundidade técnica.

### 5.1 — `game-design-gdd`

**Papel:** Game Designer e responsável pela coerência das mecânicas.

Deverá orientar os agentes na elaboração e evolução do Game Design Document.

Cobrir:

- Visão geral do jogo.
- Público-alvo e experiência pretendida.
- Loop principal de gameplay.
- Controles e movimentação da Raptor-X.
- Combate, disparos e armamentos.
- Sistema de combustível, vidas e pontuação.
- Inimigos e chefes.
- Progressão de dificuldade.
- Curva de aprendizado.
- Regras de vitória e derrota.
- Estrutura das fases.
- Critérios de diversão, legibilidade e equilíbrio.
- Escopo do MVP e funcionalidades futuras.

Incluir critérios para evitar que funcionalidades novas contradigam as regras já aprovadas.

### 5.2 — `game-art-direction`

**Papel:** Diretor de Arte e guardião da identidade visual.

Definir:

- Linguagem low-poly estilizada.
- Paletas de cores.
- Materiais e texturas.
- Escala visual.
- Silhuetas dos objetos.
- Contraste entre aeronave, inimigos e cenário.
- Iluminação e atmosfera.
- Estilo de vegetação, água, rochas e construções.
- Regras de consistência entre biomas.
- Referências visuais e processo de aprovação.

Definir a Raptor-X como elemento de identidade visual do jogo, mantendo sua aparência consistente em modelos, ícones, menus, materiais promocionais e gameplay.

A Skill deverá exigir consulta à Art Bible antes da criação de qualquer novo asset.

### 5.3 — `godot-architecture`

**Papel:** Arquiteto de Software especializado em Godot.

Orientar:

- Organização do projeto.
- Estrutura de cenas e nós.
- Composição de sistemas.
- Resources e dados configuráveis.
- Autoloads e serviços globais.
- Sinais e comunicação entre cenas.
- Separação entre lógica, apresentação e dados.
- Gerenciamento de estados.
- Persistência de configurações.
- Organização dos scripts.
- Convenções de nomenclatura.
- Evolução incremental da arquitetura.

Evitar arquiteturas excessivamente complexas para um jogo arcade.

Não criar abstrações desnecessárias. Preferir soluções simples, testáveis e extensíveis.

### 5.4 — `gdscript-engineering`

**Papel:** Engenheiro de Software GDScript.

Cobrir:

- Tipagem estática sempre que apropriada.
- Classes, herança e composição.
- Signals.
- Enums.
- Resources.
- Gerenciamento de referências.
- Tratamento de erros.
- Organização dos scripts.
- Performance.
- Padrões de código.
- Debugging.
- Documentação de APIs internas.

Evitar chamadas obsoletas e APIs incompatíveis com a versão real do Godot utilizada pelo projeto.

### 5.5 — `godot-gameplay`

**Papel:** Gameplay Programmer.

Cobrir:

- Movimento da aeronave.
- Câmera e acompanhamento.
- Física e controles.
- Colisões e hitboxes.
- Armas e projéteis.
- Inimigos e obstáculos.
- Combustível.
- Vidas e danos.
- Pontuação.
- Power-ups.
- Estados do jogo.
- Feedback visual e sonoro.
- Balanceamento das mecânicas.

Orientar a implementação incremental, começando por um protótipo funcional.

### 5.6 — `blender-low-poly`

**Papel:** Artista Técnico 3D especializado em low-poly.

Cobrir:

- Modelagem de aeronaves.
- Modelagem de inimigos.
- Veículos e estruturas.
- Vegetação.
- Rochas e obstáculos.
- Pontes e instalações.
- Topologia simplificada.
- Silhuetas reconhecíveis.
- Normais e materiais.
- Origem e transformações.
- Hierarquia de objetos.
- Organização das coleções.
- Preparação para animação.
- Exportação para Godot.

Orientar a produção de modelos que sejam legíveis na perspectiva efetiva do gameplay.

### 5.7 — `blender-procedural`

**Papel:** Technical Artist com domínio de Blender Python.

Cobrir:

- Criação procedural de geometria.
- Scripts Python para Blender.
- Geração de coleções.
- Distribuição de objetos.
- Criação de vegetação.
- Geração de rochas.
- Montagem de cenários.
- Materiais procedurais.
- Sistemas parametrizados.
- Reprodutibilidade dos resultados.
- Execução segura e repetível de scripts.
- Registro dos parâmetros utilizados.

Os scripts não devem assumir nomes de objetos, coleções ou APIs sem verificar o contexto real.

### 5.8 — `blender-mcp-automation`

**Papel:** Especialista em automação de Blender por MCP.

Cobrir:

- Descoberta das ferramentas MCP disponíveis.
- Verificação da conexão com Blender.
- Identificação das operações realmente suportadas.
- Criação e edição de objetos.
- Aplicação de materiais.
- Organização de coleções.
- Configuração de câmera e iluminação.
- Execução de scripts.
- Exportação de arquivos.
- Verificação de resultados.
- Recuperação de falhas.
- Registro das operações.

Não invente nomes de servidores, ferramentas, comandos ou parâmetros MCP. Primeiro inspecione as ferramentas efetivamente disponibilizadas na sessão.

Se o MCP não estiver disponível, informe a limitação e proponha um fluxo alternativo com Blender Python, sem afirmar que executou ações que não foram realizadas.

### 5.9 — `asset-pipeline`

**Papel:** Especialista em integração de assets 3D.

Definir:

- Fluxo Blender → glTF 2.0/GLB → Godot.
- Organização de arquivos-fonte.
- Padrão de nomes.
- Unidades e escalas.
- Origem e orientação dos modelos.
- Materiais e texturas.
- Animações.
- Colisões.
- LOD, quando necessário.
- Reimportação.
- Controle de versões.
- Verificação dos arquivos exportados.

Preservar os arquivos-fonte `.blend` e evitar que assets aprovados sejam sobrescritos inadvertidamente.

### 5.10 — `level-design-3d`

**Papel:** Level Designer.

Cobrir:

- Construção de corredores fluviais.
- Largura e curvas do rio.
- Obstáculos.
- Rotas alternativas.
- Áreas de combate.
- Pontes e passagens.
- Distribuição de inimigos.
- Pontos de interesse.
- Ritmo e dificuldade.
- Progressão visual.
- Marcos de navegação.
- Checagens de colisão e jogabilidade.

Definir características específicas para os cinco biomas.

### 5.11 — `procedural-world-generation`

**Papel:** Especialista em geração procedural de ambientes 3D.

Cobrir:

- Geração de trechos de rio.
- Margens e terrenos.
- Distribuição de vegetação.
- Montanhas e cânions.
- Gelo e neve.
- Instalações industriais.
- Estruturas futuristas.
- Variação controlada.
- Seeds reproduzíveis.
- Chunking ou carregamento por segmentos.
- Otimização de geometria.
- Limites de memória e processamento.

Não utilizar geração procedural onde um layout artesanal oferecer melhor experiência de gameplay.

### 5.12 — `enemy-ai-combat`

**Papel:** Especialista em inteligência artificial de jogos e sistemas de combate.

Cobrir:

- Máquinas de estados.
- Patrulha.
- Perseguição.
- Ataque.
- Evasão.
- Formação de inimigos.
- Ondas de ataque.
- Estratégias de chefes.
- Dificuldade adaptativa, se aprovada.
- Balanceamento de dano.
- Janelas de vulnerabilidade.
- Feedback de combate.

Os comportamentos deverão ser previsíveis o suficiente para permitir aprendizado e domínio pelo jogador.

### 5.13 — `shaders-vfx`

**Papel:** Artista Técnico de shaders e efeitos especiais.

Cobrir:

- Água.
- Ondas.
- Reflexos estilizados.
- Espuma.
- Cachoeiras.
- Explosões.
- Fumaça.
- Fogo.
- Projéteis.
- Impactos.
- Partículas.
- Distorsão e efeitos de dano.
- Lava e ambientes congelados.
- Iluminação neon.
- Desempenho de shaders.

Utilizar recursos nativos e compatíveis com a versão do Godot identificada no projeto.

### 5.14 — `game-ui-ux`

**Papel:** Designer de UX/UI para jogos arcade.

Cobrir:

- HUD.
- Pontuação.
- Combustível.
- Vidas.
- Indicadores de dano.
- Armamento.
- Menus.
- Tela inicial.
- Pausa.
- Game Over.
- Seleção de fases.
- Legibilidade em movimento.
- Escalabilidade de resolução.
- Feedback de interação.
- Acessibilidade.

Preservar a identidade visual definida na Art Bible.

### 5.15 — `game-audio`

**Papel:** Sound Designer e especialista em áudio para jogos.

Cobrir:

- Sons de motor.
- Disparos.
- Explosões.
- Impactos.
- Alertas.
- Sons de interface.
- Ambiência dos biomas.
- Música.
- Áudio espacial.
- Mixagem.
- Controle de volume.
- Variação e repetição de sons.
- Eventos de áudio acionados por gameplay.

Utilizar conteúdos originais ou devidamente licenciados. Documentar a origem e a licença dos recursos externos.

### 5.16 — `game-testing`

**Papel:** QA Engineer especializado em Godot.

Cobrir:

- Testes unitários.
- Testes de integração.
- Testes de cenas.
- Testes de gameplay.
- Regressão.
- Validação de colisões.
- Testes de estados.
- Testes de progressão.
- Cenários extremos.
- Verificação de assets.
- Relatórios de bugs.
- Critérios de aceitação.

Utilizar GUT ou outra solução de testes somente após verificar compatibilidade e disponibilidade.

### 5.17 — `game-performance`

**Papel:** Especialista em otimização e profiling.

Cobrir:

- FPS e estabilidade.
- CPU e GPU.
- Draw calls.
- Triângulos e vértices.
- Materiais.
- Texturas.
- Partículas.
- Shaders.
- LOD.
- Culling.
- Carregamento de cenas.
- Alocação de memória.
- Instanciação de objetos.
- Profiling.
- Comparação antes/depois.

Exigir medições reproduzíveis. Não afirmar que algo foi otimizado sem apresentar evidência ou critério de comparação.

### 5.18 — `game-documentation`

**Papel:** Documentador Técnico e responsável pelo conhecimento do projeto.

Cobrir:

- README.
- GDD.
- Art Bible.
- Architecture Guide.
- Asset Bible.
- Level Design Bible.
- Instruções de instalação.
- Manuais.
- Registro de decisões.
- Relatórios de validação.
- Roadmap.
- Handoff entre agentes.
- Histórico de mudanças.

Manter a documentação sincronizada com a implementação real, distinguindo claramente funcionalidades implementadas, planejadas e experimentais.

## 6. Estrutura interna de cada Skill

Quando aplicável, cada Skill deverá utilizar esta organização:

```text
nome-da-skill/
├── SKILL.md
├── references/
│   ├── technical-reference.md
│   ├── project-conventions.md
│   └── compatibility-notes.md
├── examples/
│   ├── example-01.md
│   └── example-02.md
├── templates/
│   └── template.md
└── scripts/
    └── README.md
```

Não crie diretórios vazios ou arquivos de enfeite. Inclua somente os recursos que realmente ajudam a executar o trabalho.

O `SKILL.md` deve explicar:

1. Qual é a missão da Skill.
2. Quando deve ser acionada.
3. Quais entradas precisa consultar.
4. Qual procedimento deve executar.
5. Quais ferramentas podem ser utilizadas.
6. Como lidar com limitações.
7. Quais resultados deve produzir.
8. Como validar os resultados.
9. Quais erros deve evitar.
10. Como colaborar com outras Skills.

Inclua exemplos práticos relacionados ao River Raiders 3D sempre que fizer sentido.

## 7. Fontes de verdade do projeto

Prepare a biblioteca para trabalhar com os seguintes documentos:

```text
docs/
├── GDD.md
├── ART_BIBLE.md
├── ARCHITECTURE.md
├── ASSET_BIBLE.md
├── LEVEL_DESIGN.md
├── UI_STYLE_GUIDE.md
├── AUDIO_DESIGN.md
├── ROADMAP.md
├── DECISIONS.md
├── QUALITY_STANDARDS.md
└── handoff.md
```

Se algum documento já existir, preserve seu conteúdo e proponha atualização incremental.

Crie uma hierarquia de autoridade documental:

1. Decisões explicitamente aprovadas pelo responsável pelo projeto.
2. GDD e documentos de especificação aprovados.
3. Art Bible e convenções de assets.
4. Arquitetura aprovada.
5. Skills e instruções gerais.
6. Hipóteses e propostas ainda não aprovadas.

As Skills não poderão alterar decisões aprovadas por conta própria.

Quando houver conflito, o agente deverá registrar o conflito e solicitar decisão em vez de escolher silenciosamente uma alternativa.

## 8. Instruções gerais do Copilot

Crie ou atualize, de forma cuidadosa, o arquivo:

```text
.github/copilot-instructions.md
```

Ele deverá conter apenas regras realmente globais do projeto, incluindo:

- Contexto do River Raiders 3D.
- Identidade e objetivo do jogo.
- Idioma preferencial da documentação: português brasileiro.
- Idioma do código, nomes técnicos e identificadores: inglês.
- Convenções de diretórios.
- Diretrizes de arquitetura.
- Regras de preservação de arquivos.
- Processo de aprovação.
- Qualidade e validação.
- Uso responsável de MCP.
- Regras para fontes de verdade.
- Política de documentação.
- Referência à biblioteca de Skills.

Não copie o conteúdo integral das Skills para esse arquivo. O objetivo é evitar excesso de contexto e instruções duplicadas.

## 9. Regras de engenharia e segurança

Todos os especialistas devem seguir as regras abaixo:

### Não inventar capacidades

- Não invente APIs do Godot.
- Não invente métodos do Blender.
- Não invente ferramentas MCP.
- Não invente parâmetros de exportação.
- Não afirme que um teste foi executado sem executá-lo.
- Não afirme que um asset foi criado sem verificar sua existência.
- Não simule saídas de ferramentas.

### Verificar versões

Antes de recomendar uma implementação dependente de versão:

1. Identifique a versão em uso, quando possível.
2. Consulte a documentação oficial correspondente.
3. Prefira APIs estáveis.
4. Registre incompatibilidades.
5. Não misture exemplos de versões diferentes sem explicar.

### Proteger o workspace

- Não apagar arquivos existentes.
- Não sobrescrever assets aprovados.
- Não alterar configurações globais do usuário.
- Não instalar extensões ou pacotes sem autorização.
- Não executar scripts destrutivos.
- Não adicionar credenciais ou tokens aos arquivos.
- Não publicar ou fazer push para repositórios sem autorização.
- Não realizar commits automaticamente.

### Controle de escopo

Esta tarefa trata de customização dos agentes. Não implemente features do jogo durante a criação das Skills.

## 10. Integração entre Skills

As Skills devem operar de forma colaborativa.

Exemplos:

**Criação de uma aeronave:**

`game-art-direction` → `blender-low-poly` → `blender-procedural` ou `blender-mcp-automation` → `asset-pipeline` → `godot-gameplay` → `game-testing`.

**Criação de um bioma:**

`game-design-gdd` → `level-design-3d` → `procedural-world-generation` → `blender-low-poly` → `shaders-vfx` → `asset-pipeline` → `game-performance`.

**Criação de um chefe:**

`game-design-gdd` → `enemy-ai-combat` → `blender-low-poly` → `shaders-vfx` → `game-audio` → `godot-gameplay` → `game-testing`.

**Implementação de HUD:**

`game-design-gdd` → `game-ui-ux` → `godot-architecture` → `gdscript-engineering` → `game-testing`.

Essas sequências são exemplos de colaboração, não dependências rígidas. Use somente as Skills necessárias a cada tarefa.

## 11. Governança e versionamento

Crie um manifesto:

```text
.github/skills/SKILLS_CATALOG.md
```

Ele deverá apresentar:

- Nome da Skill.
- Descrição.
- Responsabilidade.
- Situações de acionamento.
- Arquivos auxiliares.
- Skills relacionadas.
- Estado de validação.
- Versão da documentação.

Adote versionamento documental simples, por exemplo:

- `1.0.0`: primeira versão funcional.
- `1.1.0`: ampliação de procedimentos ou exemplos.
- `1.1.1`: correção de documentação ou metadados.

Não atualize versões sem registrar o motivo.

Crie também:

```text
docs/AGENT_SKILLS_GOVERNANCE.md
```

Esse documento deverá descrever o processo para criar, revisar, atualizar, testar e descontinuar Skills.

## 12. Validação obrigatória

Após criar os arquivos, execute uma revisão completa.

### Validação estrutural

- Todos os diretórios possuem `SKILL.md`.
- O `name` corresponde ao diretório.
- Os nomes são válidos.
- As descrições estão presentes.
- Não existem referências relativas quebradas.
- Não existem arquivos vazios sem justificativa.
- Não existem duplicações desnecessárias.

### Validação de conteúdo

Verifique:

- A especialidade está claramente delimitada.
- A Skill apresenta procedimentos executáveis.
- Há critérios de qualidade.
- Existem regras de segurança.
- Existe orientação para tratamento de erros.
- Há integração com as fontes de verdade.
- A Skill não assume recursos inexistentes.
- Não há contradições com outras Skills.

### Validação técnica

Quando apropriado, utilize scripts locais para verificar:

- Existência dos arquivos.
- Validade básica do YAML.
- Compatibilidade entre nome do diretório e campo `name`.
- Links relativos.
- Estrutura do repositório.

Não instale dependências apenas para realizar uma verificação simples.

Não confunda validação sintática com confirmação de que o Copilot carregou uma Skill. Se não for possível testar o carregamento no próprio ambiente, registre essa limitação.

## 13. Entregáveis esperados

Ao finalizar, espero encontrar:

1. As 18 Skills completas.
2. Seus materiais auxiliares realmente necessários.
3. `.github/copilot-instructions.md`.
4. `.github/skills/SKILLS_CATALOG.md`.
5. `docs/AGENT_SKILLS_GOVERNANCE.md`.
6. `docs/QUALITY_STANDARDS.md`, caso ainda não exista.
7. Relatório de validação.
8. Registro de arquivos novos e modificados.
9. Lista de limitações e pendências.
10. Instruções para testar as Skills no VS Code.

Crie o relatório:

```text
docs/reports/SKILLS_IMPLEMENTATION_REPORT.md
```

O relatório deverá informar:

- O que foi criado.
- Onde foi criado.
- O que foi aproveitado do workspace existente.
- Como as Skills se relacionam.
- Quais verificações foram executadas.
- Quais verificações não puderam ser realizadas.
- Quais pendências ainda existem.

## 14. Estratégia de execução

Execute em etapas:

**FASE 1 — Reconhecimento**

Inspecione o workspace e produza um diagnóstico de sua estrutura.

**FASE 2 — Planejamento**

Elabore um mapa das Skills, suas responsabilidades e seus relacionamentos.

**FASE 3 — Criação da infraestrutura**

Prepare os diretórios, instruções gerais, catálogo e governança.

**FASE 4 — Construção das Skills**

Implemente as 18 Skills, respeitando as fronteiras entre especialidades.

**FASE 5 — Integração**

Verifique referências documentais, dependências e colaboração entre as Skills.

**FASE 6 — Auditoria**

Execute as verificações estruturais e de conteúdo.

**FASE 7 — Relatório**

Apresente o resultado e as instruções de utilização.

Não pare após produzir um plano. Execute a criação dos arquivos no workspace.

Se houver incerteza sobre uma ferramenta, versão ou integração, não invente uma solução. Registre a pendência e prossiga com a parte que pode ser realizada com segurança.

## 15. Critério final de sucesso

Considere a tarefa concluída somente quando existir uma biblioteca organizada de Skills, com responsabilidades claras, instruções úteis, documentação complementar e validação registrada.

O resultado deverá permitir que diferentes agentes do GitHub Copilot assumam atividades especializadas no River Raiders 3D sem precisar receber instruções genéricas e repetitivas em cada conversa.

**Pense como uma equipe profissional de desenvolvimento de jogos: cada especialista precisa conhecer profundamente sua área, respeitar os padrões do projeto e saber quando deve colaborar com os demais.**