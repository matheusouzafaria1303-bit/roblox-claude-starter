---
name: novo-jogo
description: Planejar um jogo novo ou uma feature grande no Roblox Studio antes de construir. Use quando o usuário pedir para criar um jogo, um modo de jogo, um sistema novo (loja, rebirth, pets, combate) ou disser "vamos fazer um jogo de X".
---

# Planejar antes de construir

Nunca saia criando instâncias ou scripts direto. Siga as etapas e **espere aprovação explícita** antes da etapa 4.

## 1. Entender (perguntar, com opções)

Use perguntas de múltipla escolha, com a opção recomendada primeiro. Cubra:

- **Gênero e tema** — simulador, tycoon, obby, roleplay, luta, sobrevivência... e o tema (ex.: "treinar força", "plantar e colher").
- **Escopo da 1ª versão** — protótipo jogável (1 mapa + loop principal + salvar progresso) ou jogo para publicar (várias áreas, loja, monetização).
- **Visual** — peças simples, Toolbox, modelos gerados por IA, ou mistura.
- **Monetização** — agora ou depois (gamepasses e developer products).

Se o usuário pedir "um jogo igual ao X": construa **no mesmo gênero e com mecânicas parecidas**, mas com nome, visual e conteúdo próprios. Não recrie um jogo específico.

## 2. Pesquisar (não inventar)

- `list_roblox_skills` e as skills relevantes.
- `http_get` na documentação oficial para as APIs que você vai usar (DataStoreService, ProximityPrompt, MarketplaceService...).
- Se o usuário perguntar o que dá dinheiro / o que está em alta: pesquise na web e cite as fontes com data. Deixe claro que números de receita de terceiros são estimativas.

## 3. Propor

Mostre, de forma curta:

1. **Loop do jogo** em 3–5 passos (o que o jogador faz repetidamente e por quê).
2. **Estrutura no Studio** (siga a arquitetura do `CLAUDE.md`: `Config`, `Remotes`, um `Service` por sistema, `DataService`).
3. **Decisões técnicas** que importam (o servidor valida tudo, onde ficam os números, como salva).
4. **Etapas** pequenas, cada uma testável sozinha. Exemplo de um simulador:
   1. Config + DataStore + leaderstats
   2. Ação principal + HUD
   3. Áreas / zonas com requisito
   4. Rebirth / prestígio
   5. Chefe ou objetivo
   6. Mapa e visual
   7. Playtest completo
5. **O que fica de fora** desta versão.
6. **O que o usuário precisa fazer** (ex.: salvar no Roblox, ligar acesso às APIs para o DataStore).

Termine perguntando se aprova.

## 4. Construir

Uma etapa por vez. Ao fim de cada etapa use a skill `playtest` e reporte: o que foi criado (caminhos no Studio), o que foi testado, o que ficou sem testar. Pergunte antes de seguir para a próxima etapa.
