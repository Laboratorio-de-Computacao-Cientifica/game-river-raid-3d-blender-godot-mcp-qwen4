# MODELING_GUIDE.md — Padrões de modelagem 3D

## Convenções de espaço e escala

| Item | Convenção |
|---|---|
| Eixo para cima | +Z (Blender) |
| Frente do jogador | +Y (Blender) → -Z no Godot (direção de voo) |
| Frente de inimigos/chefes | -Y (Blender) → +Z no Godot (de frente para o jogador) |
| Terreno | X = largura do rio, Y = comprimento, Z = altura |
| Direita | +X |
| Escala | 1 unidade = 1 metro |
| Origem | Centro geométrico da peça (na base para props de chão) |
| Shading | Flat (facetado estilizado) |
| Transformações | Aplicadas antes da exportação |

## Materiais

- A cor fica na camada de vértices `Col`; o material define só o acabamento:
  `rr_terrain`, `rr_matte`, `rr_foliage`, `rr_metal`, `rr_gloss`, `rr_waterfall`, `rr_foam`.
- `rr_terrain`, `rr_foliage` e `rr_waterfall` recebem shaders do Godot pelo **nome**
  (`scripts/level/art_kit.gd`); renomear no Blender exige atualizar o script.
- Emissivos `rr_glow_*` para luzes, núcleos de chefe, neon e coletáveis.
- Cores declaradas em hex sRGB e convertidas para linear por `lin()`.

## Pipeline Blender → Godot

```bash
# 1. Gerar/regenerar os 43 GLB (determinístico por seed, ~2 min)
blender --background --factory-startup --python tools/build_assets.py

# 2. Importar no Godot
godot4 --headless --path . --import
```

- Formato de troca: **glTF 2.0 binário (.glb)**, exportado com `use_selection`,
  `export_yup` e `export_apply`.
- Um GLB por ativo, nomeado igual ao objeto (`raptor_x.glb`, `terrain_jungle_0.glb`...).
- Fontes `.blend`: hoje a fonte autoritativa é `tools/build_assets.py` (reproduzível);
  `.blend` editáveis futuros devem ser salvos em `assets/3d/source/` e **nunca**
  sobrescrever aprovados sem controle de versão.

## Critérios de qualidade (gate de aceitação de um ativo)

1. Silhueta legível a ~10 m de câmera; sem geometria interna desnecessária.
2. Polígonos controlados: vegetação/rochas < 500 tris; estruturas < 1 500;
   aeronaves e chefes < 1 500; terreno < 45 000 por chunk.
3. Materiais reutilizáveis; nada de material "sem acabamento" como versão final.
4. Normais voltadas para fora e faces planas.
5. Coerência com a Art Bible: paleta por bioma em `docs/memorial-game.md` §2.2.
6. Teste de importação no Godot sem erros de console antes de integrar à cena.
7. Ficha técnica no `ART_ASSETS.md` (categoria, uso, estado de validação).

## Terreno dos biomas

`terrain_<bioma>_<0|1>.glb` é um chunk de 80 m (±65 m de largura), alternado pelo jogo:
- leito em |x| < 10 m (altura ≈ -2,2 m), encontrando a água em |x| ≈ 11,7 m;
- margem plana em `SHORE_Y` = 1,0 m entre 13,6 m e 17,6 m (mesmo valor em `chunk.gd`);
- penhascos a partir de 19 m, platôs e fundo até 65 m, já com vegetação e construções;
- ruído periódico em Y, para os chunks encaixarem sem emenda.

Invariante (testado): nenhum vértice de `rr_terrain` com |x| < 13,6 m e altura > 4 m,
pois é o corredor de voo (±10,5 m mais meia envergadura).