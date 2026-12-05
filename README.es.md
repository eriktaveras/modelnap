<div align="center">

<img src="docs/images/icon.png" width="112" alt="Ícono de ModelNap">

# ModelNap

**Deja dormir a tus modelos locales y recupera la memoria del Mac.**<br>
<sub>Let idle local LLMs sleep. Get your Mac's memory back.</sub>

[English](README.md) · **Español**

<a href="https://www.producthunt.com/products/modelnap?embed=true&utm_source=badge-featured&utm_medium=badge&utm_campaign=badge-modelnap" target="_blank" rel="noopener noreferrer"><img alt="ModelNap - Your local AI, on only when you use it | Product Hunt" width="250" height="54" src="https://api.producthunt.com/widgets/embed-image/v1/featured.svg?post_id=1262618&theme=light&t=1790524110379"></a>

[![Versión](https://img.shields.io/badge/versión-1.3.0-047857?style=flat-square)](https://github.com/eriktaveras/modelnap/releases/latest)
![macOS](https://img.shields.io/badge/macOS-14%2B-111?style=flat-square&logo=apple&logoColor=white)
![Arquitectura](https://img.shields.io/badge/Apple%20Silicon%20%7C%20Intel-universal-111?style=flat-square)
![Swift](https://img.shields.io/badge/Swift-AppKit%20%2B%20SwiftUI-F05138?style=flat-square&logo=swift&logoColor=white)
![Notarizada](https://img.shields.io/badge/Apple-firmada%20y%20notarizada-34D399?style=flat-square&logo=apple&logoColor=white)
![Idiomas](https://img.shields.io/badge/idiomas-ES%20%7C%20EN-5C6B64?style=flat-square)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-047857?style=flat-square)](LICENSE)
[![Compilación](https://img.shields.io/github/actions/workflow/status/eriktaveras/modelnap/build.yml?branch=main&style=flat-square&label=build)](https://github.com/eriktaveras/modelnap/actions/workflows/build.yml)

[Web](https://modelnap.com) ·
[Descargar](https://github.com/eriktaveras/modelnap/releases/latest) ·
[Funciones](#-funciones) ·
[Instalación](#-instalación) ·
[Cómo funciona](#-cómo-funciona) ·
[Desarrollo](#%EF%B8%8F-desarrollo) ·
[Contribuir](#-contribuir)

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img src="docs/images/hero-light.png" width="820" alt="Panel de ModelNap abierto desde la barra de menús, con el modelo cargado, la memoria del Mac y los ajustes">
</picture>

</div>

<br>

## ¿Por qué?

Un modelo local de 20–30 GB se queda en la RAM aunque no lo estés usando. Apagar Ollama tampoco es obvio:
depende de cómo se instaló, y si lo haces por el camino equivocado macOS lo vuelve a arrancar solo.
**ModelNap** deja dormir al modelo cuando no lo usas y te devuelve el control de Ollama con un clic, sin abrir la Terminal.

## ✨ Funciones

| | Función | Detalle |
|:-:|---|---|
| ⏻ | **Encender y apagar** | Un botón en el panel, o **⌥⌘O** desde cualquier app. |
| 🔍 | **Detecta tu instalación** | Ollama.app, `brew services`, un LaunchAgent propio u `ollama serve` a mano. Lo apaga por el mismo camino por el que arranca. |
| 🧹 | **Libera la memoria sin uso** | Tras 5, 15, 30 o 60 minutos sin generar, descarga el modelo. Ollama sigue encendido y lo recarga con el siguiente mensaje. |
| 🌊 | **También Splash** | Enciende y apaga [Splash](https://github.com/incoai/splash) (Inco AI), muestra su memoria real, vacía los modelos de Ollama antes de arrancarlo y, si quieres, lo apaga sin uso. |
| 📊 | **Memoria del Mac** | RAM usada (mismo cálculo que el Monitor de Actividad), qué parte ocupa el modelo y la presión de memoria del sistema. |
| 🗂️ | **Modelos instalados** | Tamaño, cuantización y etiquetas de *visión* y *herramientas*. Carga o libera cualquiera con un clic. |
| 🟢 | **Estado de un vistazo** | El logo en la barra de menús, con un punto verde, ámbar o sin punto. |
| 🌍 | **Español e inglés** | Sigue el idioma del sistema o elígelo en Ajustes. |
| 🌗 | **Claro y oscuro** | Se adapta a la apariencia de macOS. |
| 🔒 | **Privada** | Solo habla con Ollama en tu Mac. Sin cuentas, sin telemetría, sin analítica. |
| 🧾 | **Open source** | Código abierto bajo licencia MIT: puedes revisar exactamente qué hace. |

## 📥 Instalación

1. Descarga **`ModelNap-1.2.1.dmg`** desde [Releases](https://github.com/eriktaveras/modelnap/releases/latest).
2. Ábrelo y arrastra la app a **Aplicaciones**.
3. Ábrela: aparece en la **barra de menús, arriba a la derecha**.

<p align="center">
  <img src="docs/images/installer.png" width="560" alt="Ventana del instalador: arrastrar ModelNap a Aplicaciones">
</p>

> [!NOTE]
> La app y el instalador van **firmados con Developer ID y notarizados por Apple**: abren sin avisos de Gatekeeper.
> Para verificar la descarga: `shasum -a 256 -c ModelNap-1.2.1.dmg.sha256`

**Requisitos:** macOS 14 Sonoma o superior · Apple Silicon o Intel · [Ollama](https://ollama.com/download) instalado.

## 🧭 Uso

### En la barra de menús

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/menubar-dark.png">
  <img src="docs/images/menubar-light.png" width="520" alt="Estados del ícono: encendido, arrancando o apagando, apagado">
</picture>

| Acción | Resultado |
|---|---|
| **Clic** en el ícono | Abre el panel |
| **Clic derecho** | Encender/apagar, ver el log de Ollama, abrir al iniciar sesión, *Acerca de*, salir |
| **⌥⌘O** | Enciende o apaga Ollama desde cualquier app |

### Ajustes

Desde el engranaje del panel:

- **Ollama** — liberar el modelo sin uso (nunca, 5, 15, 30 o 60 min) y, si tienes Ollama.app y un LaunchAgent,
  con cuál encenderlo.
- **Splash** — apagarlo sin uso (nunca, 15, 30, 60 min o 2 h; va aparte porque Splash no vuelve solo), vaciar
  Ollama antes y el modelo que sirve.
- **General** — el atajo ⌥⌘O, abrir al iniciar sesión (la app pregunta la primera vez, no se añade sola) e idioma.
- Enlaces a los logs de Ollama y de Splash.

## ⚙️ Cómo funciona

### Apagar Ollama por el camino correcto

Matar el proceso no siempre sirve: un LaunchAgent con `KeepAlive` lo relanza al instante. La app detecta el
mecanismo y usa el suyo.

| Si Ollama viene de… | Apagar | Encender | Verificado |
|---|---|---|:-:|
| **Ollama.app** (ollama.com) | Le pide salir y a los 2 s `SIGTERM` (la 0.34 rechaza el «salir» de otra app) | Abre la app | ✅ 0.34.4 |
| **`brew services`** o LaunchAgent propio | `launchctl bootout` | `launchctl bootstrap` | ✅ |
| **`ollama serve`** a mano | `SIGTERM` al servidor | Lanza `ollama serve` | ✅ |
| **No instalado** | — | Lleva a ollama.com/download | ✅ |

Detección, por orden: Ollama.app en marcha → LaunchAgent cargado → `ollama serve` suelto → lo que haya
instalado. Si Ollama está apagado, usa el elegido en Ajustes o, si no hay, el último con el que estuvo
encendido (lo recuerda aunque cierres la app).

### Detectar un modelo «sin uso»

Ollama no expone la hora de la última petición. Cada modelo cargado corre en un proceso `ollama runner` que
solo gasta CPU mientras trabaja:

| Medición (gemma4 26B, Apple M5 Pro) | CPU del runner |
|---|---:|
| 30 s en reposo | +0,06 s |
| Generar 104 tokens | +0,99 s |

Cada 2,5 s la app suma la CPU de los runners (`proc_pid_rusage`). Si sube más de **0,08 s**, o cambia el modelo
cargado, cuenta como uso. La lógica vive en [`IdleTracker`](Sources/Activity.swift) y está cubierta por pruebas.

### Splash

[Splash](https://github.com/incoai/splash) sirve un modelo en `127.0.0.1:8000` y no carga ni descarga modelos:
`splash serve --model …` toma la memoria al arrancar y la devuelve al salir. Liberar Splash es apagarlo
(`SIGINT`, como Ctrl+C). Dos cosas cambian respecto a Ollama:

- **Memoria:** los pesos van mapeados desde los archivos del modelo, así que el Monitor de Actividad los cuenta
  como caché y no como memoria de apps. ModelNap lee la cifra real del `/status` de Splash y la suma a la barra.
- **Sin uso:** generar casi no gasta CPU (~0,03 s cada 2,5 s, el trabajo va en la GPU), así que lo del runner no
  sirve. Cuenta las peticiones de `/status` ([`SplashActivity`](Sources/Splash.swift), cubierto por pruebas).

Necesita unos 21 GB libres para arrancar. Si no los hay, el panel dice cuánto necesita y cuánto hay.

### Por qué no está en la Mac App Store

La App Store exige **App Sandbox**. Con el sandbox activo, lo medimos: `launchctl` devuelve *Bad request*,
enviar señales a otros procesos da `EPERM` y cerrar otra app se rechaza. Leer el estado por la API sí
funciona, pero apagar Ollama no. Por eso se distribuye firmada y notarizada fuera de la tienda.

## 🌍 Idiomas

La interfaz está en **español** (idioma base) e **inglés**. Por defecto sigue el idioma de macOS; se puede
fijar en **Ajustes › Idioma**.

<p align="center">
  <img src="docs/images/panel-en.png" width="270" alt="Panel en inglés, modo claro">
  <img src="docs/images/panel-en-dark.png" width="270" alt="Panel en inglés, modo oscuro">
  <img src="docs/images/settings-en.png" width="270" alt="Ajustes en inglés">
</p>

Las traducciones viven en `Resources/<idioma>.lproj/Localizable.strings`. La clave de cada frase es el propio
texto en español, así el código se lee igual que la interfaz. Para añadir un idioma basta con crear otra
carpeta `.lproj` con las mismas claves.

## 🎨 Marca

<img align="left" src="docs/logo/modelnap-mark-forest-512.png" width="84" alt="Logo de ModelNap">

El logo es un **modelo echando la siesta**: un marco redondeado con el ojo cerrado y una «z» que se escapa por
la esquina. Es un dibujo propio definido en [`Sources/Logo.swift`](Sources/Logo.swift), y de ahí salen el
ícono de la app, el de la barra de menús, el instalador y los archivos para la web en
[`docs/logo`](docs/logo): SVG en cuatro colores, PNG, `favicon.ico`, `favicon.svg` y `apple-touch-icon.png`.

<br clear="left">

| Uso | Color |
|---|---|
| Verde principal (fondos oscuros) | `#34D399` |
| Verde bosque (fondos claros) | `#047857` |
| «z» sobre el ícono | `#A7F3D0` |
| Fondo del ícono | `#101318` |

## 🔒 Privacidad

- Solo se conecta a la API local de Ollama (`127.0.0.1:11434`, o `OLLAMA_HOST` si está definido).
- No hay cuentas, telemetría ni analítica, y no envía nada a internet. El código es abierto: puedes comprobarlo.
- Nunca busca actualizaciones por su cuenta. Solo cuando eliges **Buscar actualizaciones…** descarga de GitHub la lista de versiones (`appcast.xml`). Cada actualización se comprueba con una firma EdDSA ([Sparkle](https://sparkle-project.org)) antes de instalar nada.
- Las únicas páginas externas que abre son las que pulses: ollama.com/download, modelnap.com y taverassolutions.com.

## 🛠️ Desarrollo

App nativa (AppKit + SwiftUI) **sin proyecto de Xcode**: se compila con `swiftc` directamente.

**Requisitos:** Xcode 26 con Swift 6.3 (es con lo que se compila; versiones anteriores sin probar) · [uv](https://docs.astral.sh/uv/) para empaquetar el `.dmg`.

```bash
./build.sh              # app en ./build (binario universal, firma ad-hoc)
./build.sh --install    # además la copia a ~/Applications y la relanza
./build.sh --test       # pruebas de IdleTracker
./docs/generate-images.sh   # regenera las imágenes de este README y el logo
```

### Publicar una versión

```bash
echo 1.3.0 > VERSION
DEVELOPER_ID="Developer ID Application: Erik Manuel Taveras Tavarez (794R79NU32)" \
NOTARY_PROFILE=taveras-notary ./package.sh
```

`package.sh` firma con runtime endurecido, **notariza y grapa** la app y el `.dmg`, y deja
`dist/ModelNap-<versión>.dmg` con su `.sha256`. Las credenciales de notarización viven en el
llavero (`xcrun notarytool store-credentials`). Sin esas variables sale una build ad-hoc solo para pruebas.

### Herramientas de línea de comandos

```bash
B="/Applications/ModelNap.app/Contents/MacOS/ModelNap"
"$B" --status                 # mecanismo detectado y si la API responde
"$B" --on | --off             # mismo camino que el botón del panel
"$B" --memory                 # memoria del Mac y CPU de los runners
"$B" --idle-test 20           # prueba la liberación automática con 20 s de límite
"$B" --splash status | on [modelo] | off | idle-test 20
"$B" --snapshot panel.png [light|dark] [settings] [demo] [-AppleLanguages "(en)"]
```

### Esquema de URL

ModelNap registra el esquema `modelnap://`, así que Raycast, Alfred, Atajos o cualquier otra
herramienta que pueda abrir una URL lo controla sin el Terminal:

```text
modelnap://on        # enciende Ollama
modelnap://off       # apaga Ollama
modelnap://free      # saca los modelos de la memoria sin apagar Ollama
modelnap://status    # abre el panel con el estado actual
```

Usa el mismo camino que el botón del panel, así que Ollama siempre se apaga como se encendió. Funciona
incluso si ModelNap no estaba corriendo (macOS abre la app por ti) y encender Ollama cuando ya está
encendido no hace nada: un atajo nunca reinicia el servidor ni tumba el modelo cargado. Las URLs
desconocidas se ignoran.

### Estructura

```text
Sources/
├── main.swift            Arranque, barra de menús, menú contextual y modos de terminal
├── Ollama.swift          Detección del mecanismo, encendido/apagado, API de Ollama y estado
├── Splash.swift          Splash: arranque/apagado, /status, SplashActivity y estado
├── Activity.swift        CPU de los runners e IdleTracker («sin uso»)
├── SystemMemory.swift    Memoria usada y presión del sistema
├── HotKey.swift          Atajo global ⌥⌘O (Carbon, sin permiso de Accesibilidad)
├── ContentView.swift     Panel, memoria, modelos y ajustes
├── Theme.swift           Colores y tipografía
├── Logo.swift            Geometría del logo (ícono, barra de menús, dmg y web)
├── Mark.swift            Ícono de la barra, cabecera e ícono de la app
└── L10n.swift            Traducciones y selector de idioma
Resources/                es.lproj y en.lproj
Tests/                    Pruebas de IdleTracker
Tools/                    Ícono, logo, fondo del dmg e imágenes del README
docs/logo/                Logo para la web (SVG, PNG, favicon)
packaging/                Ajustes de dmgbuild
```

## 🗺️ Hoja de ruta

- [x] Actualizaciones con [Sparkle](https://sparkle-project.org), solo cuando las pides
- [ ] Probar la detección con Ollama.app
- [ ] Atajos de Apple y Siri («Apagar Ollama»)
- [ ] Descargar y borrar modelos desde el panel
- [x] Enlaces `modelnap://on|off` para Raycast y Alfred
- [x] Web en [modelnap.com](https://modelnap.com) con descarga pública
- [ ] Control en el Centro de Control (macOS 26)

Historial de cambios en [CHANGELOG.md](CHANGELOG.md).

## 🤝 Contribuir

Las contribuciones son bienvenidas. Donde más ayuda ahora mismo:

- 🧪 **Probar con Ollama.app** y en **Macs Intel**: abre un [issue](https://github.com/eriktaveras/modelnap/issues/new/choose) contando cómo te fue.
- 🌍 **Traducciones**: copia `Resources/en.lproj` a tu idioma.
- 🔌 **Otros motores** (LM Studio, MLX, llama.cpp): propón el enfoque en un issue antes de programar.

Lee [CONTRIBUTING.md](CONTRIBUTING.md) antes de abrir un PR. Los problemas de seguridad se reportan en privado
(ver [SECURITY.md](SECURITY.md)).

## ❓ Preguntas frecuentes

<details>
<summary><b>¿Es de Ollama?</b></summary>
<br>
No. Es un proyecto independiente de Taveras Solutions, sin afiliación con Ollama.
</details>

<details>
<summary><b>¿Qué pasa con mis apps que usan Ollama cuando está apagado?</b></summary>
<br>
No responden hasta que lo enciendas. Si solo quieres recuperar RAM, usa <i>Liberar</i> o la liberación automática: Ollama sigue encendido y recarga el modelo con el siguiente mensaje.
</details>

<details>
<summary><b>¿Vuelve a arrancar al reiniciar el Mac?</b></summary>
<br>
Depende de tu instalación. Si Ollama arranca con el sistema (Ollama.app como ítem de inicio o <code>brew services</code>), volverá a hacerlo. La app no modifica esa configuración.
</details>

<details>
<summary><b>El atajo ⌥⌘O no hace nada</b></summary>
<br>
Puede que otra app use la misma combinación: macOS no avisa de esos conflictos entre apps. Desactívalo en Ajustes o cambia el atajo de la otra app.
</details>

<details>
<summary><b>¿Puedo hacer un fork?</b></summary>
<br>
Sí, el código es MIT. Si distribuyes una versión modificada, ponle otro nombre, otro logo y otro identificador de app: el nombre «ModelNap» y su logo están reservados (ver <a href="TRADEMARKS.md">TRADEMARKS.md</a>).
</details>

<details>
<summary><b>¿Hace más rápidos los modelos?</b></summary>
<br>
No. Libera memoria y te deja controlar cuándo está encendido Ollama; la velocidad depende del modelo y del Mac.
</details>

---

<div align="center">
<sub>
<a href="https://modelnap.com"><b>modelnap.com</b></a> · Hecho por <a href="https://taverassolutions.com"><b>Taveras Solutions</b></a> ·
Código bajo <a href="LICENSE">licencia MIT</a> · el nombre y el logo de ModelNap están reservados (<a href="TRADEMARKS.md">TRADEMARKS.md</a>).<br>
Ollama es una marca de sus respectivos propietarios. Este proyecto no está afiliado a Ollama.
</sub>
</div>
