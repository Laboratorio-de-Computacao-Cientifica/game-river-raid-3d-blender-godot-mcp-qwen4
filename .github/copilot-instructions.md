# River Raiders 3D — Instruções globais

## Contexto
River Raiders 3D é um jogo arcade original de voo e combate em corredores fluviais, planejado para Godot 4.x, GDScript e Blender. Raptor-X e os cinco biomas descritos em `docs/memorial-game.md` são referências do brief; trate detalhes ainda não aprovados como propostas. Não reproduza assets, mapas, músicas ou personagens protegidos.

## Idioma e organização
- Documentação voltada à equipe: português brasileiro. Código, identificadores, nomes técnicos e comentários de API: inglês, salvo convenção existente.
- Respeite a estrutura atual; não crie estrutura Godot presumida enquanto não houver `project.godot`.
- Preserve fontes `.blend`, assets aprovados e documentos existentes; confira `git status` e `git diff` antes de editar.

## Autoridade e aprovação
Use esta ordem: decisões aprovadas pelo responsável; especificações aprovadas; Art Bible/Asset Bible e arquitetura aprovadas; memoriais e instruções gerais; Skills; hipóteses. Os memoriais são brief de planejamento, não aprovação automática. Diante de conflito, registre a divergência e peça decisão; não altere regra aprovada silenciosamente.

## Engenharia e validação
- Inspecione o estado real do workspace, versão e callers antes de editar; faça mudanças cirúrgicas e mantenha chamadas, testes e documentação relacionados consistentes.
- Verifique APIs com a documentação oficial correspondente à versão do projeto. Não assuma a versão instalada como versão-alvo.
- Execute a menor validação relevante disponível e informe comandos e evidências. Ausência de teste/ambiente é `PENDENTE`, nunca `PASS`.
- Não invente capacidade de Godot, Blender ou MCP; não afirme execução, exportação ou validação que não ocorreu.

## Proteção e escopo
Não apague arquivos existentes, sobrescreva assets aprovados, altere configuração global, instale dependências, publique, faça push ou crie commits sem autorização. Não execute scripts destrutivos contra conteúdo desconhecido.

## MCP e Skills
Descubra as ferramentas e parâmetros MCP disponíveis na sessão antes de usá-los. Se indisponível, informe a limitação e proponha uma alternativa sem alegar sucesso. Skills especializadas estão em `.github/skills/`; consulte [o catálogo](skills/SKILLS_CATALOG.md) e carregue somente as necessárias. Mantenha regras globais aqui e detalhes técnicos dentro das Skills.
