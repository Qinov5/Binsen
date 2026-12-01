# Binsen (便箋)

[简体中文](README.md) | [English](README.en.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | **Español**

Escribe una línea rápida en tu iPhone y, en unos segundos, aparecerá en silencio como una nota nueva en **Stickies**, la app de notas adhesivas que viene con macOS.

https://github.com/user-attachments/assets/688a91cc-31d6-4a06-9918-e7378b5915f1

**Binsen** toma su nombre de la palabra japonesa **便箋 (*binsen*)**, que significa «papel de cartas» o «nota». Esa idea que se te ocurre en la calle, una tarea pendiente o un fragmento que quieres guardar: ya no hace falta enviártelo por mensaje a ti mismo ni abrir una app de notas pesada. Cuando vuelvas al Mac, ya estará pegado en tu escritorio.

```text
Atajo «Binsen» en el iPhone (hoja de compartir / botón de acción / voz)
  ├─ recomendado: se añade a la lista de Recordatorios «Binsen» ──▶ iCloud, en segundos
  └─ versión antigua: se guarda como .txt ──▶ iCloud Drive/Atajos/Binsen
                        └─ Binsen, en segundo plano en el Mac, recibe el texto
                              ├─ crea en silencio una nota nueva en Stickies y escribe el texto (! + #etiqueta al principio: color y añadir)
                              ├─ marca el recordatorio como completado ──▶ el iPhone avisa «Pegado en el Mac ✓»
                              └─ el archivo va a Binsen/已处理; el texto original se borra a los 7 días
```

## Por qué existe

* **Totalmente nativo**: escribe directamente en la app **Stickies** integrada en macOS, no en una ventana flotante que la imita.
* **Sin interrupciones**: todo ocurre en segundo plano y nunca roba el foco de la ventana activa, así que puedes seguir escribiendo en el Mac. Las notas nuevas se colocan desde la esquina superior derecha hacia abajo, sin tapar las que ya tienes. Si Stickies no está abierta, Binsen la inicia y reutiliza la nota en blanco que crea al arrancar, sin dejar notas vacías de más.
* **Confirmación de entrega**: al enviar, el iPhone te avisa «Pegado en el Mac ✓»; si el Mac está dormido, te lo dice y la nota se pega al despertar, sin perder nada.
* **Etiquetas al vuelo**: empieza con `!` para una nota rosa, `+` para añadir a la nota anterior o `#trabajo` para colorearla por etiqueta.
* **No toca tu portapapeles**: ni lo lee ni lo modifica.
* **No deja rastro**: el texto original que ya se pegó se borra de iCloud a los 7 días.
* **Cero dependencias externas**: sin servidor, sin registro de cuenta y sin puertos de red abiertos; todo se sincroniza a través de tu propio iCloud (Recordatorios o iCloud Drive).
* **Mínimo y auditable**: toda la lógica está en un único archivo Swift, sin dependencias de terceros.

## Requisitos

* macOS 13 o posterior (Apple silicon o Intel)
* El Mac y el iPhone con la misma cuenta de Apple y **Recordatorios** activado en iCloud (para la versión antigua con archivos, también **iCloud Drive**)

## Primeros pasos

### 1. Instalar en el Mac

Abre **Terminal**, pega esta línea y pulsa Retorno:

```bash
curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | zsh
```

No necesitas Xcode ni compilar nada. El script de instalación se encarga de todo: **descarga Binsen ya compilado → lo instala en `~/Applications/Binsen.app` → crea la carpeta de entrada en iCloud → registra el inicio automático al iniciar sesión → prueba por separado el canal de iCloud Drive y el de Recordatorios**.

Si en el escritorio aparecen las notas **«Binsen is connected ✅»** (Binsen conectado) y **«Binsen Reminders channel works ✅»** (canal de Recordatorios conectado), la instalación ha salido bien.

> **Actualizar**: vuelve a ejecutar la misma línea.
>
> **Sobre la firma**: la versión descargada lleva una firma ad hoc, así que después de cada actualización puede que tengas que volver a conceder el permiso (la prueba del script te avisa y abre los ajustes).
>
> **Instalar con Homebrew** (si ya usas Homebrew):
> ```bash
> brew tap qinov5/binsen https://github.com/Qinov5/Binsen
> brew install qinov5/binsen/binsen
> binsen setup
> ```
> `binsen setup` compila Binsen en tu Mac y hace la misma instalación y las mismas pruebas que el script de arriba (si tienes un certificado `Apple Development`, firma con él y los permisos se conservan entre actualizaciones). Después, actualiza con `binsen update`, consulta el estado con `binsen status` y envía una nota desde el Mac con `binsen send texto`; escribe `binsen` para ver todos los comandos.
>
> **Compilar desde el código fuente** (requiere Xcode o las herramientas de línea de comandos, `xcode-select --install`):
> ```bash
> git clone https://github.com/Qinov5/Binsen.git && cd Binsen && zsh install.sh
> ```
> Para actualizar, ejecuta `git pull && zsh install.sh` en la carpeta del proyecto. El script usa primero el certificado `Apple Development` de tu llavero (si macOS pregunta si `codesign` puede acceder al llavero, elige «Permitir siempre»), así los permisos se conservan entre actualizaciones.
>
> **Idioma**: el script de instalación muestra sus mensajes en chino si el Mac está en chino y en inglés en cualquier otro idioma (para forzar el inglés: `curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | BINSEN_LANG=en zsh`). Por ahora, el registro sigue solo en chino simplificado.

### 2. Conceder permiso de control (muy recomendable)

La primera vez que se ejecuta la prueba, macOS pide permiso de control. Basta con permitir que Binsen controle **una sola app: Stickies**. Con ese permiso, Binsen crea las notas desde el menú sin interrumpirte, no roba el foco y no deja notas en blanco de más cuando Stickies arranca.

| Versión de macOS | Cómo concederlo |
| :--- | :--- |
| **macOS 27.3 o posterior** | En el aviso, haz clic en **Choose Apps**, añade solo **Stickies** y cambia la opción de la derecha a **At Any Time** (con *Ask First* te preguntará cada vez). Puedes cambiarlo después en `Ajustes del Sistema → Privacidad y seguridad → System & App Protection Override`. |
| **Versiones anteriores** | Ve a `Ajustes del Sistema → Privacidad y seguridad → Accesibilidad` (en las primeras versiones de macOS 27 se llama *Device Control and Data Access*) y activa **Binsen**. |

*Nota: Binsen también funciona sin este permiso. En ese caso usa el servicio del sistema (Make Sticky), que trae Stickies al frente al crear la nota y, si Stickies no estaba abierta, puede dejar una nota en blanco de más.*

**Permiso de Recordatorios**: durante la instalación aparecerá un aviso para acceder a **Recordatorios**; haz clic en **Permitir**. Binsen solo lee y escribe en la lista «Binsen» (si no existe, la crea en iCloud) y, después de pegar cada recordatorio como nota, lo marca como completado. Si no lo concediste, ve a `Ajustes del Sistema → Privacidad y seguridad → Recordatorios`, activa Binsen y vuelve a ejecutar el comando de instalación.

### 3. Añadir el atajo en el iPhone

Recomendamos la versión con **Recordatorios**: se sincroniza al instante y, en las pruebas, la nota tardó unos 10 segundos en aparecer en el Mac.

En el iPhone, abre un enlace de abajo en Safari, descarga el archivo, ábrelo y toca **Añadir atajo**:

👉 **[Atajo «Binsen»](https://github.com/Qinov5/Binsen/raw/main/shortcuts/es/Binsen.shortcut)**

Otros idiomas: [简体中文](https://github.com/Qinov5/Binsen/raw/main/shortcuts/Binsen.shortcut) · [繁體中文](https://github.com/Qinov5/Binsen/raw/main/shortcuts/zh-Hant/Binsen.shortcut) · [English](https://github.com/Qinov5/Binsen/raw/main/shortcuts/en/Binsen.shortcut) · [日本語](https://github.com/Qinov5/Binsen/raw/main/shortcuts/ja/Binsen.shortcut)

* **Cómo enviar**: en cualquier app, selecciona texto o una página web → Compartir → **Binsen**. Si lo ejecutas directamente (botón de acción, pantalla de inicio, Siri), primero eliges **Voz** o **Texto**: con voz, hablas y tocas la pantalla al terminar; con texto, escribes en el cuadro.
* **Confirmación de entrega**: cuando el Mac pega la nota recibes el aviso `Pegado en el Mac ✓`. Si no se pega en unos 30 segundos verás `Puede que el Mac esté dormido. Se pegará en cuanto despierte.` El texto ya está guardado en Recordatorios, así que no se pierde.

El atajo usa la lista de Recordatorios «Binsen», que aparece sola al instalar Binsen en el Mac. Después de añadirlo, ábrelo una vez: si el paso **Añadir recordatorio nuevo** muestra otra lista, tócala y elige **Binsen** (aunque no lo hagas la encuentra por su nombre, pero así es más seguro).

💡 **Truco**: si tu iPhone tiene **botón de acción**, ve a `Ajustes → Botón de acción → Atajo` y elige **Binsen**; así podrás pegar una nota con solo pulsar el botón lateral. También puedes añadirlo como widget de la pantalla de bloqueo o activarlo con «Tocar atrás».

<details>
<summary>¿Prefieres crearlo a mano? (sin confirmación ni hoja de compartir)</summary>

1. Abre la app **Atajos**, toca **＋** arriba a la derecha y llámalo `Binsen`.
2. Añade la acción **Solicitar entrada** con el tipo «Texto».
3. Añade la acción **Añadir recordatorio nuevo**: en el campo del recordatorio elige «Entrada proporcionada» (suele rellenarse solo) y como lista elige **Binsen** (si aún no aparece, abre una vez la app Recordatorios para que se sincronice).

*(También puedes crearlo en la app Atajos del Mac; se sincroniza con el iPhone a través de iCloud.)*
</details>

<details>
<summary>Versión antigua: guardar un archivo en iCloud Drive (puede tardar mucho)</summary>

👉 [Añadir el atajo antiguo](https://www.icloud.com/shortcuts/22b6bb3e26b046278a8ee42ee9dd0edd)

O créalo a mano: **Solicitar entrada** (Texto) → **Guardar archivo** (contenido: «Entrada proporcionada», desactiva «Preguntar dónde guardar», subruta `/Binsen/`).

> Atención: el iPhone a menudo no sube enseguida a iCloud los archivos que guarda el atajo; muchas veces la subida no empieza hasta que abres la app Archivos, así que puede tardar de minutos a horas. El Mac sigue vigilando esta carpeta, así que el atajo antiguo sigue funcionando.
</details>

## Comandos al principio del texto (opcional)

Empieza el texto con uno de estos símbolos y Binsen hará lo que indica; el símbolo no aparece en la nota:

| Escribes | Qué pasa |
| :--- | :--- |
| `! Entregar el informe a las 9` | La nota nueva sale **rosa**, para que lo urgente destaque (también vale el `！` de ancho completo) |
| `+ una cosa más` | En vez de crear otra nota, el texto se **añade** al final de la última nota que creó Binsen (si esa nota se cerró, se crea una nueva) |
| `#trabajo La reunión pasa al jueves` | La nota se **colorea según la etiqueta**: `#work` azul, `#life` verde, `#study` morado; cualquier otra etiqueta recibe siempre el mismo color entre azul / verde / morado / gris (puedes elegirlo en Ajustes avanzados). Deja un espacio después de la etiqueta |

Se pueden combinar, por ejemplo `! #trabajo …` o `+ #study …`. Un signo más seguido de un número (`+34 600…`) y los títulos de Markdown (`# Título`) se pegan tal cual.

> **Sobre los colores**: Stickies no puede cambiar el color de una nota mientras está en segundo plano, así que Binsen espera una pausa (5 segundos sin usar teclado ni ratón), pasa Stickies al frente durante medio segundo para poner el color y vuelve a la app anterior. Mientras escribes o usas una app a pantalla completa, espera; y también lo completa cuando tú mismo cambias a Stickies. Cuando envías desde el iPhone normalmente no estás usando el Mac, así que ocurre al momento.

## Ajustes avanzados

Puedes cambiar el comportamiento por defecto con `defaults`:

```bash
# Dejar Stickies al frente tras crear la nota (por defecto se devuelve el foco a la ventana anterior)
defaults write io.github.qinov5.binsen RestoreFocus -bool false

# Usar otra carpeta de entrada
defaults write io.github.qinov5.binsen InboxPath "~/una-carpeta"

# Cambiar la lista de Recordatorios que vigila Binsen (por defecto Binsen; si no existe, se crea)
defaults write io.github.qinov5.binsen RemindersList "otra-lista"

# Desactivar el canal de Recordatorios y usar solo archivos de iCloud Drive
defaults write io.github.qinov5.binsen UseReminders -bool false

# Posición de las notas nuevas: por defecto, desde la esquina superior derecha hacia abajo sin tapar las que ya tienes;
# cascade las escalona hacia abajo y a la derecha desde la posición por defecto de Stickies; off no las mueve
defaults write io.github.qinov5.binsen NotePlacement cascade

# Días que se conserva el texto original ya pegado: al vencer se borran los archivos de 已处理 y los recordatorios completados (por defecto 7; 0 = conservar siempre)
# Si cambiaste RemindersList a una lista tuya, esa lista solo se limpia si defines este valor
defaults write io.github.qinov5.binsen KeepDays -int 30

# Desactivar los comandos al principio del texto (! + #etiqueta se pegan tal cual)
defaults write io.github.qinov5.binsen PrefixCommands -bool false

# Elegir el color de una etiqueta (yellow blue green pink purple gray)
defaults write io.github.qinov5.binsen TagColors -dict trabajo blue compras green

# Reiniciar el servicio en segundo plano para aplicar los cambios
launchctl kickstart -k gui/$(id -u)/io.github.qinov5.binsen
```

## Solución de problemas

| Síntoma | Qué hacer |
| :--- | :--- |
| No aparece ninguna nota | Revisa el registro: `tail -20 ~/Library/Logs/Binsen.log` |
| Las notas tardan mucho en aparecer | Busca en el registro la línea que empieza por `收到：`: indica cuánto tardó iCloud en entregarlo a este Mac y cuánto tiempo estuvo el Mac en reposo mientras tanto. De `收到` a `已贴到便笺` suelen pasar solo 1–2 segundos, así que el retraso casi siempre está en iCloud |
| Las notas enviadas con el Mac cerrado o en reposo no aparecen | Un Mac en reposo no puede crear notas; al despertar, iCloud termina de sincronizar y la nota suele aparecer sola en unas decenas de segundos |
| Con el atajo antiguo (Guardar archivo), no llega hasta que abro la app Archivos | El iPhone no sube enseguida los archivos que guarda el atajo. Cambia al atajo con Recordatorios descrito más arriba |
| Con el Mac despierto y el texto ya enviado desde el iPhone, aún tarda minutos | Lo más probable es que un proxy o una VPN esté bloqueando las notificaciones push de iCloud y el Mac no se entere de los cambios. Si usas Shadowrocket, Clash u otra herramienta que configura un proxy del sistema, añade `*.push.apple.com` y `17.0.0.0/8` a su lista de exclusiones (skip-proxy) |
| La confirmación dice que el Mac puede estar dormido, pero está despierto | Esta vez iCloud fue lento (más de unos 30 segundos). No se pierde nada: la nota aparece en Stickies cuando llega. Si pasa a menudo, revisa la fila del proxy |
| Una nota con `!` o `#etiqueta` no cambió de color | Mientras usas el Mac o una app a pantalla completa, el color espera a una pausa (ver «Comandos al principio del texto»). El registro dice `等你停手后再标成…` (esperando) y `已补上颜色` (color aplicado) |
| El registro dice `没有控制「便笺」的权限` (sin permiso para controlar Stickies) | Consulta «Conceder permiso de control» más arriba |
| El registro dice `提醒事项：没有访问权限` (sin permiso para Recordatorios) | Ve a `Ajustes del Sistema → Privacidad y seguridad → Recordatorios`, activa Binsen y ejecuta `launchctl kickstart -k gui/$(id -u)/io.github.qinov5.binsen` |
| Tras crear la nota, el foco no vuelve a la ventana anterior | Comprueba primero el permiso; si sigue ocurriendo, abre un Issue con la línea del registro que empieza por `焦点没能还给…` |
| Comprobar si el servicio está en ejecución | `launchctl print gui/$(id -u)/io.github.qinov5.binsen \| grep state` |

## Desinstalar

```bash
curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/uninstall.sh | zsh
```

(Dentro de la carpeta del proyecto también puedes ejecutar `zsh uninstall.sh`; si lo instalaste con Homebrew, `binsen uninstall && brew uninstall binsen && brew untap qinov5/binsen`.)

El script solo elimina la app en segundo plano y su inicio automático. **La carpeta de entrada de iCloud, la lista «Binsen» de Recordatorios y todas las notas que ya tienes en el escritorio se conservan.**

## Cómo funciona y estructura

* **Residente y ligero**: `Binsen.app` es una app en segundo plano sin icono en el Dock; un `LaunchAgent` la inicia al iniciar sesión. Vigila la carpeta de entrada con FSEvents y procesa cada archivo en cuanto llega, con una comprobación de respaldo cada 2 segundos. Si no logra crear la nota, lo reintenta a los 2, 4, 8… segundos hasta conseguirlo.
* **Canal de Recordatorios**: con EventKit vigila los cambios en la lista «Binsen» (y además pide una actualización cada minuto); al leer un recordatorio nuevo lo pega como nota y lo marca como completado. Los Recordatorios se sincronizan con CloudKit, así que el iPhone los sube al instante; en cambio, los archivos que guarda el atajo dependen de cuándo decida subirlos iCloud Drive.
* **Descarga bajo demanda**: un `.txt` recién sincronizado desde el iPhone puede ser, en el Mac, solo un marcador de posición todavía sin descargar. El programa activa la descarga bajo demanda con `setiopolicy_np` y, si el archivo aún no está listo, la solicita con `brctl download`. La lectura se hace en un hilo en segundo plano, así que un archivo que tarda en descargarse no retrasa a los demás.
* **Escritura invisible**: tras leer el texto, usa la API de accesibilidad para pulsar «Nueva nota» (`⌘N`) en el menú de Stickies y escribir el contenido, sin activar la ventana de Stickies. Si Stickies no está abierta, la inicia en segundo plano y escribe en su nota inicial en blanco. Sin permiso, recurre a `NSPerformService("Make Sticky", …)` e intenta devolver el foco.
* **Confirmación de entrega**: tras añadir el recordatorio, el atajo comprueba cada 2 segundos si quedan pendientes en la lista «Binsen». Cuando Binsen pega la nota la marca como completada, iCloud lo sincroniza con el iPhone y el atajo avisa «Pegado en el Mac ✓»; si tras 15 comprobaciones sigue pendiente, avisa de que el Mac puede estar dormido.
* **Comandos al principio**: antes de escribir, Binsen interpreta `!`, `+` y `#etiqueta`. «+» busca la última nota que creó (guarda su primera línea, así que la encuentra incluso tras reiniciar) y añade el texto al final en una línea nueva. El color se pone con el menú «Color» de Stickies (`⌘1`–`⌘6`), que solo funciona con Stickies al frente; por eso la pasa al frente un instante.
* **Colocación y limpieza**: una vez escrita la nota, la mueve con la API de accesibilidad al primer hueco libre de la esquina superior derecha (cuando una columna se llena empieza otra a la izquierda; si todo está ocupado, las escalona en esa esquina). El texto original pegado se guarda 7 días y después se borra solo de la carpeta 已处理 y de Recordatorios.
* **Paquetes listos**: al publicar un Release, GitHub Actions compila una versión universal (Apple silicon e Intel) y la adjunta como Binsen.zip; es lo que descarga el comando de instalación de una línea.

```text
Sources/main.swift           lógica de vigilancia y escritura (un solo archivo, sin dependencias)
Info.plist                   configuración de la app en segundo plano sin interfaz
Binsen.entitlements          permisos declarados al firmar y notarizar con Developer ID
Icon/                        icono de la app (AppIcon.svg es el original; se elige el .icns según la versión de macOS)
shortcuts/                   atajo del iPhone «Binsen» (firmado, listo para importar; una carpeta por idioma)
scripts/shortcuts.py         script que genera ese atajo (aquí están los textos de cada idioma)
scripts/sign-shortcuts.sh    genera y firma los atajos en el Mac
Resources/                   textos de los avisos de permisos (InfoPlist.strings por idioma)
install.sh                   descarga o compilación, instalación, inicio automático y prueba de extremo a extremo (se puede repetir para actualizar)
binsen                       línea de comandos: tras instalar con Homebrew, configura, muestra el estado, envía notas, actualiza y desinstala
uninstall.sh                 elimina la app y el servicio de inicio automático
scripts/package.sh           crea el paquete universal para publicar
scripts/update-formula.sh    actualiza la fórmula de Homebrew tras publicar una versión
Formula/binsen.rb            fórmula de Homebrew (este repositorio es el propio tap)
.github/workflows/build.yml  compila en cada push y adjunta el paquete al publicar un Release
```

## Licencia

[MIT](LICENSE)
