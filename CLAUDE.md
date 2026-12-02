# CLAUDE.md — Roblox Studio com Claude Code

Este repositório é um ponto de partida para criar jogos no **Roblox Studio** conversando com o Claude.
O Claude trabalha **direto no Studio** pelo servidor MCP oficial do Roblox (`Roblox_Studio`).
O jogo vive no place aberto no Studio; este repo guarda instruções, skills e um jogo de exemplo.

Responda ao usuário no idioma dele (padrão: português do Brasil).

## 1. Antes de tudo: conferir a conexão

1. Rode `list_roblox_studios`.
   - Lista vazia ou ferramentas `mcp__Roblox_Studio__*` ausentes → o MCP não está ligado. Mande o usuário seguir o **README** (seção "Ligar o MCP no Studio") e reiniciar a sessão do Claude. Não continue sem conexão.
   - `"state": "Place is not open"` → peça para abrir um place (Arquivo → Abrir, ou Nova experiência → Baseplate).
   - Várias instâncias → use o `name` para escolher e confirme com o usuário antes de alterar.
2. Guarde o `studio_id`. Ele muda quando o usuário reabre o place: se uma chamada falhar com "not connected", rode `list_roblox_studios` de novo.

## 2. Nunca escrever Roblox de memória

- Antes de qualquer tarefa Roblox, rode `list_roblox_skills` e carregue com `get_roblox_skill` a skill que se aplica.
- Para API, use a skill `rbx-docs-search` + `http_get` em `https://create.roblox.com/docs/...md` (sempre com `query` para economizar contexto).
- Input (teclas, botões, gamepad, toque) → skill `rbx-input-action-system` (Input Action System), não `UserInputService`/`ContextActionService`.
- Sem confirmação na documentação → diga "não confirmei" em vez de chutar nome de API.

## 3. Jogo novo ou feature grande: planejar junto

Use a skill **`novo-jogo`** (`.claude/skills/novo-jogo`). Resumo:
1. Perguntar objetivo, gênero, escopo da 1ª versão, origem do visual (Toolbox / IA / misto).
2. Propor loop do jogo, estrutura de pastas no Studio e etapas pequenas e testáveis.
3. **Esperar aprovação explícita** antes de criar qualquer coisa.
4. Construir uma etapa por vez e testar cada uma (skill **`playtest`**).

Pedidos pequenos (um ajuste, um bug simples) podem seguir direto.

## 4. Arquitetura padrão

```
ReplicatedStorage/
  Shared/Config        -- ModuleScript com TODOS os números de balanceamento
  Remotes/             -- RemoteEvents / RemoteFunctions
  Inputs/              -- InputContext > InputAction > InputBinding (Input Action System)
ServerScriptService/
  DataService          -- DataStore: carregar, autosave, PlayerRemoving, BindToClose
  <Feature>Service     -- um Script por sistema (treino, zonas, chefes, loja...)
StarterGui/HUD         -- ScreenGui
StarterPlayer/StarterPlayerScripts/
  ClientController     -- input + UI
ServerStorage/         -- modelos e ferramentas que só o servidor clona
Workspace/Map/         -- tudo que é do mapa, organizado em pastas
```

Regras:
- **O servidor decide tudo.** O cliente só pede ("treinar", "comprar X"); o servidor valida custo, distância, cooldown e aplica o resultado. Nunca confie em valores vindos do cliente.
- Toda Remote tem **cooldown por jogador** e checagem de tipo dos argumentos.
- Números de jogo (custos, multiplicadores, prêmios) só no `Config`. Nada de número mágico espalhado.
- DataStore: `pcall` em toda chamada; se o carregamento falhar, **não salve** por cima (evita apagar progresso).
- Dados que o cliente precisa ler e o servidor controla → `leaderstats` ou **atributos** no `Player` (só o servidor escreve).

## 5. Ferramentas do MCP — como usar bem

