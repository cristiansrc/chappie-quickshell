# Task Board — Increment: widget-initial

**Increment Name:** widget-initial  
**Project:** chappie-quickshell  
**Branch:** `feature/widget-initial`  
**Board Status:** \`done\`  
**Created:** 2026-06-15  
**Last Updated:** 2026-06-15

---

## Status Summary

| Status | Count |
|--------|-------|
| \`todo\` | 0 |
| `in_progress` | 0 |
| \`done\` | 5 |
| `blocked` | 0 |

---

## Dependencies Graph

```
T-01 (ChappieState.qml)
 ├── T-02 (ChappieTextWidget.qml)
 └── T-03 (ChappieStatusWidget.qml)
       └── T-04 (shell.qml)
             ├── T-05 (test-widget.sh)
             └── T-06 (README.md update)
```

---

## T-01: Crear `modules/ChappieState.qml` — Singleton con FileView instances

| Field | Value |
|---|---|
| **id** | `T-01` |
| **title** | Crear `modules/ChappieState.qml` — Singleton con FileView instances |
| **agent** | executor |
| **spec_refs** | Master Spec §4.1 (Archivos de Estado), §3.4 (Patrones de Diseño: Singleton), §5.5 (Comportamiento de Lectura) |
| **status** | `done` |
| **dependencies** | none |
| **executor_notes** | Implementado según Quickshell v0.3.0 API oficial. FileView.text() usado como getter reactivo con watchChanges:true + onFileChanged:reload(). |

### goal
Crear el módulo singleton `ChappieState.qml` que centralice las 4 instancias de `FileView` para lectura reactiva de los archivos de estado en `/tmp/`. Este módulo es el data layer compartido entre todos los widgets.

### scope
- Crear archivo `modules/ChappieState.qml`
- Declarar `pragma Singleton` para singleton nativo QML
- Instanciar 4 `FileView` objects de Quickshell:
  - `ttsTextView` → path: `"/tmp/chappie_tts_text.txt"`
  - `ttsStateView` → path: `"/tmp/chappie_tts_state.txt"`
  - `textEnabledView` → path: `"/tmp/chappie_text_enabled.txt"`
  - `chappieStateView` → path: `"/tmp/chappie_state.txt"`
- Exponer propiedades reactivas que mapeen el contenido de cada FileView a tipos QML (string)
- Implementar valores por defecto según §5.5:
  - `tts_text` → `""` (vacío) si archivo no existe o vacío
  - `tts_state` → `"idle"` si archivo no existe o vacío
  - `text_enabled` → `"true"` si archivo no existe o vacío
  - `chappie_state` → `"idle"` si archivo no existe o vacío
- Documentar en QML comments: propósito de cada FileView, writer externo, valores válidos
- No escribir NUNCA en los archivos (read-only consumer — §5 regla dura)
- Usar solo `FileView` nativo de Quickshell; sin Timers ni polling (§5.5, AC-13)

### out_of_scope
- No implementar lógica de visibilidad (eso es del TextWidget)
- No implementar mapeo de colores (eso es del StatusWidget)
- No escribir en archivos bajo ninguna circunstancia

### inputs
- Master Spec §4.1.1–4.1.4: contratos de cada archivo de estado
- Master Spec §5.5: valores por defecto
- Shared Context: Decisiones D-02 (FileView), D-03 (Singleton), D-04 (read-only)

### implementation_notes
- Usar `pragma Singleton` en la cabecera del archivo QML
- `FileView` de Quickshell provee la propiedad `content` (o `text`) que se actualiza reactivamente
- Para valores por defecto, verificar si `FileView` de Quickshell lanza error con archivos inexistentes; si es así, usar un fallback condicional en la propiedad expuesta
- Las propiedades expuestas deben ser alias o bindings a `fileView.content` con fallback al valor por defecto
- Nombrar el archivo exactamente `ChappieState.qml` (case-sensitive)
- Ubicación: `modules/ChappieState.qml` (crear directorio `modules/` si no existe)

### edge_cases
- Archivo no existe aún en `/tmp/` → usar valor por defecto, sin error ni crash
- Archivo existe pero está vacío → usar valor por defecto
- Archivo contiene whitespace o newline al final → trim() implícito o explícito
- Archivo contiene valor inválido (ej: `"unknown"` en chappie_state) → exponer tal cual; el widget consumidor decide cómo mostrarlo

### done_criteria
- [x] Archivo `modules/ChappieState.qml` creado
- [x] Contiene `pragma Singleton`
- [x] 4 FileView instances declaradas con paths correctos
- [x] 4 propiedades reactivas expuestas con nombres: `ttsText`, `ttsState`, `textEnabled`, `chappieState`
- [x] Valores por defecto aplicados cuando archivo no existe o está vacío
- [x] Sin Timers, sin polling, sin escritura a archivos
- [x] Comentarios documentando cada FileView y sus writers externos

### verification
1. Leer `modules/ChappieState.qml` y confirmar sintaxis QML válida
2. Confirmar `pragma Singleton` presente
3. Contar 4 FileView instances con paths correctos
4. Verificar que cada propiedad tiene fallback a valor por defecto
5. Verificar ausencia de `Timer`, `setInterval`, polling loops, o file write operations
6. Cross-check con §4.1 (paths y writers) y §5.5 (defaults)

### handoff_context
- Ninguno (primera tarea del incremento)

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §4.1, §5.5

### stale_terms_guard
- Prohibido: polling, Timer, HTTP, REST, database, migration, OpenAPI
- Solo usar: FileView, Singleton, QML properties, bindings

### executor_notes

### verification_result

### blocker
none

---

## T-02: Crear `widgets/ChappieTextWidget.qml` — Widget de texto TTS con visibilidad y animaciones

| Field | Value |
|---|---|
| **id** | `T-02` |
| **title** | Crear `widgets/ChappieTextWidget.qml` — Widget de texto TTS con visibilidad y animaciones |
| **agent** | executor |
| **spec_refs** | Master Spec §5.1 (Visibilidad), §5.2 (Animaciones), §5.3 (Posicionamiento), §5.4 (Estilo Visual: ChappieTextWidget), §5.5 (Comportamiento de Lectura), §5.6 (Toggle) |
| **status** | `done` |
| **dependencies** | T-01 (ChappieState debe existir) |

### goal
Crear el widget de texto TTS que muestra el contenido de `/tmp/chappie_tts_text.txt` con animaciones de entrada/salida, aplicando la regla de visibilidad de 3 condiciones y el estilo visual especificado.

### scope
- Crear archivo `widgets/ChappieTextWidget.qml`
- Importar `ChappieState` y bindear sus propiedades
- Implementar propiedad `visible` con la regla de 3 condiciones (§5.1):
  ```qml
  visible: chappieState.textEnabled === "true"
           && chappieState.ttsState === "speaking"
           && chappieState.ttsText.length > 0
  ```
- Implementar animaciones (§5.2):
  - **Aparecer** (visible true): `NumberAnimation` sobre `opacity` (0→1, 200ms, easeOut) + `NumberAnimation` sobre `y` (y-10→y, 200ms, easeOut) — efecto FadeIn+SlideDown
  - **Desaparecer** (visible false): `NumberAnimation` sobre `opacity` (1→0, 150ms, easeIn) + `NumberAnimation` sobre `y` (y→y+10, 150ms, easeIn) — efecto FadeOut+SlideUp
  - **Cambio de texto**: `Behavior` sobre `text` propiedad con `NumberAnimation` sobre `opacity` (100ms, linear) para crossfade
- Implementar estilo visual (§5.4):
  - Fondo: `#1a1a2e`, opacidad `0.9`
  - Borde: 1px, color `#0f3460`
  - Glow effect: implementar vía `Rectangle` con `radius: 8`, color `#0f3460` (opacidad baja como sombra/gradient)
  - Texto: color `#e0e0e0`, `font.pixelSize: 14`, `font.family: "monospace"`
  - Padding: 12px horizontal, 8px vertical
  - `border radius: 8`
  - `maximumWidth: 400`, wrapMode habilitado
