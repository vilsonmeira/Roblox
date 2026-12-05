# Aventura do Davi Gael — Roblox

Projeto Roblox importável pelo Roblox Studio usando Rojo.

## Requisitos
- Roblox Studio instalado.
- Rojo instalado no computador (CLI) para gerar o arquivo de projeto.

## Gerar o lugar Roblox
Na pasta raiz deste repositório, execute:

```bash
rojo build -o AventuraDaviGael.rbxlx
```

Abra `AventuraDaviGael.rbxlx` no Roblox Studio e pressione **Play** para testar.

## Estrutura
- `default.project.json`: mapeia os scripts para os serviços Roblox.
- `src/ServerScriptService/AventuraDavi.server.lua`: cria o mapa, plataformas, lava, estrelas, checkpoints, placar e chegada.
- `src/StarterPlayer/StarterPlayerScripts/HUD.client.lua`: cria a interface de estrelas e vitórias.

## Controles
Use WASD ou as setas para andar, Espaço para pular. No celular, use os controles móveis padrão do Roblox.

## Publicar
Depois de testar no Studio, use **File > Publish to Roblox** e escolha o nome da experiência. A publicação exige entrar na conta Roblox do criador. O repositório não publica automaticamente uma experiência na plataforma Roblox.

## Observação
O avatar é o avatar Roblox do jogador. Não enviamos a foto pessoal usada como referência para o jogo.
