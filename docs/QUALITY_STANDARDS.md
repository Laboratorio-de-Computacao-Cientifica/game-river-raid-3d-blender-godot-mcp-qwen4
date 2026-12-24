# Padrões de qualidade — River Raiders 3D

## Estado conhecido
- O memorial define Godot 4.x, Blender, GDScript, Raptor-X e cinco biomas como visão/brief.
- No reconhecimento desta biblioteca, foi encontrado Godot `4.5.stable.official.876b29033`, mas não foi encontrado `project.godot`; portanto a versão-alvo e as APIs efetivamente usadas permanecem pendentes.
- `blender/river-raid.blend` existe. Não foi inspecionado nem alterado nesta atividade.
- Consulte [memorial-game.md](memorial-game.md) e [memorial-skills.md](memorial-skills.md); propostas dos memoriais não equivalem a decisões aprovadas.

## Engenharia
- Leia o código, cenas e callers relevantes antes de editar; mantenha alterações cirúrgicas.
- Use APIs suportadas pela versão-alvo confirmada no projeto, não apenas pela versão instalada.
- Preserve fontes e assets aprovados. Evite dependências, abstrações ou configurações globais sem necessidade e autorização.
- Erros relevantes devem ser explícitos. Não esconda falhas nem retorne sucesso falso.

## Design e conteúdo
- Mecânicas e critérios precisam ser observáveis e testáveis.
- Priorize leitura do jogador na câmera e escala reais do gameplay.
- Use conteúdo original ou devidamente licenciado; mantenha proveniência/licença de ativos externos.
- Distingua aprovado, implementado, planejado, experimental e pendente.

## Verificação
- Selecione o menor teste, build, lint ou inspeção que cobre a mudança.
- Registre comando, versão relevante, resultado e limites da verificação.
- `PASS` requer evidência observada; sem engine/projeto/hardware disponível, registre `PENDENTE`.
- Alegações de otimização exigem comparação reproduzível antes/depois no mesmo workload.
- Alegações de sucesso Blender/MCP exigem inspeção do resultado real.

## Aceitação
Uma entrega deve responder ao requisito autorizado, preservar comportamento não relacionado, atualizar documentação diretamente afetada e declarar riscos residuais. Use [Definition of Done](agentic/DEFINITION-OF-DONE.md) e [protocolo de contexto](agentic/AGENT-CONTEXT-PROTOCOL.md).
