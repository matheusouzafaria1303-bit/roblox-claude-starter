---
name: playtest
description: Testar no Roblox Studio uma feature que acabou de ser feita — entrar no Play, simular teclado/mouse, conferir valores no servidor e no cliente, ler o Output e tirar print. Use ao fim de cada etapa de construção ou quando o usuário pedir para testar/verificar.
---

# Playtest de uma etapa

Objetivo: provar que a feature funciona **no jogo rodando**, não só que o script foi criado.

## Passos

1. **Antes do Play** — confira que os scripts existem (`search_game_tree` com `keywords`).
2. **Entrar no Play** — `start_stop_play(is_start: true)`.
3. **Esperar carregar** — no primeiro `execute_luau` em `Server`, comece com `task.wait(3)` e confira se o jogador existe e se os dados carregaram (ex.: `leaderstats`).
4. **Preparar o cenário** pelo servidor, quando precisar acelerar: setar valores (força, moedas) ou teleportar com `Character:PivotTo(...)`.
   - Depois de teleportar, confirme a posição pelo `Client` antes de testar algo que depende de distância.
5. **Agir como o jogador** — use input de verdade sempre que possível:
   - Teclas: `user_keyboard_input` (`keyPress`; para prompts com segurar, `keyDown` → `wait` → `keyUp`).
   - Botões de UI: `user_mouse_input` com `moveTo` + `instance_path` (ex.: `LocalPlayer.PlayerGui.HUD.TrainButton`). Dê `Name` estável para botões criados por script, para poder clicar neles.
   - Respeite os cooldowns do servidor entre ações (deixe `wait` de ~350 ms).
6. **Conferir o resultado** com números esperados escritos no próprio teste, por exemplo:
   `"3 treinos: S=" .. valor .. " (esperado 3)"`.
   Teste o caminho feliz **e** o de erro (sem moedas, sem força, item que não tem).
7. **Anti-trapaça** quando a feature usa Remotes: pelo `Client`, dispare a Remote várias vezes seguidas e com argumentos inválidos; confirme no `Server` que nada passou do permitido.
8. **Ler o Output** — `get_console_output`. Qualquer erro ou warning novo precisa ser explicado ou corrigido.
9. **Ver** — `screen_capture` para checar UI e posicionamento. Prints em modo Edit aceitam `camera_position` e `look_at_position`.
10. **Salvamento** (se a feature salva dados): parar o Play, entrar de novo e conferir que os valores voltaram.
11. **Limpar** — zere os dados de teste do jogador pelo `Server` (eles seriam salvos no DataStore) e remova Parts de teste criadas.
12. **Sair** — `start_stop_play(is_start: false)`.

## Lembretes

- Mudanças feitas durante o Play **somem** ao parar. Correções definitivas vão no modo `Edit`.
- Se algo não aparece (prompt, UI), isole: crie um caso mínimo em outro lugar para ver se o problema é do local ou da configuração.
- Reporte ao usuário uma tabela curta: teste → resultado (✅/❌), e diga o que não foi testado.
