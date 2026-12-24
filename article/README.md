# Artigo — estrutura de desenvolvimento agêntico (River Raiders 3D)

Artigo científico/tecnológico documentando a estrutura de skills e agentes
usada no desenvolvimento do jogo. Gerado com a skill
`artigo-cientifico-latex` (`.github/skills/artigo-cientifico-latex/`).

## Compilar

Requer `pdflatex` + `bibtex` (distribuição TeX Live):

```bash
cd article
mkdir -p build
pdflatex -interaction=nonstopmode -output-directory=build main.tex
bibtex build/main
pdflatex -interaction=nonstopmode -output-directory=build main.tex
pdflatex -interaction=nonstopmode -output-directory=build main.tex
# PDF: build/main.pdf
```

## Estrutura

```
article/
├── main.tex            # preâmbulo, título, resumo, entrada das seções
├── references.bib      # referências (ver status abaixo)
├── sections/           # introduction, literature, methodology, results,
│                       # discussion, conclusion
├── tables/             # agents, skills, campaign, bugs
├── figures/            # (vazio: diagramas são TikZ embutidos)
└── build/              # main.pdf (gerado, ignorado pelo git)
```

## Título

Alternativas consideradas (escolhida a nº 1, objetiva e sem exagero):

1. **Estrutura de skills e agentes especializados no desenvolvimento
   assistido por modelo de linguagem de um jogo 3D: estudo de caso
   River Raiders 3D** (escolhida)
2. Desenvolvimento agêntico de longa duração: skills, agentes e evidências
   verificáveis no jogo River Raiders 3D
3. Skills e agentes especializados para desenvolvimento de jogos assistido
   por modelo de linguagem

## Pendências de integridade (antes de submissão)

- **Afiliação do autor**: `[afiliação a confirmar pelo autor]` no
  `main.tex` (o e-mail do repositório indica Instituto Federal Fluminense;
  confirmar com o autor).
- **Afiliação do autor**: confirmar a forma institucional exata antes da
  submissão; o marcador no `main.tex` foi mantido deliberadamente.
- **Escopo da revisão bibliográfica**: os metadados das quatro entradas arXiv
  foram conferidos nas páginas oficiais em 2026-12-24. A busca não foi
  sistemática e não sustenta alegação sobre a frequência de uma lacuna na
  literatura.
- **Números do estudo**: na versão examinada (2026-12-24), foram contados
  diretamente 44/44 testes aprovados, 43 GLB, 18 WAV de efeitos, 7 OGG de
  música, 5 OGG de ambiência, 5 shaders, 11 agentes especializados mais um
  produtor, 18 skills no catálogo de jogo e 5 missões. A suíte emitiu avisos
  de recursos em uso ao encerrar;
  recontar métricas antes da submissão se o repositório mudar.
- **Modelos citados**: "Qwen4 35B (esforço extra alto)" e "Claude Sonnet 5.6
  (esforço alto)" constam como fato do experimento a pedido do responsável
  pelo projeto; manter a formulação "conforme registro do responsável".
- **Playtest/desempenho**: declarados como pendentes no artigo; não
  transformar em resultado.

## Diagramas

Os dois diagramas (organização agêntica e pipeline) são TikZ vetorial embutido
em `sections/methodology.tex`, conforme diretriz da skill (Mermaid apenas
para documentação).