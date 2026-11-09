import std/json

type
  GameCredentials* = object
    email*: string
    password*: string
    sessionCookie*: string
    token*: string
    origin*: string

  GameSettings* = object
    huntTarget*: string
    autoHunt*: bool
    autoSell*: bool
    autoHeal*: bool
    autoDaily*: bool
    autoCatch*: bool
    lure*: int

  AccountConfig* = object
    id*: string
    name*: string
    enabled*: bool
    credentials*: GameCredentials
    settings*: GameSettings

  PokeState* = object
    level*: int
    gold*: int64
    xp*: int64
    activeId*: int64
    balls*: seq[int]

proc parseAccountConfig*(n: JsonNode): AccountConfig =
  result.id = n{"id"}.getStr("")
  result.name = n{"name"}.getStr(result.id)
  result.enabled = n{"enabled"}.getBool(true)

  if n.hasKey("credentials"):
    let c = n["credentials"]
    result.credentials.email = c{"email"}.getStr("")
    result.credentials.password = c{"password"}.getStr("")
    result.credentials.sessionCookie = c{"sessionCookie"}.getStr("")
    result.credentials.token = c{"token"}.getStr("")
    result.credentials.origin = c{"origin"}.getStr("https://pokeidle.io")
  else:
    result.credentials.email = n{"email"}.getStr("")
    result.credentials.password = n{"password"}.getStr("")
    result.credentials.sessionCookie = n{"sessionCookie"}.getStr("")
    result.credentials.token = n{"token"}.getStr("")
    result.credentials.origin = n{"origin"}.getStr("https://pokeidle.io")

  if n.hasKey("settings"):
    let s = n["settings"]
    result.settings.huntTarget = s{"huntTarget"}.getStr("")
    result.settings.autoHunt = s{"autoHunt"}.getBool(true)
    result.settings.autoSell = s{"autoSell"}.getBool(true)
    result.settings.autoHeal = s{"autoHeal"}.getBool(true)
    result.settings.autoDaily = s{"autoDaily"}.getBool(true)
    result.settings.autoCatch = s{"autoCatch"}.getBool(false)
    result.settings.lure = s{"lure"}.getInt(2)
  else:
    result.settings.autoHunt = true
    result.settings.autoSell = true
    result.settings.autoHeal = true
    result.settings.autoDaily = true
    result.settings.lure = 2