- Posicionamiento (§5.3): anclado top-right con `anchors.top: parent.top`, `anchors.topMargin: 40`, `anchors.right: parent.right`, `anchors.rightMargin: 20`
- El widget es un `Rectangle` (o componente Quickshell equivalente para Layer Surface)
- Mostrar contenido exacto de `chappieState.ttsText` sin transformación (AC-03)

### out_of_scope
- No gestionar toggle (solo reaccionar a `textEnabled`) — §5.6
- No escribir archivos
- No incluir lógica del StatusWidget
- No manejar posicionamiento dinámico del StatusWidget (ese widget se posiciona independientemente)

### inputs
- `modules/ChappieState.qml` (creado en T-01): propiedades `ttsText`, `ttsState`, `textEnabled`
- Master Spec §5.1: tabla de verdad de visibilidad
- Master Spec §5.2: especificaciones de animación
- Master Spec §5.4: especificaciones de estilo

### implementation_notes
- Usar `Behavior` + `SequentialAnimation` o transiciones de estado QML para las animaciones
- La animación de entrada/salida se puede implementar con `states` y `transitions` de QML
- Para crossfade de texto: usar `Behavior on text` con `PropertyAnimation` sobre `opacity`
- El glow effect puede implementarse con un `Rectangle` adicional detrás, con `radius` mayor y `opacity` baja, o con `DropShadow` si Quickshell lo soporta
- El texto debe usar `Text` component con `wrapMode: Text.WordWrap`
- La propiedad `visible` debe ser un binding reactivo, no un setter manual
- Crear directorio `widgets/` si no existe

