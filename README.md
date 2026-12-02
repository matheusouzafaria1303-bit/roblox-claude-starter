# roblox-claude-starter

Crie jogos no **Roblox Studio** conversando com o **Claude Code**, em português.

Você descreve o jogo; o Claude planeja com você, cria os scripts, monta o mapa, gera modelos 3D e testa tudo
direto no Studio pelo **servidor MCP oficial do Roblox**. Este repositório traz as instruções (`CLAUDE.md`)
e as skills que fazem o Claude trabalhar de forma organizada e segura, mais um jogo de exemplo.

> ⚠️ Projeto da comunidade, sem vínculo com a Roblox Corporation ou a Anthropic.

---

## O que você precisa

- **Windows 10/11** ou **macOS**
- **Roblox Studio** instalado e logado — <https://create.roblox.com/>
- **Claude Code** com uma conta Claude (plano pago) — <https://code.claude.com/docs/en/quickstart>
- **Git** (para clonar este repositório)

## Passo a passo

### 1. Instalar o Claude Code

Windows (PowerShell):

```powershell
irm https://claude.ai/install.ps1 | iex
```

macOS / Linux: veja o comando na [documentação oficial](https://code.claude.com/docs/en/quickstart).

Feche e abra o terminal, depois confira:

```powershell
claude --version
```

### 2. Ligar o MCP no Roblox Studio

O Studio já vem com o servidor MCP. Você só precisa ligar:

1. Abra o Roblox Studio e abra (ou crie) um place.
2. Abra o painel **Assistente** (Assistant).
3. Clique em **…** → **Gerenciar Servidores MCP** (Manage MCP Servers).
4. Ligue **Ativar Studio como servidor MCP** (Enable Studio as MCP server).
5. Em **Conexão rápida** (Quick connect), ligue **Claude Code**.
6. Reinicie o Studio se o Claude Code não aparecer na lista.

No canto de baixo do Studio deve aparecer **MCP Ready**.
Documentação oficial: <https://create.roblox.com/docs/studio/mcp>

<details>
<summary>Plano B: o Quick connect não funcionou</summary>

Depois de ligar **Ativar Studio como servidor MCP**, registre o servidor manualmente.

Windows (PowerShell):

```powershell
claude mcp add -s user --transport stdio Roblox_Studio -- cmd.exe /c "%LOCALAPPDATA%\Roblox\mcp.bat"
```

macOS:

```bash
claude mcp add -s user --transport stdio Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP
```

Confira com `claude mcp list` — deve aparecer `Roblox_Studio ... ✓ Connected` com o Studio aberto.
Os caminhos acima vêm da documentação do Roblox; se o seu Studio estiver instalado em outro lugar, ajuste.
</details>

### 3. Clonar este repositório e abrir o Claude

```powershell
git clone https://github.com/matheusouzafaria1303-bit/roblox-claude-starter.git
```

```powershell
cd roblox-claude-starter
```

```powershell
claude
```

Ao abrir dentro desta pasta, o Claude lê o `CLAUDE.md` e as skills automaticamente.

### 4. Testar a conexão

Com o Studio aberto num place, peça:

> lista os studios conectados e o que tem no Workspace

Se o Claude responder com o nome do seu place, está tudo pronto.

### 5. Criar seu jogo

Exemplos de pedidos:

> quero criar um simulador de minerar cristais

> adiciona um sistema de pets no meu jogo

> faz um obby de 10 fases com checkpoints

O Claude vai **fazer perguntas e propor um plano antes de construir**. Aprove, e ele constrói etapa por etapa,
testando cada uma no Play.

---

## Coisas que só você pode fazer

O Claude vai pedir quando precisar:

- **Salvar o jogo:** Arquivo → **Salvar no Roblox**. O que o Claude cria só fica guardado quando você salva.
- **DataStore (salvar progresso dos jogadores):** o place precisa estar publicado e você precisa ligar
  Arquivo → **Configurações da experiência** → **Segurança** → **Ativar acesso do Studio aos serviços de API**.
  Não deixe isso ligado no jogo que já tem jogadores de verdade: os testes no Studio mexem nos dados reais.
  O ideal é testar numa cópia do jogo.
- **Permissões do MCP:** em **Configurações do Assistente → Permissões MCP** você escolhe o que o Claude pode
  fazer sem pedir (ver o jogo, editar o jogo...). O place precisa estar salvo no Roblox para mexer nisso.
- **Gamepasses, produtos, publicar o jogo:** o Claude sempre pergunta antes. Gamepasses não podem ser apagados.

## O que tem aqui

```
CLAUDE.md                     instruções que o Claude segue neste projeto
.claude/skills/novo-jogo/     planejar um jogo ou feature antes de construir
.claude/skills/playtest/      testar cada etapa no Play
exemplo/simulador-forca/      scripts de um simulador de força completo
```

### Jogo de exemplo: simulador de força

Feito inteiro com este fluxo: treinar (teclado, botão, controle e celular), zonas com requisito de força,
rebirth, chefes com prêmio em moedas, loja de upgrades e ferramentas, e progresso salvo no DataStore.
Só os scripts estão no repo (o mapa e os modelos 3D ficam no place). Veja `exemplo/simulador-forca/README.md`.

## Segurança

- Um cliente MCP conectado pode **ler e alterar qualquer place aberto** no Studio. Conecte só clientes em que confia.
- O `CLAUDE.md` manda o Claude colocar todo item da Toolbox em quarentena e remover scripts que não foram pedidos,
  porque modelos da Toolbox podem trazer scripts maliciosos.
- Modelos gerados por IA no Studio são publicados como assets na sua conta.

## Problemas comuns

| Sintoma | O que fazer |
|---|---|
| Claude diz que não tem ferramentas do Roblox | Ligue o MCP no Studio (passo 2) e reinicie o `claude`. |
| `claude mcp list` mostra `Roblox_Studio ... Failed to connect` | Abra o Studio com um place aberto e confira se **MCP Ready** aparece. |
| `Place is not open` | Abra um place no Studio. |
| `StudioAccessToApisNotAllowed` | Publique o place e ligue o acesso às APIs (seção acima). |
| "Não foi possível abrir o local... Falha ao obter informações do local" | Saia da conta no Studio, feche pelo Gerenciador de Tarefas e entre de novo. |

## Licença

MIT — veja `LICENSE`.
