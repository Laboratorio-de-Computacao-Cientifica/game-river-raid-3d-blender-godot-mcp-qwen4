# Governança das Agent Skills

## Objetivo
Manter Skills úteis, especializadas, compatíveis com o estado real do River Raiders 3D e subordinadas às decisões aprovadas. O índice canônico é [.github/skills/SKILLS_CATALOG.md](../.github/skills/SKILLS_CATALOG.md).

## Hierarquia de autoridade
1. Decisão explicitamente aprovada pelo responsável.
2. Especificação aprovada (GDD e documentos de design/arte/arquitetura).
3. Convenções e padrões aprovados do projeto.
4. Instruções globais do Copilot e Skills.
5. Briefs, hipóteses e propostas não aprovadas.

Em caso de conflito, registre o documento e a regra conflitante, pare a alteração dependente e solicite uma decisão. Uma Skill não aprova a própria proposta.

## Criar ou atualizar
1. Inspecione o workspace, instruções aplicáveis e catálogo; procure uma Skill existente com responsabilidade equivalente.
2. Defina missão, acionadores e limites; divida responsabilidades somente quando houver trabalhos distintos.
3. Atualize o `SKILL.md` do diretório correspondente; preserve frontmatter reconhecido (`name`, `description`) e mantenha o nome idêntico ao diretório.
4. Inclua referências ou exemplos apenas se forem necessários para executar tarefas frequentes; não crie arquivos ou diretórios vazios.
5. Atualize catálogo e instruções globais apenas quando a descoberta/coordenação global realmente mudar.
6. Registre motivo de versão: `MAJOR` por mudança incompatível de responsabilidade/contrato, `MINOR` por procedimento/capacidade nova, `PATCH` por correção editorial ou de metadados.

## Revisão
Revise acionadores, fronteiras, autoridade, segurança, precisão das ferramentas/APIs, clareza dos procedimentos, critérios observáveis, links e duplicação com outras Skills. Requisitos específicos vivem na Skill; regras transversais ficam em [copilot-instructions.md](../.github/copilot-instructions.md).

## Validação e evidência
- Verifique que o diretório e `name` coincidem e que `description` é acionável.
- Verifique sintaxe básica do frontmatter e links relativos existentes.
- Confirme que não há arquivos auxiliares vazios ou não referenciados.
- Para instruções dependentes de engine, addon, MCP ou ferramenta de teste, valide disponibilidade e versão no ambiente real; caso não seja possível, marque como pendente.
- Não confunda validação estrutural com confirmação de carregamento pelo Copilot. Registre a limitação.

## Descontinuação
Antes de remover uma Skill, confira o catálogo e agentes consumidores, marque sucessora e migração, preserve a história conforme política Git e obtenha aprovação. Não apague conteúdo ou arquivos por iniciativa própria.

## Revisão periódica
Reavalie quando mudar o projeto Godot, o pipeline Blender, as instruções globais ou uma decisão aprovada. Mantenha o catálogo e o relatório de implementação coerentes; não aumente versões sem motivo documentado.
