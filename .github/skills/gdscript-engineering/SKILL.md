---
name: gdscript-engineering
description: Implemente e revise GDScript sustentável em Godot 4. Use para tipagem, signals, Resources, erros, compatibilidade de API, debugging, desempenho e documentação de APIs internas.
---

# Engenharia GDScript

## Missão e acionamento
Entregar GDScript correto e idiomático, integrado ao projeto. Acione para editar/revisar `.gd` ou responder dúvidas sobre APIs GDScript.

## Entradas e autoridade
Inspecione script, callers, cenas, configurações e testes. Confirme recursos/versão em `project.godot`; não deduza versão do projeto pelo executável instalado. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Rastreie todos os callers e identifique valores esperados, ciclo de vida, nulabilidade e efeitos colaterais.
2. Use tipos estáticos quando melhorarem segurança; signals para eventos, enums para estados finitos e Resources para dados reutilizáveis quando compatível com os padrões do projeto.
3. Trate entradas inválidas e nós ausentes explicitamente; não esconda falhas em retornos que aparentam sucesso.
4. Consulte a referência oficial da versão exata do Godot para APIs alteradas ou obsoletas.
5. Mantenha funções focadas, evite herança/per-frame desnecessários e documente contratos públicos não óbvios.
6. Execute a checagem de parse/teste mais restrita e examine os diagnósticos.

## Entregas e critérios de aceite
Entregue a mudança e uma nota sobre comportamento, callers e verificação. Aceite quando o script compilar para a versão-alvo, comportamento tiver teste/checagem reproduzível e APIs/cenas não relacionadas permanecerem intactas.

## Limites e colaboração
Não invente métodos, suprima erros para passar testes nem adicione framework para um único script. Coordene propriedade de sistemas com `godot-architecture`, semântica com `godot-gameplay` e cobertura com `game-testing`.
