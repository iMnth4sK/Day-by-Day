# Day by Day — Diário de desenvolvimento

Registro do que foi implementado, do que foi verificado, dos problemas encontrados e do que falta.

**Regra deste diário:** nada é marcado como "testado" sem ter sido executado no Godot. Neste ambiente não há Godot, então as alterações abaixo foram verificadas por leitura de código e por um verificador de referências (caminhos `res://` e UIDs). A execução no editor é feita pelo desenvolvedor.

## Entrega 1 — A Primeira Manhã: casa e rua (2026-12-30)

Branch `claude/primeira-manha` (a partir de `claude/migracao-interactable`). **Escrito sem acesso ao Godot** (a conexão com o editor falhou nesta sessão): nada abaixo foi executado, só conferido por leitura e por verificação de referências.

### Perspectiva: Top-Down 3/4 (decidida pelo autor)
Convenções que valem para todo cenário daqui em diante:
- A raiz de cada mapa é um `Node2D` com `y_sort_enabled`. Quem tem Y maior é desenhado na frente.
- A **origem** de um objeto é o seu ponto de ordenação. A base no chão fica 8 px abaixo da origem (`BlocoProvisorio.ANCORA`), calculado a partir da colisão do jogador (20x12 a 13 px abaixo da origem).
- Colisão só na **pegada** (a base), nunca no sprite inteiro; assim o jogador passa atrás de árvores, móveis e paredes do fundo.
- Chão e tapetes usam `z_index` negativo (fora da ordenação por Y). Fundo preto em `z_index = -100`.
- Parede do fundo (norte) mostra a face; paredes laterais e sul aparecem só como faixa (corte da casa).
- A câmera é limitada por `LimitesDaCamera` em cada cena.
- Portas são gatilhos que usam `SceneManager.change_scene(cena, spawn_id)`. O SpawnPoint de destino precisa ficar **fora** do gatilho, senão o jogador volta na hora.

### Implementado
| # | Mudança | Arquivos |
|---|---------|----------|
| 1 | Ferramentas de graybox: `BlocoProvisorio` (@tool; desenha topo e frente, colisão na pegada), `Porta` (@tool), `LimitesDaCamera` | `Scripts/Mundo/*` |
| 2 | **Sala/cozinha** (384x256): geladeira, bancada, mesa com 4 cadeiras, estante, sofá, mesinha, tapete; portas para o Quarto e para a Rua; `Pontos/` com Marker2D para as rotinas futuras | `Scenes/Comodos/Sala.tscn` |
| 3 | **Rua** (960x400): casa do jogador, padaria e casa do vizinho (portas fechadas), cercas, calçadas, árvores, banco, postes, limites do mapa; placa "Praça (próxima entrega)" | `Scenes/Mundo/rua_vila.tscn` |
| 4 | Quarto conectado à sala (`PortaSala` e `SpawnDaSala`); removidas as duas `Area2D` de teste "Interagir" | `Scenes/Comodos/Quarto.tscn` |

Fluxo: Quarto → (porta sul) → Sala (spawn `do_quarto`) → (porta sul) → Rua (spawn `porta_casa`) e o caminho inverso (spawns `da_rua`, `da_sala`).

### Todo o visual é provisório
Cores neutras e rótulos de texto, **sem direção de arte**. Quando os tilesets e sprites chegarem: cada `BlocoProvisorio` vira `Sprite2D`/TileMapLayer na mesma posição e com a mesma pegada de colisão; `Porta.mostrar_area` desliga o gatilho visível.

### Verificado (por leitura/ferramenta)
- Todos os caminhos `res://` e UIDs resolvem; nos três `.tscn` tocados não há ExtResource/SubResource sem definição, nem pai de nó inexistente.
- Os spawns de chegada ficam fora das áreas das portas (conferido pelas coordenadas).

### NÃO verificado (precisa rodar no Godot)
- Que os scripts `@tool` compilam sem erro e que os blocos aparecem no editor 2D.
- Roteiro: abrir `Quarto.tscn` e andar até a porta sul → Sala; atravessar a sala e sair pela porta sul → Rua; entrar na casa; voltar ao Quarto. Conferir: fade, posição e direção de chegada, ausência de "quique" na porta, colisões (paredes, mesa, sofá, árvores, cercas), passar atrás/na frente de objetos (árvores, postes, banco), limites da câmera, e que dormir/salvar/Continuar funcionam em cada cena.
- Console sem erros ao entrar em cada cena (os `.uid` dos scripts novos serão gerados pelo Godot; commitar).

### Problemas conhecidos / observações
- O jogador está com escala 1,77x no `player.tscn` e o NPC em 1x: tamanhos inconsistentes. Não alterei; resolver quando a arte dos personagens for definida.
- `portal_teste.tscn/.gd` e `principal.tscn` seguem no projeto sem uso pelo Quarto; limpar depois.

## Etapa 2b — Migração para o Interactable (2026-12-24)

Branch `claude/migracao-interactable` (empilhada sobre `claude/etapa-2-fundacao`). Um commit por passo.