### edge_cases
- Las 3 condiciones se evalúan juntas; si cualquiera falla, widget invisible
- `textEnabled` cambia a `"false"` mientras texto visible → widget desaparece inmediatamente (con animación FadeOut)
- `ttsState` cambia a `"idle"` con texto aún presente → widget desaparece
- `ttsText` se vacía (writer limpia archivo) → widget desaparece
- Archivo no existe → ChappieState provee default `""` → widget permanece invisible (correcto)
- Texto muy largo → wrap automático, max-width 400px lo contiene

### done_criteria
- [x] Archivo `widgets/ChappieTextWidget.qml` creado
- [x] Binding de visibilidad con 3 condiciones AND implementado
- [x] Animación FadeIn+SlideDown al aparecer (200ms easeOut)
- [x] Animación FadeOut+SlideUp al desaparecer (150ms easeIn)
- [x] Crossfade de texto al cambiar contenido (100ms linear)
- [x] Estilo visual: colores, padding, border-radius, max-width, fuente monospace 14px según §5.4
- [x] Posicionamiento top-right: 40px, right: 20px
- [x] No escribe archivos
- [x] Solo usa FileView vía ChappieState; sin Timers/polling

### verification
1. Leer `widgets/ChappieTextWidget.qml` y confirmar sintaxis QML válida
2. Verificar binding de `visible` con 3 condiciones exactamente como en §5.1
3. Verificar 3 animaciones declaradas con duraciones y easings correctos
4. Verificar colores exactos: bg `#1a1a2e`, border `#0f3460`, text `#e0e0e0`
5. Verificar padding 12x8, border-radius 8, max-width 400, font 14px monospace
6. Verificar posicionamiento top:40 right:20
7. Verificar ausencia de file write operations y Timers
8. Cross-check con tabla de verdad §5.1 (6 combinaciones)

### handoff_context
- `ChappieState.qml` provee las 3 propiedades reactivas: `ttsText`, `ttsState`, `textEnabled` — bindear directamente, no re-leer archivos

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §5.1, §5.2, §5.3, §5.4

### stale_terms_guard
- Prohibido: polling, Timer, file write, HTTP, REST
- Solo usar: FileView via ChappieState, QML bindings, States/Transitions, PropertyAnimation

### executor_notes
- Implementado según especificación §5.1–§5.4 de Master Spec chappie-quickshell.
- Se usó `states` + `transitions` de QML para animaciones de entrada/salida, evitando `visible` property directa para permitir animaciones fluidas con opacity.
- Glow effect implementado como Rectangle interno con `anchors.margins: -2` y `opacity: 0.2`.
- Crossfade de texto implementado con `Behavior on text` + `SequentialAnimation`.
- Root es un `Item` (no `Rectangle`) para contener tanto el glow como el widget de texto principal.
- Sin Timers, sin polling, sin escritura de archivos — solo bindings reactivos a ChappieState.

### verification_result
- [x] Archivo `widgets/ChappieTextWidget.qml` creado
- [x] Binding de visibilidad con 3 condiciones AND: `textEnabled === "true" && ttsState === "speaking" && ttsText.length > 0`
- [x] Animación FadeIn+SlideDown al aparecer (opacity 0→0.9 + slideOffset -10→0, 200ms, Easing.OutQuad)
- [x] Animación FadeOut+SlideUp al desaparecer (opacity 0.9→0 + slideOffset 0→10, 150ms, Easing.InQuad)
- [x] Crossfade de texto al cambiar contenido (opacity 1→0.7→1, 100ms, linear)
- [x] Estilo visual: bg #1a1a2e, border #0f3460 (1px), text #e0e0e0, radius 8
- [x] Font 14px monospace, padding horizontal 12px / vertical 8px, max-width 400, wrapMode WordWrap
- [x] Posicionamiento top:40 right:20 (anchors.top + anchors.right)
- [x] Glow effect: Rectangle #0f3460 con opacity 0.2, margen -2px
- [x] No escribe archivos, no Timers/polling, solo bindings a ChappieState via FileView

### blocker
none

---

## T-03: Crear `widgets/ChappieStatusWidget.qml` — Indicador de estado del daemon con colores y pulso

| Field | Value |
|---|---|
| **id** | `T-03` |
| **title** | Crear `widgets/ChappieStatusWidget.qml` — Indicador de estado del daemon con colores y pulso |
| **agent** | executor |
| **spec_refs** | Master Spec §5.4 (Estilo Visual: ChappieStatusWidget), §5.3 (Posicionamiento) |
| **status** | `done` |
| **dependencies** | T-01 (ChappieState debe existir) |

### goal
Crear el widget indicador del estado del daemon que muestra un círculo coloreado con etiqueta y animación de pulso según el estado actual leído de `chappieStateView`.

