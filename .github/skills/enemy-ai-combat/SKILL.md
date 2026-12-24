---
name: enemy-ai-combat
description: Projete e implemente combate justo e legível contra inimigos e chefes. Use para estados de IA, patrulha, perseguição, ataques, evasão, formações, ondas, fases de chefes, dano e dificuldade.
---

# IA de Inimigos e Combate

## Missão e acionamento
Criar adversários que ensinem o jogador e tornem o combate legível, previsível e ajustável.

## Entradas e autoridade
Leia papéis aprovados, armas, movimento, dano e arquitetura atual das cenas. Se não houver GDD, use o memorial apenas como contexto provisório. Siga [padrões de qualidade](../../../docs/QUALITY_STANDARDS.md).

## Procedimento
1. Defina função, telegraph, transições, janela de ataque, vulnerabilidade, recuperação e contra-jogo.
2. Use a menor máquina de estados/estrutura suficiente e explicite valores ajustáveis.
3. Trate perda do alvo, transições inválidas, despawn, pausa, dano e ataques simultâneos.
4. Garanta que tempo de ataque e hitboxes sejam visíveis e justos na câmera/velocidade reais.
5. Teste transições determinísticas e encontros representativos; ajuste com evidências de playtest.

## Entregas e critérios de aceite
Registre estados/transições, ajustes, contra-jogo, casos-limite, testes e playtests observados. Cada ataque deve poder ser antecipado, evitado/contra-atacado e funcionar nos limites de estado.

## Limites e colaboração
Não aumente dificuldade com dano oculto ou ataques inevitáveis sobrepostos. Não introduza dificuldade adaptativa sem aprovação. Coordene balanceamento com `game-design-gdd`, scripts com `godot-gameplay`, posicionamento com `level-design-3d` e regressão com `game-testing`.
