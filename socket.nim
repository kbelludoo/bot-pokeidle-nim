import std/[asyncdispatch, json, strutils]
import ws

type
  PokeSocketClient* = ref object
    ws*: WebSocket
    isConnected*: bool
    url*: string

proc newPokeSocketClient*(url: string): PokeSocketClient =
  new(result)
  result.url = url
  result.isConnected = false

proc connect*(self: PokeSocketClient): Future[bool] {.async.} =
  try:
    echo "[PokeIdle WS] Conectando a ", self.url
    self.ws = await newWebSocket(self.url)
    self.isConnected = true
    result = true
  except CatchableError as e:
    echo "[PokeIdle WS] Erro de conexão WebSocket: ", e.msg
    self.isConnected = false
    result = false

proc sendJson*(self: PokeSocketClient, val: JsonNode): Future[bool] {.async.} =
  if self == nil or not self.isConnected:
    return false
  try:
    await self.ws.send($val)
    result = true
  except CatchableError as e:
    echo "[PokeIdle WS] Erro ao enviar pacote: ", e.msg
    self.isConnected = false
    result = false

proc readMessage*(self: PokeSocketClient): Future[string] {.async.} =
  if self == nil or not self.isConnected:
    return ""
  try:
    result = await self.ws.receiveStrPacket()
  except CatchableError as e:
    self.isConnected = false
    result = ""
