# MODELING_GUIDE.md — Padrões de modelagem 3D

## Convenções de espaço e escala

| Item | Convenção |
|---|---|
| Eixo para cima | +Z (Blender) |
| Frente do modelo | -Y (Blender) → exportado como -Z (glTF/Godot) |
| Direita | +X |
| Escala | 1 unidade = 1 metro |
| Origem | Centro geométrico da peça (na base para props de chão) |
| Shading | Flat (low-poly premium) |
| Transformações | Aplicadas antes da exportação |

## Materiais

- Um material PBR por função visual, nome prefixado `rr_` (ex.: `rr_orange`, `rr_glow_cyan`).
- Emissivos usados para luzes de navegação, núcleos de chefe, neon e coletáveis
  (`Emission Color` + `Emission Strength` exportados via glTF).
- Transparência (canopy) via `Alpha < 1.0`; o exportador glTF gera `alphaMode: BLEND`.
- Reutilização obrigatória: materiais criados uma única vez por execução do script
  (cache em `MAT_CACHE`), evitando duplicatas no GLB.

## Pipeline Blender → Godot

```bash
# 1. Gerar/regenerar assets (34 GLB, determinístico por seed)
blender --background --python tools/build_assets.py

# 2. Importar no Godot (editor; headless nem sempre conclui neste host — ver handoff)
godot4 --path . --import        # ou abrir o editor uma vez
```

- Formato de troca: **glTF 2.0 binário (.glb)**, exportado com `use_selection`,
  `export_yup` e `export_apply`.
- Um GLB por ativo, nomeado igual ao objeto (`raptor_x.glb`, `terrain_jungle.glb`...).
- Fontes `.blend`: hoje a fonte autoritativa é `tools/build_assets.py` (reproduzível);
  `.blend` editáveis futuros devem ser salvos em `assets/3d/source/` e **nunca**
  sobrescrever aprovados sem controle de versão.

## Critérios de qualidade (gate de aceitação de um ativo)

1. Silhueta legível a ~10 m de câmera; sem geometria interna desnecessária.
2. Polígonos controlados: props < 400 tris; chefes < 5 000 tris.
3. Materiais reutilizáveis; nada de material "sem acabamento" como versão final.
4. Normais corrigidas (`recalc_face_normals`) e faces planas.
5. Coerência com a Art Bible: paleta por bioma em `docs/memorial-game.md` §2.2.
6. Teste de importação no Godot sem erros de console antes de integrar à cena.
7. Ficha técnica no `ART_ASSETS.md` (categoria, uso, estado de validação).

## Terreno dos biomas

`terrain_<bioma>.glb` é uma faixa 120×80 m com:
- leito do rio recavado em |x| < 9.5 m (y ≈ -1.8 m);
- margens planas em y ≈ 2.4 m entre 13 m e 30 m (faixa de decoração do jogo);
- colinas além de 30 m para profundidade de fundo.

Isso permite que `scripts/level/chunk.gd` disperse vegetação/estruturas em
|x| ∈ [13.5, 46] com altura fixa, mantendo o canal de jogo livre de props.

## Renderizações de referência

Turntables/thumbnails **PENDENTE**: requerem contexto OpenGL/EEVEE, indisponível em
headless puro neste host; executar no editor ou com GPU quando disponível.