| Precisa de | Ferramenta |
|---|---|
| Criar/editar script | `multi_edit` (com `className` ao criar). Ler antes com `script_read`. |
| Criar instâncias, mover, configurar | `execute_luau` em `Edit` |
| Ver a árvore | `search_game_tree` (use `path`, `keywords`, `max_depth`) |
| Testar | `start_stop_play`, depois `execute_luau` em `Server`/`Client`, `user_keyboard_input`, `user_mouse_input`, `get_console_output`, `screen_capture` |
| Modelo 3D por IA | `generate_mesh` / `generate_procedural_model` com `async: true`, depois `wait_job_finished` |
| Asset da Toolbox | `search_asset` → `insert_asset` em **quarentena** (ver abaixo) |

`execute_luau`: código longo trava o Studio. Divida em blocos e use `task.wait()` entre eles.

## 6. Lições aprendidas (evite repetir estes erros)

- **`require` no modo Edit usa cache.** Depois de editar um ModuleScript, `require(modulo)` no `execute_luau` de Edit pode devolver a versão antiga. Use `require(modulo:Clone())`.
- **ProximityPrompt dentro do corpo de um NPC pode não aparecer.** Coloque o prompt numa Part invisível (`CanCollide=false`, `CanQuery=false`) **na frente** do NPC, alguns studs fora do corpo.
- **Terreno do template.** Places novos podem ter terreno de grama com topo em `Y=10`. Antes de posicionar spawn e chão, faça um raycast para achar a altura real do terreno.
- **Placas:** `BillboardGui` com tamanho em pixels se sobrepõe de longe e fica enorme de perto. Para placas fixas, prefira uma Part com `SurfaceGui` (`SizingMode = PixelsPerStud`). Atenção ao `Face`: a frente de uma Part é `-Z`.
- **Emojis:** alguns (ex.: 🪙) não renderizam na fonte do Roblox e viram quadrado. Prefira emojis comuns (💰 💪 ⚔).
- **DataStore no Studio** dá `StudioAccessToApisNotAllowed` até o usuário publicar o place e ligar **Arquivo → Configurações da experiência → Segurança → Ativar acesso do Studio aos serviços de API**.
- **Teleporte no playtest:** `PivotTo` no servidor às vezes não "pega" de primeira no cliente. Confirme a posição pelo `Client` antes de testar algo que depende de distância.
- O usuário pode estar mexendo no boneco durante o playtest. Se um resultado não faz sentido, confira posição e estado antes de concluir que é bug.

## 7. Segurança

- **Toolbox:** insira primeiro em `ServerStorage.Quarantine`, liste todos os descendentes e **recuse/apague qualquer `Script`, `LocalScript` ou `ModuleScript`** que você não pediu. Só então mova para o Workspace. Prefira criadores verificados (`verifiedCreatorsOnly: true`).
- **Ações que não dá para desfazer** — criar gamepass, developer product ou badge, publicar o place, mudar visibilidade do jogo, gastar Robux: explique o que vai acontecer e **espere um "sim" claro** do usuário. Gamepasses e produtos **não podem ser apagados**: crie fora de venda quando for teste.
- Gerações por IA (`generate_mesh` etc.) são publicadas como assets na conta do usuário. Avise.
- Não peça nem guarde senhas, cookies ou chaves de API.

## 8. Fechar cada etapa

1. Rodar a skill **`playtest`**: Play, exercitar a feature com input simulado, ler `get_console_output`, tirar `screen_capture`.
2. **Zerar dados de teste** do jogador antes de parar o Play (força, moedas etc.), senão ficam salvos no DataStore.
3. Parar o Play.
4. Lembrar o usuário: **Arquivo → Salvar no Roblox** (mudanças no Edit só persistem quando o place é salvo).
5. Resumir o que foi feito, o que foi testado e o que ficou sem testar.

## 9. Exemplo

`exemplo/simulador-forca/` tem o código completo de um simulador de força feito com este fluxo
(treino, zonas, rebirth, chefes, loja, DataStore). Use como referência de padrão — não copie às cegas
para outro gênero. O mapa e os modelos 3D não estão no repo, só os scripts.
