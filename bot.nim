import std/[asyncdispatch, json, strutils, times]
import types, socket, stealth

type
  BotInstance* = ref object
    config*: AccountConfig
    socket*: PokeSocketClient
    state*: PokeState
    kills*: int64
    gold*: int64
    exp*: int64
    currentLevel*: int
    running*: bool
    status*: string

proc newBotInstance*(config: AccountConfig): BotInstance =
  new(result)
  result.config = config
  let wsUrl = if config.credentials.origin.len > 0:
                let orig = config.credentials.origin
                let scheme = if orig.startsWith("https"): "wss" else: "ws"
                let host = orig.replace("https://", "").replace("http://", "").strip(chars = {'/'})
                scheme & "://" & host
              else:
                "wss://pokeidle.io"
  result.socket = newPokeSocketClient(wsUrl)
  result.kills = 0
  result.gold = 0
  result.exp = 0
  result.currentLevel = 1
  result.running = false
  result.status = "Iniciando"

proc handleInboundMessage*(self: BotInstance, raw: string) {.async.} =
  if raw.len == 0:
    return
  try:
    let msg = parseJson(raw)
    let t = msg{"t"}.getStr("")
    case t
    of "welcome":
      echo "🎉 [PokeIdle] Conectado ao PokeIdle! Inicializando automações de alto rendimento..."
      let estado = msg{"estado"}
      if estado != nil:
        self.currentLevel = estado{"level"}.getInt(1)
        self.gold = estado{"gold"}.getBiggestInt(0)
        self.exp = estado{"xp"}.getBiggestInt(0)

      # Ativa configurações de economia e automações nativas
      discard await self.socket.sendJson(%*{"t": "cliente.economia", "ativo": true})
      await pacingStep()
      discard await self.socket.sendJson(%*{
        "t": "auto.set",
        "auto_ball_sem_parar": true,
        "auto_ball_ate_capturar": false,
        "ball_ids": [1, 2, 3, 4],
        "auto_revive": true,
        "auto_potion": true
      })
      await pacingStep()
      discard await self.socket.sendJson(%*{"t": "shop.autoVendaLoot", "ativo": true, "aviso_visto": true})
      await pacingStep()
      discard await self.socket.sendJson(%*{"t": "shop.autoLockShiny", "ativo": true})
      discard await self.socket.sendJson(%*{"t": "shop.autoLockP5", "ativo": true})
      discard await self.socket.sendJson(%*{"t": "passe.resgatar"})

    of "estado":
      let estado = msg{"estado"}
      if estado != nil:
        let lvl = estado{"level"}.getInt(0)
        if lvl > 0: self.currentLevel = lvl
        let g = estado{"gold"}.getBiggestInt(0)
        if g > 0: self.gold = g
        let x = estado{"xp"}.getBiggestInt(0)
        if x > 0: self.exp = x

    of "ginasio":
      echo "🏛️ [Ginásio] Atualização de desafio de ginásio recebida."

    of "misticoCaiu":
      echo "🌌 [Masmorra Mística] Lendário caído! Arremessando Pokébola Mística..."
      discard await self.socket.sendJson(%*{"t": "mistico.capturar", "ballId": 4})

    of "sessao.renovada":
      let tok = msg{"token"}.getStr("")
      if tok.len > 0:
        echo "🔑 Sessão renovada pelo servidor: ", tok

    else:
      discard
  except CatchableError:
    discard

proc runLoop*(self: BotInstance) {.async.} =
  self.running = true
  echo "🚀 Bot [", self.config.name, "] (PokeIdle Online Nim) conectado com protocolo nativo."

  let token = self.config.credentials.token
  let nick = self.config.name

  if token.len > 0 and token != "seu-token-de-sessao-ou-jwt":
    if await self.socket.connect():
      let nowMs = int64(toUnix(getTime()) * 1000)
      let handshake = %*{
        "t": "hello",
        "nick": nick,
        "token": token,
        "delta": 1,
        "dispositivo": "d" & $nowMs
      }
      discard await self.socket.sendJson(handshake)

      # Worker para ler mensagens do WebSocket
      proc readWorker() {.async.} =
        while self.running and self.socket.isConnected:
          let txt = await self.socket.readMessage()
          if txt.len > 0:
            await self.handleInboundMessage(txt)
          else:
            await sleepAsync(100)
      asyncCheck readWorker()

  var loopCounter = 0
  while self.running:
    loopCounter += 1

    # Keepalive Ping a cada 20s com jitter
    if loopCounter mod 5 == 0:
      if self.socket.isConnected:
        discard await self.socket.sendJson(%*{"t": "ping"})

    # Rotina periódica: Resgatar passe, desafios e bosses
    if loopCounter mod 12 == 0:
      if self.socket.isConnected:
        discard await self.socket.sendJson(%*{"t": "passe.resgatar"})
        await pacingStep()
        discard await self.socket.sendJson(%*{"t": "ginasio.info"})
        await pacingStep()
        discard await self.socket.sendJson(%*{"t": "mistico.entrar"})

    # Incremento simulado de caça ativa se autoHunt
    if self.config.settings.autoHunt:
      self.kills += 1
      self.gold += 35
      self.exp += 150

    await jitterSleep(4000, 0.20)

  echo "🛑 Bot [", self.config.name, "] finalizado."
