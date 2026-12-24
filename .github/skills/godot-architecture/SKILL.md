---
name: godot-architecture
description: Projete e evolua uma arquitetura enxuta para Godot 4. Use para cenas, nós, Resources, signals, autoloads, propriedade de estado, persistência e limites entre sistemas.
---

# Arquitetura Godot

## Missão e acionamento
Manter a arquitetura simples, testável e alinhada ao projeto real. Acione para decisões entre cenas/sistemas ou mudanças estruturais.

## Entradas e autoridade
Inspecione `project.godot`, cenas, scripts, testes e versão do projeto antes de recomendar mudanças sensíveis à versão. Godot 4.5 está instalado no ambiente, mas não foi encontrado projeto; não assuma que essa é a versão-alvo. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Rastreie propriedade atual e fluxo de chamadas; mantenha padrões existentes, salvo problema comprovado.
2. Atribua cada estado a um único responsável. Use cenas/nós para composição, Resources para dados autorais, signals para eventos desacoplados e autoloads apenas para serviços realmente globais.
3. Defina ciclo de vida, ordem de inicialização, referências, erros, persistência e pontos de teste antes de alterar a estrutura.
4. Separe gameplay, apresentação e configuração quando reduzir acoplamento; evite frameworks especulativos e estado duplicado.
5. Confira documentação oficial da versão exata antes de usar APIs dependentes de versão.

## Entregas e critérios de aceite
Apresente decisão ou diagrama conciso quando útil, arquivos afetados e migração. Aceite a mudança quando a propriedade for explícita, callers existentes permanecerem coerentes e cenas/testes puderem ser verificados.

## Limites e colaboração
Não crie estrutura, autoload, abstração ou migração sem necessidade confirmada no workspace. Preserve cenas e assets autorais. Coordene scripts com `gdscript-engineering`, comportamento com `godot-gameplay` e testes arquiteturais com `game-testing`.
