# Exemplo: simulador de força

Scripts de um simulador de força construído com o fluxo deste repositório.
O nome de cada arquivo diz onde ele fica no Studio e que tipo de script é:

| Arquivo | Tipo no Studio | Onde fica |
|---|---|---|
| `*.server.luau` | `Script` | `ServerScriptService` |
| `*.client.luau` | `LocalScript` | `StarterPlayer/StarterPlayerScripts` |
| `*.luau` | `ModuleScript` | conforme a pasta |

## Sistemas

| Script | O que faz |
|---|---|
| `ReplicatedStorage/Shared/Config.luau` | Todos os números do jogo: zonas, chefes, rebirth, loja |
| `ServerScriptService/DataService.server.luau` | Carrega e salva o progresso (DataStore), cria `leaderstats` e atributos |
| `ServerScriptService/TrainingService.server.luau` | Valida o treino e calcula o ganho de força |
| `ServerScriptService/ZoneService.server.luau` | Descobre em que zona de treino o jogador está |
| `ServerScriptService/RebirthService.server.luau` | Rebirth: zera a força, aumenta o multiplicador |
| `ServerScriptService/BossService.server.luau` | Luta com chefes por ProximityPrompt, prêmio em moedas |
| `ServerScriptService/ShopService.server.luau` | Loja: upgrades em níveis e ferramentas equipáveis |
| `StarterPlayerScripts/ClientController.client.luau` | Input (Input Action System) e HUD |
| `StarterPlayerScripts/ShopController.client.luau` | Janela da loja |

## O que não está aqui

Os scripts esperam instâncias que foram criadas no Studio e não estão no repositório:

- `ReplicatedStorage.Remotes`: `Train`, `Rebirth`, `BossResult` (RemoteEvent) e `Shop` (RemoteFunction)
- `ReplicatedStorage.Inputs.GameplayContext`: ações `Train` (E / ButtonX / botão) e `Rebirth` (R / ButtonY / botão)
- `StarterGui.HUD`: painéis, botões `TrainButton`, `RebirthButton`, `ShopButton`, janela `ShopFrame`, `Toast`
- `Workspace.Map`: zonas (`Zones/<Id>/Pad`), chefes (`Bosses/<Id>` com `FightPrompt`), cenário
- `ServerStorage.ShopTools`: um `Tool` por ferramenta da loja

Para recriar o jogo, abra um place novo, rode `claude` na raiz deste repositório e peça:

> recria o simulador de força do exemplo neste place

O Claude usa estes scripts como base e monta o resto (Remotes, HUD, mapa) pelo MCP.