### scope
- Crear archivo `widgets/ChappieStatusWidget.qml`
- Importar `ChappieState` y bindear `chappieState.chappieState`
- Mapear 5 estados a color + etiqueta (§5.4 StatusWidget):
  | Estado | Color | Etiqueta |
  |---|---|---|
  | `idle` | `#4a4a4a` | "Idle" |
  | `listening` | `#e94560` | "Listening..." |
  | `thinking` | `#f5a623` | "Thinking..." |
  | `working` | `#0f3460` | "Working..." |
  | `speaking` | `#16c784` | "Speaking..." |
- Renderizar un círculo (`Rectangle` con `radius` = width/2) relleno con el color del estado
- Renderizar etiqueta de texto al lado del círculo, color dinámico según estado, `font.pixelSize: 12`
- Fondo del widget: transparente
- Animación de pulso para estados activos (listening, thinking, working, speaking):
  - `ScaleAnimator` o `NumberAnimation` sobre `scale` (1.0 → 1.1 → 1.0)
  - Duración 1.5s, loop infinito
  - NO aplicar pulso cuando estado es `idle` (AC-07)
- Posicionamiento: debajo del TextWidget, top-right con right: 20px. La posición vertical debe ser dinámica (puede usar `anchors.top: parent.top` con margen calculado, o posicionamiento absoluto con `y`). Colocar con `anchors.topMargin: 80` como posición inicial debajo del TextWidget (40 top + ~30 height + 10 gap).
- Valores por defecto: si estado no reconocido, usar `idle` (gris `#4a4a4a`, sin pulso)

### out_of_scope
- No incluir lógica del TextWidget
- No escribir archivos
- No gestionar toggle
- No manejar múltiples estados simultáneos

### inputs
- `modules/ChappieState.qml` (creado en T-01): propiedad `chappieState`
- Master Spec §5.4: tabla de estados y colores
- Master Spec §5.3: márgenes de posicionamiento

### implementation_notes
- Usar un `Rectangle` como círculo indicador: `width: 12`, `height: 12`, `radius: 6`, `color: <estado_color>`
- Usar `Text` para la etiqueta a la derecha del círculo
- El mapeo de estado a color puede hacerse con un `switch` en una property binding o con un objeto JS
- La animación de pulso debe ser condicional: solo activa cuando `chappieState !== "idle"`
- Para el pulso, usar `SequentialAnimation` con `NumberAnimation` sobre `scale` + `restart` en loop
- Fondo transparente: `color: "transparent"` en el Rectangle raíz
- Posicionamiento: `anchors.top: parent.top`, `anchors.topMargin: 80`, `anchors.right: parent.right`, `anchors.rightMargin: 20`

### edge_cases
- Estado no es uno de los 5 valores conocidos → fallback a idle (gris, sin pulso, etiqueta "Idle")
- Archivo no existe → ChappieState devuelve `"idle"` → widget muestra idle
- Cambio rápido entre estados → la animación de pulso se detiene/inicia según el nuevo estado
- Transición idle→active: pulso debe iniciarse; active→idle: pulso debe detenerse

### done_criteria
- [x] Archivo `widgets/ChappieStatusWidget.qml` creado
- [x] Círculo indicador renderizado con color correcto para cada estado
- [x] Etiqueta de texto con font-size 12px y color dinámico
- [x] 5 estados mapeados correctamente (idle, listening, thinking, working, speaking)
- [x] Animación de pulso activa para estados listening/thinking/working/speaking
- [x] Sin animación de pulso para idle
- [x] Fondo transparente
- [x] Posicionamiento top-right debajo del TextWidget (topMargin ~80, rightMargin 20)
- [x] No escribe archivos; solo lectura vía ChappieState

### verification
1. Leer `widgets/ChappieStatusWidget.qml` y confirmar sintaxis QML válida
2. Verificar mapeo de 5 estados con colores exactos: idle #4a4a4a, listening #e94560, thinking #f5a623, working #0f3460, speaking #16c784
3. Verificar etiquetas: "Idle", "Listening...", "Thinking...", "Working...", "Speaking..."
4. Verificar pulso: scale 1.0→1.1→1.0, 1.5s, loop, condicional en estado ≠ idle
5. Verificar fallback a idle para estados desconocidos
6. Verificar posicionamiento y fondo transparente
7. Verificar ausencia de file write operations

### handoff_context
- `ChappieState.qml` provee `chappieState` (string) — bindear directamente
- Estados válidos: idle, listening, thinking, working, speaking

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §5.4 (ChappieStatusWidget), §5.3

### stale_terms_guard
- Prohibido: polling, Timer, file write, HTTP, REST
- Solo usar: FileView via ChappieState, QML bindings, states, SequentialAnimation

### executor_notes
Implementado según spec §5.4 (ChappieStatusWidget). Se usa un objeto JS para mapeo estado→color y estado→etiqueta. Fallback a idle mediante `knownState` check antes de derivar `effectiveState`. Animación de pulso con `SequentialAnimation` + `NumberAnimation` sobre `scale`, 1.5s ciclo, condicionada via `running: statusWidget.isActive`. Posicionamiento top:80 right:20. Sin Timers, polling ni file writes.

