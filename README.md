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
