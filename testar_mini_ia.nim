## Teste da mini IA do bot-pokeidle-nim: empacotamento ternario,
## limite do ajuste e aprendizado mudando a saida.
import std/[unittest, os, strutils]
import mini_ia

suite "mini IA bot-pokeidle-nim":
  test "empacotamento ternario 5 por byte sem erro":
    var pesos: seq[int]
    for i in 0 ..< 20: pesos.add((i mod 3) - 1)
    let bytes = empacotarTernario(pesos)
    check bytes.len == 4
    check desempacotarTernario(bytes, 20) == pesos

  test "sem dados devolve a base e extremo respeita o limite":
    let ia = novaMiniIaPokeIdle("")
    check ia.intervaloTickerMs(MedidasPokeIdle()) == AjusteBase
    var m = MedidasPokeIdle()
    m.contasAtivas = 1000.0
    let ajuste = ia.intervaloTickerMs(m)
    check ajuste >= AjusteMinimo and ajuste <= AjusteMaximo

  test "aprendizado muda a saida":
    var ia = novaMiniIaPokeIdle("")
    var m = MedidasPokeIdle()
    m.contasAtivas = 10.0
    let antes = ia.intervaloTickerMs(m)
    for _ in 1 .. 30:
      ia.registrarResultado(m, funcionou = false)
    let depois = ia.intervaloTickerMs(m)
    echo "  ajuste antes=", antes, " depois de aprender=", depois,
         " pesos=", ia.pesos, " empacotados=", ia.pesosEmpacotados().len, " byte(s)"
    check depois != antes
  test "log persistente: aprende, grava legivel e retoma ao reiniciar":
    let caminho = getTempDir() / "mini_ia_bot-pokeidle-nim_teste.log"
    if fileExists(caminho): removeFile(caminho)
    var ia = novaMiniIaPokeIdle(caminho)
    var m = MedidasPokeIdle()
    m.contasAtivas = 10.0
    for _ in 1 .. 30:
      ia.registrarResultado(m, funcionou = false)
    check fileExists(caminho)
    let conteudo = readFile(caminho)
    check "entradas=" in conteudo
    check "resultado=ruim" in conteudo
    check "pesos=" in conteudo
    echo "  ultima linha do log: ", conteudo.splitLines()[^2]
    var retomada = novaMiniIaPokeIdle(caminho)
    check retomada.pesos == ia.pesos
    check retomada.intervaloTickerMs(m) == ia.intervaloTickerMs(m)
    removeFile(caminho)
    check novaMiniIaPokeIdle(caminho).pesos == novaMiniIaPokeIdle("").pesos
    writeFile(caminho, "linha corrompida sem pesos\\n")
    check novaMiniIaPokeIdle(caminho).pesos == novaMiniIaPokeIdle("").pesos
    removeFile(caminho)