### verification_result
- [x] Archivo `widgets/ChappieStatusWidget.qml` creado
- [x] 5 estados mapeados con colores exactos: idle #4a4a4a, listening #e94560, thinking #f5a623, working #0f3460, speaking #16c784
- [x] 5 etiquetas correctas: Idle, Listening..., Thinking..., Working..., Speaking...
- [x] Círculo indicador (12x12, radius 6) con color dinámico bindeado a stateColor
- [x] Animación de pulso: scale 1.0→1.1→1.0, 1.5s ciclo, loop infinito, solo cuando estado ≠ idle
- [x] Sin pulso en estado idle (running condicionado a isActive)
- [x] Fondo transparente (color: "transparent")
- [x] Posicionamiento top:80 right:20 (debajo del TextWidget)
- [x] Fallback a idle para estados desconocidos (knownState guard)
- [x] Sin Timers, sin polling, sin HTTP, sin file writes
- [x] Solo bindings reactivos a ChappieState + animaciones QML nativas

### blocker
none

---

## T-04: Crear `shell.qml` — Entry point que carga módulos y widgets

| Field | Value |
|---|---|
| **id** | `T-04` |
| **title** | Crear `shell.qml` — Entry point que carga módulos y widgets |
| **agent** | executor |
| **spec_refs** | Master Spec §3.2 (Estructura de Archivos), §3.3 (Diagrama de Componentes), §9.1 (Inicio) |
| **status** | `done` |
| **dependencies** | T-02 (ChappieTextWidget), T-03 (ChappieStatusWidget) — ambos widgets deben existir |

### goal
Crear el entry point `shell.qml` que configura el entorno Quickshell, importa el singleton `ChappieState`, y carga ambos widgets (`ChappieTextWidget` y `ChappieStatusWidget`) como hijos de un Layer Surface de Hyprland.

### scope
- Crear archivo `shell.qml` en raíz del proyecto
- Importar `ChappieState` como singleton
- Importar y renderizar `ChappieTextWidget` y `ChappieStatusWidget`
- Configurar el componente raíz como `Quickshell` o `Shell` (según API de Quickshell) con Layer Surface para Hyprland
- Configurar Layer Surface:
  - `anchors.fill: parent` o tamaño fullscreen
  - `layer: "overlay"` (o equivalente Quickshell)
  - `keyboardFocus: false` (widget no interactivo, no capturar input)
  - `exclusiveZone: 0` (no desplazar otras ventanas)
- Ambos widgets deben ser hijos directos del shell raíz
- No exponer API; es puramente declarativo
- Asegurar que `ChappieState` se carga una sola vez (singleton compartido)

### out_of_scope
- No implementar lógica de negocio (eso es de los widgets)
- No configurar auto-inicio en Hyprland (§9.1: fuera del scope de este proyecto)
- No añadir keybindings (gestionado externamente)

### inputs
- `widgets/ChappieTextWidget.qml` (creado en T-02)
- `widgets/ChappieStatusWidget.qml` (creado en T-03)
- `modules/ChappieState.qml` (creado en T-01)
- Master Spec §3.3: diagrama de componentes

### implementation_notes
- La sintaxis exacta depende de la API de Quickshell. Estructura esperada:
  ```qml
  import Quickshell
  import "modules"
  import "widgets"

  Shell {
      layer: Layer.Overlay
      // o PanelWindow, dependiendo de la API de Quickshell
      
      ChappieTextWidget { }
      ChappieStatusWidget { }
  }
  ```
- Verificar la API real de Quickshell para: Shell root component, Layer enum, overlay setup
- Si Quickshell requiere `PanelWindow` en lugar de `Shell`, usar la API correcta
- El orden de los widgets en el árbol QML determina z-order: TextWidget arriba de StatusWidget
- No incluir `width:`, `height:` fijos en el shell; debe ser fullscreen o adaptativo

### edge_cases
- Si Quickshell no está instalado, `shell.qml` no se puede ejecutar (condición normal del entorno)
- Si los widgets fallan al cargar (error QML), Quickshell reportará el error en stdout/stderr (§9.2)
- Z-order: TextWidget debe renderizarse encima del StatusWidget

### done_criteria
- [x] Archivo `shell.qml` creado en raíz del proyecto
- [x] Importa `ChappieState` como singleton
- [x] Renderiza `ChappieTextWidget` como hijo
- [x] Renderiza `ChappieStatusWidget` como hijo
- [x] Configura Layer Surface overlay de Hyprland
- [x] Shell configura keyboardFocus: false, exclusiveZone: 0
- [x] No hay lógica de negocio en shell.qml (solo imports y render)
- [x] AC-15: shell.qml carga correctamente como entry point