### Implementado
| # | Mudança | Arquivos |
|---|---------|----------|
| 0 | `priority` volta a ser `priority` (a declaração `Priority` não batia com as leituras `item.priority`) | `Interactable.gd` |
| 1 | `SceneManager.change_scene(path, spawn_id, fade_time, persist=true)`; com `persist=false` não grava `cena_atual` nem zera a posição | `SceneManager.gd` |
| 2 | `OnOffLight` estende `Interactable`; foco usa o centro da `CollisionShape2D` (nas luzes do Quarto o Area2D está na origem e a forma deslocada, o que empataria a distância) | `OnOffLight.gd`, `Interactable.gd` |
| 3 | `InteractionArea` do NPC é um `Interactable` (aviso `[E]` desligado: o balão já avisa); mesmos balões, `npc_conversa_concluida`, `save_game` e esconder diálogo ao sair | `NPC.tscn`, `character_body_2d.gd` |
| 4 | `Cama` estende `Interactable`; "Não" cancela sem avançar o tempo; sair da área fecha a UI; uma confirmação = um sono; cena e `PontoDeitar` preservados nas duas transições (`persist=false`) | `Cama.gd`, `cama.tscn`, `tela_resumo.gd` |

### Verificado
- Todos os caminhos `res://` e UIDs resolvem (0 quebrados).
- Por leitura: com 2+ interativos ao alcance, o acesso `item.priority` falhava em tempo de execução (item sem tipo); agora a propriedade existe.

### NÃO verificado (precisa rodar no Godot; não há Godot neste ambiente)
- Roteiro de testes na seção 2 do documento de propostas, incluindo: luzes próximas acendendo uma de cada vez; NPC (balão, fala, save, sair da área); cama (Sim, Não, sair da área, duplo clique, acordar no `PontoDeitar` na mesma cena); Continuar depois de dormir.

### Comportamentos que mudam (intencionais)
- Só o interativo em foco responde ao E (antes, luz e NPC no mesmo alcance respondiam juntos).
- As luzes passam a mostrar o aviso "[E] Luz"; a cama, "[E] Dormir".
- Dormir agora tem fade na ida e na volta.

## Etapa 2 — Fundação (2026-12-08)

Branch `claude/etapa-2-fundacao`, empilhada sobre `claude/etapa-1-estabilizacao`. Só infraestrutura: nenhum sistema que já funcionava foi substituído e nenhuma regra de gameplay foi decidida.

### Implementado
| Sistema | O que faz | Arquivos |
|---------|-----------|----------|
| Transição entre cenas | `SceneManager.change_scene(path, spawn_id)`: fade, input bloqueado durante a troca, grava `cena_atual` | `Scripts/singletons/SceneManager.gd` (autoload) |
| Pontos de spawn | `SpawnPoint` (Marker2D com `spawn_id` e `facing`). O jogador nasce no spawn pedido > posição salva > posição do editor | `Scripts/SpawnPoint.gd`, `player.gd` |
| Portal | `portal_teste.gd` usa o SceneManager; novo export `spawn_id_destino` (vazio = comportamento antigo) | `Scripts/portal_teste.gd` |
| Persistência | `save_game` grava a cena atual sempre que o jogador está em cena (qualquer mapa) | `GameManager.gd` |
| Interação | `Interactable` (Area2D): sinal `interacted`, aviso "[E] texto", prioridade/mais próximo, bloqueado com jogo pausado ou em transição | `Scripts/Interaction/Interactable.gd` |
| Áudio | `AudioManager`: `play_music` com crossfade (bus `Musica`), `play_sfx` com pool de 8 (bus `SFX`), `stop_music` | `Scripts/singletons/AudioManager.gd` (autoload) |
| Perfil de vida | `LifeProfiles` (3 perfis) e campo `perfil_vida` no save (vazio por padrão), `get/set_life_profile` | `Scripts/Principal/LifeProfiles.gd`, `GameManager.gd` |

### Verificado (por leitura e ferramenta)
- Verificador de referências: 0 caminhos ou UIDs reais quebrados (4 avisos são exemplos dentro de comentários).
- Indentação só com tabs nos arquivos novos e alterados.
- Não foi possível obter um Godot para validar sintaxe e execução neste ambiente.

### NÃO verificado (precisa rodar no Godot)
- O projeto abre sem erros de script (atenção a `SceneManager`, `AudioManager`, `SpawnPoint`, `Interactable` e `LifeProfiles`, que são novos).
- Portal do `principal.tscn` ainda leva ao `quarto_amigo.tscn`, com fade, e o jogador aparece no lugar do editor.
- Com um `SpawnPoint` de `spawn_id` igual ao `spawn_id_destino` do portal, o jogador aparece nele.
- Salvar em outro mapa e usar Continuar volta nesse mapa.
- `Interactable` em uma cena de teste: aviso aparece, `interacted` dispara, dois sobrepostos disparam só um.
- `AudioManager.play_music("verdant_grove")` toca e o volume das Opções continua valendo.
- Ao abrir o projeto, o Godot gera arquivos `.uid` novos para os scripts: eles devem ser commitados.

