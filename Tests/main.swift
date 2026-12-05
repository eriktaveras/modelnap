import Foundation

// Banco de pruebas de IdleTracker: ./build.sh --test
var failures = 0
func check(_ name: String, _ ok: Bool) {
    print(ok ? "✓ \(name)" : "✗ \(name)")
    if !ok { failures += 1 }
}

let t0 = Date(timeIntervalSince1970: 1_000_000)
func at(_ s: TimeInterval) -> Date { t0.addingTimeInterval(s) }

var tr = IdleTracker(now: t0)
tr.sample(cpu: [100: 6.590], models: ["gemma4"], now: at(0))
check("un modelo nuevo cuenta como uso", tr.idleSeconds(now: at(0)) == 0)

// Reposo medido: +0,003 s y +0,058 s en tandas de 15 s.
tr.sample(cpu: [100: 6.593], models: ["gemma4"], now: at(15))
tr.sample(cpu: [100: 6.651], models: ["gemma4"], now: at(30))
check("el ruido de reposo no reinicia el contador", tr.idleSeconds(now: at(30)) == 30)

// Generar 104 tokens: +0,988 s.
tr.sample(cpu: [100: 7.639], models: ["gemma4"], now: at(40))
check("generar reinicia el contador", tr.idleSeconds(now: at(40)) == 0)

tr.sample(cpu: [100: 7.645], models: ["gemma4"], now: at(100))
check("vuelve a contar tras generar", tr.idleSeconds(now: at(100)) == 60)

tr.sample(cpu: [200: 0.5], models: ["gemma4"], now: at(110))
check("un runner distinto (recarga) cuenta como uso", tr.idleSeconds(now: at(110)) == 0)

tr.sample(cpu: [200: 0.5], models: ["qwen"], now: at(120))
check("cambiar de modelo cuenta como uso", tr.idleSeconds(now: at(120)) == 0)

tr.sample(cpu: [200: 0.5], models: ["qwen"], now: at(200))
tr.touch(now: at(210))
check("una acción manual cuenta como uso", tr.idleSeconds(now: at(215)) == 5)

tr.sample(cpu: [200: 0.3], models: ["qwen"], now: at(220))
check("un contador de CPU que baja no rompe nada", tr.idleSeconds(now: at(220)) == 10)

tr.sample(cpu: [200: 0.3 + IdleTracker.activityThreshold], models: ["qwen"], now: at(230))
check("justo en el umbral cuenta como uso", tr.idleSeconds(now: at(230)) == 0)

// Ollama 0.40: un modelo cargado sin proceso que medir no se da por dormido.
var sinProceso = IdleTracker(now: t0)
sinProceso.sample(cpu: [:], models: ["qwen4:35b-a3b"], now: at(0))
sinProceso.sample(cpu: [:], models: ["qwen4:35b-a3b"], now: at(3600))
check("un modelo sin proceso medible no cuenta como reposo", sinProceso.idleSeconds(now: at(3600)) == 0)
sinProceso.sample(cpu: [:], models: [], now: at(3700))
check("sin modelos cargados sigue contando", sinProceso.idleSeconds(now: at(3800)) == 100)

// Splash: el contador sale de /status, no del CPU.
func splash(_ submitted: Int64, busy: Bool = false) -> SplashStatus {
    SplashStatus(ready: true, model: "incoai/Qwen3.8-27B-Splash", bytes: 19_055_050_752, submitted: submitted, busy: busy)
}
var sa = SplashActivity(now: t0)
sa.sample(splash(2), now: at(0))
sa.sample(splash(2), now: at(60))
check("Splash: sin peticiones nuevas cuenta como reposo", sa.idleSeconds(now: at(60)) == 60)

sa.sample(splash(2, busy: true), now: at(70))
check("Splash: una petición en curso es uso", sa.idleSeconds(now: at(70)) == 0)

sa.sample(splash(2), now: at(100))
sa.sample(splash(3), now: at(130))
check("Splash: una petición que empezó y acabó entre muestras es uso", sa.idleSeconds(now: at(130)) == 0)

sa.sample(splash(3), now: at(190))
check("Splash: vuelve a contar tras la petición", sa.idleSeconds(now: at(190)) == 60)

sa.sample(splash(0), now: at(200))
check("Splash: un reinicio del servidor (contador a 0) es uso", sa.idleSeconds(now: at(200)) == 0)

// Errores de arranque de Splash. El de la 1.0 es real; del de la 1.1 solo se conocen los
// trozos del binario («N MiB reclaimable, M MiB protected for macOS…»), el resto es inventado.
let v10 = "error: runtime bootstrap failed [resource_assembly]: model loading needs 17355931648 bytes plus 5153960755 bytes protected for macOS, but only 19196428288 bytes are currently available; close memory-heavy applications and retry"
check("Splash 1.0: explica la memoria que falta", SplashCLI.explainFailure(v10)?.contains("21.0 GB") == true)
let v11 = "runtime resource assembly failed [resource_assembly]: not enough free memory to start: 21456 MiB needed, 18744 MiB reclaimable, 4915 MiB protected for macOS, system pressure normal; close memory-heavy applications and retry"
check("Splash 1.1: explica la memoria libre", SplashCLI.explainFailure(v11)?.contains("18.3 GB") == true)

// Comandos por URL (modelnap://on|off|free|status) para Raycast y Alfred.
func urlCmd(_ s: String) -> URLCommand? { URL(string: s).flatMap(URLCommand.parse) }
check("URL: modelnap://on enciende", urlCmd("modelnap://on") == .on)
check("URL: modelnap://off apaga", urlCmd("modelnap://off") == .off)
check("URL: modelnap://free libera la memoria", urlCmd("modelnap://free") == .free)
check("URL: modelnap://status muestra el estado", urlCmd("modelnap://status") == .status)
check("URL: en mayúsculas también vale", urlCmd("modelnap://ON") == .on)
check("URL: una URL desconocida se ignora", urlCmd("modelnap://inventado") == nil)
// Solo modelnap://<orden>: sin host no hay comando.
check("URL: modelnap:on (sin //) se ignora", urlCmd("modelnap:on") == nil)
check("URL: modelnap:///on (sin host) se ignora", urlCmd("modelnap:///on") == nil)
// Guarda extra: otra URL que no es de ModelNap tampoco se toca.
check("URL: una URL de otro sitio se ignora", urlCmd("https://modelnap.com") == nil)

print(failures == 0 ? "todo bien" : "\(failures) fallos")
exit(failures == 0 ? 0 : 1)