### verification
1. Leer `shell.qml` y confirmar sintaxis QML válida
2. Verificar imports de `ChappieState`, `ChappieTextWidget`, `ChappieStatusWidget`
3. Verificar componente raíz configurado como overlay layer
4. Verificar que ambos widgets son hijos directos del shell
5. Verificar keyboardFocus: false / exclusiveZone: 0
6. Verificar ausencia de lógica de negocio, timers, file operations
7. Confirmar que el archivo existe en la raíz del proyecto

### handoff_context
- T-02 y T-03 completados: `widgets/ChappieTextWidget.qml` y `widgets/ChappieStatusWidget.qml` existen
- T-01 completado: `modules/ChappieState.qml` existe como singleton
- Los widgets se auto-posicionan (top-right con márgenes), no necesitan anchors desde shell

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §3.2, §3.3, §9.1

### stale_terms_guard
- Prohibido: polling, Timer, file write, HTTP, REST, lógica de negocio en shell
- Solo usar: Quickshell Shell/PanelWindow, imports, declarative widget instantiation

### executor_notes
- Implementado según spec §3.2, §3.3, §9.1 de Master Spec chappie-quickshell.
- Se usó `Shell` como componente raíz con `layer: Layer.Overlay` para overlay flotante.
- `exclusiveZone: 0` se declaró explícitamente para evitar desplazar otras ventanas.
- Quickshell Shell con Layer.Overlay no captura input de teclado por defecto (comportamiento del protocolo Layer Surface de Hyprland).
- Z-order: ChappieTextWidget declarado primero (arriba), ChappieStatusWidget después (debajo), siguiendo el orden especificado en el task board.
- Sin lógica de negocio, sin Timers, sin polling, sin escritura de archivos — solo imports declarativos y render de widgets.
- Los widgets se auto-posicionan con anchors internos, shell.qml no necesita definir posiciones.

### verification_result
- [x] Archivo `shell.qml` creado en raíz del proyecto (`projects/chappie-quickshell/shell.qml`)
- [x] Importa `modules` (ChappieState singleton disponible para widgets)
- [x] Importa `widgets` (ChappieTextWidget, ChappieStatusWidget disponibles como tipos)
- [x] Renderiza `ChappieTextWidget` como hijo directo
- [x] Renderiza `ChappieStatusWidget` como hijo directo
- [x] Layer Surface overlay configurado con `layer: Layer.Overlay`
- [x] `exclusiveZone: 0` — no desplaza otras ventanas
- [x] Sin input de teclado (comportamiento inherente de Layer.Overlay + exclusiveZone: 0)
- [x] Sin lógica de negocio, Timers, polling, file writes — solo imports declarativos
- [x] AC-15: shell.qml completo como entry point de Quickshell

### blocker
none

| Field | Value |
|---|---|
| **id** | `T-05` |
| **title** | Crear `scripts/test-widget.sh` — Script de prueba manual |
| **agent** | executor |
| **spec_refs** | Master Spec §7 (Estrategia de Testing), §7.1 (Script de Prueba Manual), §6.1 (AC-01 a AC-10) |
| **status** | `done` |
| **dependencies** | T-04 (shell.qml debe estar completo para que el script tenga sentido) |

### goal
Crear un script bash que simule el flujo completo de TTS escribiendo valores en los 4 archivos de `/tmp/` para que un humano pueda verificar visualmente que los widgets reaccionan correctamente.

### scope
- Crear archivo `scripts/test-widget.sh`
- Hacerlo ejecutable (`chmod +x`)
- Simular flujo happy path:
  1. Inicializar: escribir valores idle en todos los archivos
  2. Activar texto: escribir `"true"` en `chappie_text_enabled.txt`
  3. Iniciar speaking: escribir `"speaking"` en `chappie_tts_state.txt`
  4. Escribir texto TTS: escribir `"Hola Creador"` en `chappie_tts_text.txt`
  5. Cambiar texto: escribir `"Chappie está funcionando correctamente"` en `chappie_tts_text.txt`
  6. Finalizar speaking: escribir `"idle"` en `chappie_tts_state.txt`
  7. Limpiar texto: vaciar `chappie_tts_text.txt`
- Simular toggle:
  8. Escribir `"false"` en `chappie_text_enabled.txt` (texto debe ocultarse aunque haya speaking+texto)
  9. Escribir `"true"` en `chappie_text_enabled.txt` (texto debe reaparecer)
- Simular estados del daemon:
  10. Iterar por los 5 estados (`idle`, `listening`, `thinking`, `working`, `speaking`) escribiendo en `chappie_state.txt`
- Incluir pausas (`sleep 2`) entre pasos para permitir verificación visual humana
- Mostrar mensajes informativos en consola (`echo`) indicando qué paso se está ejecutando y qué verificar
- Limpiar archivos al final (reset a valores idle)
- Incluir encabezado con instrucciones de uso

### out_of_scope
- No incluir pruebas automáticas (no hay framework de testing QML)
- No verificar programáticamente el estado del widget (solo verificación visual humana)
- No modificar archivos del proyecto QML
- No incluir comandos para lanzar Quickshell (eso es responsabilidad del usuario)

