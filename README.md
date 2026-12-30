# PokeIdle Online Native Nim Bot (Zero-GC & Ultra-Light)

Bot autônomo de alta performance para o jogo **PokeIdle.io**, reescrito em **Nim 2.2** com gerenciamento de memória ORC (`--mm:orc`), consumo ultra-baixo de RAM (< 10MB) e 100% de paridade com as versões em Go e Rust.

## Funcionalidades
- **Conexão WebSocket Nativa**: Handshake hello, keepalive ping e dispatch de intents.
- **Configuração de Economia**: Venda automática de loot, bloqueio de shiny/P5/Nota 9 e resgate de passe.
- **Masmorra Mística e Ginásios**: Automação de captura de lendários caídos e desafios elementais.
- **Furtividade Anti-Detecção**: Jitter orgânico contínuo em todos os loops e pausas de pacing humano.
- **Dashboard e API HTTP**: Endpoint `/api/status` na porta 3006 com métricas em tempo real.

## Compilação

### Linux (Cross-compilação com Zig):
```bash
nim c --os:linux --cpu:amd64 --gcc.exe:zigcc-linux-gnu.bat --gcc.linkerexe:zigcc-linux-gnu.bat -d:ssl -d:release -o:bot-pokeidle-linux-nim main.nim
```

### Windows:
```bash
nim c -d:ssl -d:release -o:bot-pokeidle-nim.exe main.nim
```

## Mini IA especialista neste programa

Este programa tem uma mini IA dentro dele (`mini_ia.nim`), especialista somente nele: nao conversa, nao sabe do mundo e nao muda nenhuma regra do programa. Ela le medidas internas e ajusta o intervalo do ticker de console (log), dentro do limite 2000..30000 ms (padrao 4000 sem dados, comportamento atual preservado). Pesos ternarios -1/0/+1 (1,58 bit, empacotados 5 por byte), inferencia por soma/subtracao e aprendizado com o resultado do ajuste (`registrarResultado`). Teste: `nim c --mm:orc -d:release -r testar_mini_ia.nim`.

Log persistente da mini IA: cada aprendizado (`registrarResultado`) anexa uma linha legivel em `mini_ia.log` no diretorio de trabalho, no formato `ts=<epoch> entradas=<csv normalizado> ajuste=<saida> resultado=bom|ruim pesos=<hex ternario> sombra=<csv>`, sem segredo nem dado de conta. Ao iniciar, ela rele a ultima linha valida e retoma pesos e sombra, entao nao perde o que coletou ao reiniciar; apagar `mini_ia.log` zera o aprendizado. O caminho e parametrizavel em `novaMiniIaPokeIdle(caminho)` e `""` desliga o log.
