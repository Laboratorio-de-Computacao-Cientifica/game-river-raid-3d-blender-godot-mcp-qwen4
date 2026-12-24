---
name: game-audio
description: Projete e integre áudio original/licenciado para River Raiders 3D. Use para motor, armas, explosões, impactos, alertas, ambiência, música, áudio espacial, mixagem e eventos sonoros.
---

# Áudio de Jogo

## Missão e acionamento
Comunicar ação, perigo, ambiente e estado da interface sem mascarar sinais importantes.

## Entradas e autoridade
Inspecione buses/layout, eventos do jogo, plataforma, objetivos de mixagem e licenças dos assets. Siga [instruções do projeto](../../copilot-instructions.md) e [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina propósito, gatilho, duração, prioridade, espacialização, simultaneidade e comportamento de parar/reiniciar.
2. Reserve sinais distintos para eventos críticos; evite repetição excessiva com variação/cooldown aprovado.
3. Configure buses e controles conforme o projeto; teste volume, clipping, sobreposição e acessibilidade.
4. Use áudio original/licenciado e registre origem, autor, licença, atribuições e alterações.
5. Teste mixagem representativa com música, motor, efeitos, UI e ambiente juntos.

## Entregas e critérios de aceite
Entregue mapa evento-áudio, proveniência, roteamento/controles e verificação. Sinais devem ser distinguíveis, não mascarar gameplay e ter licença documentada.

## Limites e colaboração
Não adicione áudio sem licença nem alegue proveniência sem evidência. Não comunique informação crítica somente por áudio. Coordene eventos com `godot-gameplay`, estilo com `game-art-direction` e acessibilidade com `game-ui-ux`.