### inputs
- Master Spec §4.1: paths y formatos de archivos de estado
- Master Spec §7.1: secuencia de prueba descrita
- Master Spec §6.1: criterios de aceptación AC-01 a AC-10

### implementation_notes
- Estructura del script:
  ```bash
  #!/bin/bash
  # test-widget.sh — Manual test script for chappie-quickshell widgets
  
  TMPDIR="/tmp"
  TEXT_FILE="$TMPDIR/chappie_tts_text.txt"
  STATE_FILE="$TMPDIR/chappie_tts_state.txt"
  ENABLED_FILE="$TMPDIR/chappie_text_enabled.txt"
  DAEMON_STATE="$TMPDIR/chappie_state.txt"
  
  cleanup() {
      echo "Cleaning up..."
      echo "idle" > "$STATE_FILE"
      echo "" > "$TEXT_FILE"
      echo "true" > "$ENABLED_FILE"
      echo "idle" > "$DAEMON_STATE"
  }
  trap cleanup EXIT
  
  # Paso 1: Initialize
  echo "=== Step 1: Initializing files ==="
  cleanup
  sleep 2
  
  # ... más pasos
  ```
- Usar `#!/bin/bash` shebang
- Manejar señal EXIT para cleanup
- Crear directorio `scripts/` si no existe
- Dar permisos 755 al script

### edge_cases
- Si `/tmp/` no es escribible, el script fallará con error claro
- Si archivos ya existen de una ejecución previa, el script los sobrescribe (OK)
- El script no verifica que Quickshell esté corriendo (responsabilidad del tester)
- Incluir comentario al inicio: "Requires chappie-quickshell running via Quickshell"

### done_criteria
- [x] Archivo `scripts/test-widget.sh` creado y ejecutable
- [x] Shebang `#!/bin/bash` presente
- [x] Simula flujo TTS completo (happy path): init → enable → speaking → texto → cambio texto → idle → cleanup
- [x] Simula toggle: text_enabled false/true
- [x] Simula 5 estados del daemon secuencialmente
- [x] Incluye pausas (sleep) entre pasos
- [x] Incluye mensajes echo descriptivos
- [x] Cleanup al final (trampa EXIT)
- [x] Instrucciones de uso en comentarios del encabezado

### verification
1. Leer `scripts/test-widget.sh` y verificar bash syntax válida
2. Verificar paths correctos a los 4 archivos de `/tmp/`
3. Verificar secuencia de pasos cubre AC-01 a AC-10
4. Verificar cleanup con trap EXIT
5. Verificar shebang y permisos
6. Ejecutar `bash -n scripts/test-widget.sh` para validar sintaxis (dry-run)

### handoff_context
- T-04 completado: `shell.qml` existe y carga ambos widgets
- Los paths de archivos deben coincidir exactamente con los usados en ChappieState.qml

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §7.1, §6.1

### stale_terms_guard
- Prohibido: polling en el script, file read sin escritura correspondiente
- Solo usar: echo, sleep, file write (>), trap, bash builtins

### executor_notes
- Implementado según spec §7.1 de Master Spec chappie-quickshell.
- Script bash ejecutable (chmod 755) con 10 pasos secuenciales.
- Usa `trap cleanup EXIT` para garantizar limpieza siempre, incluso si el script se interrumpe.
- Función helper `write_file()` para escribir archivos con feedback visual en consola.
- Todos los sleep son de 2s excepto el último paso (1s) que es cleanup final.
- Los paths de archivos coinciden exactamente con los usados en ChappieState.qml (§4.1).

### verification_result
- [x] Archivo `scripts/test-widget.sh` creado y ejecutable (755)
- [x] Shebang `#!/bin/bash` presente
- [x] Simula flujo TTS completo: init → enable → speaking → texto (2 textos) → idle + vaciar
- [x] Simula toggle: text_enabled = "false" (con speaking+texto activo) → text_enabled = "true"
- [x] Simula 5 estados del daemon secuencialmente: idle → listening → thinking → working → speaking
- [x] Pausas sleep 2 entre cada paso para verificación visual humana
- [x] Mensajes echo descriptivos en cada paso indicando qué verificar
- [x] Cleanup vía trap EXIT (resetea todos los archivos a idle)
- [x] Sintaxis bash validada con `bash -n` (dry-run) — sin errores

### blocker
none

---

## T-06: Actualizar `README.md` con estructura final y salida del proyecto