### Decisões pendentes (dependem de aprovação)
- Como o perfil de vida é definido (sorteio no nascimento ou escolha do jogador) e o que cada perfil muda no jogo.
- Migrar cama, luzes e NPC para o `Interactable` (hoje seguem funcionando como estão).
- Migrar `tela_resumo` e o fluxo da cama para o `SceneManager`.

## Etapa 1 — Estabilização (2026-12-08)

**Status:** testada no Godot pelo desenvolvedor (2026-12-08), sem problemas encontrados. A lista "NÃO verificado" abaixo é o roteiro que ele seguiu.

### Implementado
| # | Correção | Arquivos |
|---|----------|----------|
| 1 | O carregamento agora abre a cena salva em `cena_atual` (com fallback para `Quarto.tscn` se o caminho não existir) | `Scripts/Main Menu/loading.gd` |
| 2 | Grupo do jogador unificado em `"Player"`. Antes o save procurava `"player"` e nunca achava o jogador no Quarto, então a posição não era salva | `GameManager.gd`, `portal_teste.gd`, `principal.tscn`, `quarto_amigo.tscn` |
| 3 | Tela de slots não quebra mais com save corrompido ou antigo (mostra "Save ilegível") | `Scripts/Principal/SaveSelect.gd` |
| 4 | Caminhos padrão inexistentes (`Scenes/Jogo principal/...`) trocados por `GameManager.START_SCENE` | `GameManager.gd`, `tela_resumo.gd` |
| 5 | NPC não esconde mais o HUD inteiro ao se afastar | `Scripts/NPC/character_body_2d.gd` |
| 6 | Jogo novo cria o arquivo do slot ao confirmar o nome (antes o save era ignorado por `game_ready` falso). Nome vazio vira "Novo Jogador" | `Scripts/Player/NomePlayer.gd` |
| 7 | Volume geral controla o bus `Master`, música controla o bus `Musica`; ambos são aplicados ao iniciar. Configurações antigas são mescladas com os padrões | `OptionsUI.gd`, `GameManager.gd` |
| 8 | Esc com o calendário aberto fecha o calendário em vez de despausar o jogo; o calendário não abre por cima do menu de pausa | `PauseUI.gd`, `calendario.gd` |
| 9 | Removidas conexões de sinal para métodos inexistentes | `MainMenu.tscn`, `DebugMeNU.tscn` |
| 10 | Pulo agora usa a ação própria `jump` (Espaço); corrida usa a ação `shift`; removido bloco duplicado em `_ready` | `player.gd`, `project.godot` |
| 11 | Menu de debug (F5) só existe em builds de desenvolvimento | `DebugManager.gd` |
| 12 | Removido `Scripts/Main Menu/SaveSelect.gd` (stub vazio, sem uso) | — |
| 13 | Comentário de ritmo do tempo corrigido (1 dia de jogo = 15 min reais) | `GameTime.gd` |

### Verificado (por leitura e ferramenta)
- Todos os caminhos `res://` e UIDs de cenas e scripts resolvem (0 quebrados).
- Nenhuma sobra dos padrões antigos (`"player"` minúsculo, `Jogo principal`, `hud.show/hide`, `is_key_pressed`).

### NÃO verificado (precisa rodar no Godot)
- Ciclo completo: Menu → Novo jogo → nome → quarto → dormir → resumo → salvar → fechar → Continuar.
- A posição do jogador é restaurada após Continuar.
- Sliders de volume do menu de opções e do menu de pausa.
- Esc/Tab com calendário e pausa.
- Console sem erros ao abrir o menu principal e o menu de debug (F5).

### Problemas conhecidos / decisões pendentes
- `ConfigManager` (autoload, `config.dat`) é código morto que duplica `GameManager.settings`. Mantido até decisão.
- Ano de 168 dias no código (21 × 8) versus 161 na nota do commit anterior. Mantido 168.
- Ritmo do dia (15 min reais) ainda não validado em design.
- `principal.tscn` e `quarto_amigo.tscn` são cenas de teste sem mapa.
- Licença: `Assets/Paid/Overworld` e o pacote Bitglow estão no repositório público. Conferir os termos.
- `transition.tscn` está duplicado (`Scenes/` e `Scenes/FadeInOut/`).

## Próximas etapas (alinhadas à visão original)
1. **Fundação:** viagem entre cenas com pontos de spawn e persistência de cena e posição; componente genérico de interação; gerenciador de áudio com música e SFX; mundo e jogador estruturados por perfil de vida.
2. **Estilos de vida:** cidade pequena, cidade grande e interior como experiências distintas (oportunidades, limites, eventos).
3. **Emoções e personalidade:** estado emocional que altera iluminação, música, diálogos, animação e atividades disponíveis; traços moldados por hábitos e experiências.
4. **NPCs:** rotinas por horário e calendário, memória de acontecimentos, relacionamentos que evoluem sem depender só de uma barra.
5. **Fases da vida:** infância, adolescência e vida adulta com atividades e responsabilidades próprias.
6. **Eventos dinâmicos** ligados a personalidade, emoções, relacionamentos, local e tempo.
7. **Acabamento:** áudio, interface, controles, exportação e limpeza de licenças.
