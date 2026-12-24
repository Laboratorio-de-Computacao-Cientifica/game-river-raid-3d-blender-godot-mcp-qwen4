# Modelo operacional dos agentes

## Objetivo

Organizar especialistas virtuais para planejar, implementar e validar o River Raiders 3D sem substituir a autoridade do responsável pelo projeto.

## Hierarquia

1. Decisões aprovadas pelo responsável.
2. Especificações aprovadas.
3. Art Bible, Asset Bible e arquitetura aprovadas.
4. Instruções globais e Skills.
5. Briefs e propostas não aprovadas.

## Coordenação

O `River Raiders Producer` seleciona somente os especialistas necessários. Especialistas podem ser usados diretamente para tarefas delimitadas, mas não devem assumir coordenação ampla sem delegação explícita.

```mermaid
flowchart TD
    U[Responsavel pelo projeto] --> P[River Raiders Producer]
    P --> GD[Game Designer]
    P --> TA[Technical Architect]
    P --> GP[Gameplay Programmer]
    P --> AI[Combat AI Engineer]
    P --> AD[Art Director]
    P --> BT[Blender Technical Artist]
    P --> WL[World and Level Designer]
    P --> UX[UI UX Designer]
    P --> VA[VFX and Audio Artist]
    P --> QA[QA and Performance Engineer]
    P --> DC[Documentation Curator]
```

## Entrada da tarefa

Todo agente deve confirmar objetivo, resultado esperado, restrições, arquivos relacionados, decisões aprovadas e critérios de aceitação antes de alterar o projeto.

## Execução

- Trabalhar em escopo delimitado.
- Ler callers, testes e documentação associados.
- Usar somente Skills pertinentes.
- Preservar arquivos-fonte e decisões aprovadas.
- Registrar limitações e pendências.
- Entregar evidência verificável.

## Revisão entre especialidades

- Movimentação: Gameplay Programmer, Game Designer e QA.
- IA: Combat AI Engineer, Gameplay Programmer e QA.
- Assets: Art Director, Blender Technical Artist e QA.
- Biomas: World and Level Designer, Art Director e QA.
- HUD: UI/UX Designer, Gameplay Programmer e QA.
- Arquitetura: Technical Architect e agente consumidor afetado.

## Segurança

Não fazer commits, push, publicação, exclusão, substituição de assets aprovados, instalação de dependências ou mudanças estruturais sem autorização. O usuário permanece como autoridade final.