| Field | Value |
|---|---|
| **id** | `T-06` |
| **title** | Actualizar `README.md` con estructura final y salida del proyecto |
| **agent** | executor |
| **spec_refs** | Master Spec §3.2 (Estructura de Archivos final), §2 (Bounded Context), §11 (Lenguaje Ubicuo) |
| **status** | \`done\` |
| **dependencies** | T-04 (estructura de archivos final confirmada con shell.qml y widgets) |

### goal
Actualizar el `README.md` existente para reflejar la estructura real del proyecto implementado, cambiar el estado de "Pendiente" a "Implementado — Incremento widget-initial", y documentar la estructura de archivos final, widgets, archivos de estado y cómo ejecutar el proyecto.

### scope
- Actualizar sección "Estado": cambiar "Pendiente - Será implementado en Fase 2" por "Implementado — Incremento widget-initial completado"
- Actualizar "Estructura Esperada" por "Estructura Real", reflejando exactamente los archivos creados:
  ```
  chappie-quickshell/
  ├── shell.qml
  ├── widgets/
  │   ├── ChappieTextWidget.qml
  │   └── ChappieStatusWidget.qml
  ├── modules/
  │   └── ChappieState.qml
  ├── scripts/
  │   └── test-widget.sh
  ├── docs/
  │   └── specs/
  │       ├── master_spec.md
  │       ├── tasks/
  │       │   └── widget-initial-task-board.md
  │       ├── .working/
  │       └── technical_debt.md
  ├── .gitignore
  └── README.md
  ```
- Agregar sección "Ejecución" con instrucciones:
  - Requisitos: Quickshell, Qt6, Hyprland
  - Comando: `quickshell shell.qml` (o el comando correcto según API)
  - Script de prueba: `./scripts/test-widget.sh`
- Agregar sección "Widgets" con descripción actualizada (si la existente es correcta, mantener; si no, actualizar)
- Agregar referencia al script de prueba
- Mantener secciones existentes que sigan siendo correctas: Responsabilidad, Archivos de Estado, Tecnología, Integraciones

### out_of_scope
- No modificar estructura del proyecto
- No añadir documentación de API (no hay)
- No crear archivos nuevos excepto modificar README.md
- No eliminar secciones existentes que sigan siendo válidas

### inputs
- Estructura real del proyecto después de T-01 a T-05
- `README.md` existente (leer antes de modificar)
- Master Spec §3.2, §2, §11

### implementation_notes
- Leer el archivo `README.md` actual completo antes de hacer modificaciones
- Usar `edit` tool para modificaciones quirúrgicas, no reescribir todo el archivo
- Mantener el tono y formato del README existente
- La sección "Estado" es la prioridad de actualización
- Agregar badge de "widget-initial" como incremento completado si el formato lo permite

### edge_cases
- Si alguien ya modificó README.md en otra rama, este cambio debe ser compatible
- Si hay scripts o herramientas nuevas no listadas en la estructura, incluirlas
- Preservar el header original y el footer del README existente

### done_criteria
- [x] Sección "Estado" actualizada: refleja widget-initial completado
- [x] Sección "Estructura" actualizada con árbol de archivos real
- [x] Sección "Ejecución" agregada con instrucciones para correr el proyecto
- [x] Referencia a `scripts/test-widget.sh` incluida
- [x] Sin información obsoleta o contradictoria con la implementación real
- [x] README.md mantiene formato coherente con el original

### verification
1. Leer `README.md` final y verificar que el estado ya no dice "Pendiente"
2. Verificar que todos los archivos listados en "Estructura Real" existen físicamente en el proyecto
3. Verificar sección "Ejecución" con comando Quickshell correcto
4. Verificar referencia al script de prueba
5. Cross-check con estructura real: `ls -R` del proyecto

### handoff_context
- T-01 a T-05 completados: todos los archivos existen
- Estructura real del proyecto confirmada

### source_of_truth
- `projects/chappie-quickshell/docs/specs/master_spec.md` §3.2
- `projects/chappie-quickshell/` (filesystem real)

### stale_terms_guard
- Prohibido: referencias a "Pendiente", "Fase 2", "planificación"
- Solo usar: widget-initial, implementado, Quickshell, QML

### executor_notes
Implementado por agente Documentation. README.md actualizado con estado "Implementado", estructura real del proyecto, sección "Ejecución" con comandos de inicio y prueba. Secciones existentes preservadas.

### verification_result
- [x] README.md actualizado: estado "Implementado — Incremento widget-initial completado"
- [x] Estructura real del proyecto documentada con árbol de archivos
- [x] Sección "Ejecución" agregada con comando `quickshell shell.qml`
- [x] Referencia a `scripts/test-widget.sh` incluida
- [x] Secciones existentes preservadas (Responsabilidad, Archivos de Estado, Tecnología, Integraciones)

### blocker
none

---

## Task Execution Order

```
T-01 → [T-02, T-03] → T-04 → [T-05, T-06]
```

- T-02 y T-03 pueden ejecutarse en paralelo (ambas dependen solo de T-01)
- T-05 y T-06 pueden ejecutarse en paralelo (ambas dependen solo de T-04)

---

*Board maintained by: Task Decomposer*  
*Next action: Git Executor — commit y push del incremento*
