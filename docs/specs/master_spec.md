# Master Spec - chappie-quickshell

**Lifecycle Status:** `awaiting-human-plan-approval`  
**Owner:** Cris  
**Project Path:** `projects/chappie-quickshell/`  
**Branch:** `feature/widget-initial`  
**Última actualización:** 2026-06-15

---

## 1. Propósito del Proyecto

chappie-quickshell es el widget visual del ecosistema Chappie. Su responsabilidad es mostrar en pantalla:

1. **Texto TTS**: Lo que Chappie está diciendo en tiempo real.
2. **Estado del sistema**: El estado actual del daemon (idle, listening, thinking, working, speaking).

El widget se ejecuta como un shell de Quickshell (framework QML/Qt6 para Hyprland) y lee archivos de estado escritos por `chappie-daemon` y `chappie-notification` en `/tmp/`.

---

## 2. Bounded Context

| Bounded Context | Responsabilidad | Lenguaje Ubicuo |
|---|---|---|
| **Notification UI** | Renderizado de widgets visuales, lectura de archivos de estado, toggle de visibilidad, animaciones | "widget", "overlay", "texto", "estado", "toggle", "glow" |

---

## 3. Arquitectura

### 3.1 Stack Tecnológico

| Capa | Tecnología | Justificación |
|---|---|---|
| Runtime | Quickshell (QML/Qt6) | Framework nativo para widgets de escritorio en Hyprland |
| Lenguaje | QML | Declarativo, bindings reactivos, ideal para UI |
| Lectura de archivos | `FileView` de Quickshell | Watch nativo de cambios en archivos, sincronización automática |
| Posicionamiento | Hyprland Layer Surface | Overlay sobre el compositor, posiciones fijas |

### 3.2 Estructura de Archivos

```
chappie-quickshell/
├── shell.qml                      # Entry point: carga módulos y widgets
├── widgets/
│   ├── ChappieTextWidget.qml      # Widget de texto TTS
│   └── ChappieStatusWidget.qml    # Widget de estado del daemon
├── modules/
│   └── ChappieState.qml           # Singleton: estado compartido (FileView)
├── docs/
│   └── specs/
│       ├── master_spec.md
│       ├── .working/
│       └── technical_debt.md
├── .gitignore
└── README.md
```

### 3.3 Diagrama de Componentes

```
┌─────────────────────────────────────────────────────────────┐
│                    shell.qml (Entry Point)                    │
│                                                              │
│  ┌──────────────────────┐   ┌───────────────────────────┐  │
│  │  ChappieState         │   │                           │  │
│  │  (Singleton Module)   │   │   widgets/                │  │
│  │                       │   │   ├── ChappieTextWidget   │  │
│  │  FileView instances:  │   │   └── ChappieStatusWidget │  │
│  │  - tts_text.txt       │   │                           │  │
│  │  - tts_state.txt      │   └───────────────────────────┘  │
│  │  - text_enabled.txt   │                                   │
│  │  - chappie_state.txt  │                                   │
│  └──────────────────────┘                                   │
│                                                              │
│  Lectura: /tmp/chappie_*.txt                                 │
│  Escritura: Ninguna (read-only consumer)                     │
└─────────────────────────────────────────────────────────────┘
```

### 3.4 Patrones de Diseño Aplicados

| Patrón | Dónde | Justificación | Alternativa descartada |
|---|---|---|---|
| **Singleton** (nativo QML) | `ChappieState.qml` | Estado compartido entre widgets; Quickshell provee `pragma Singleton` | Pasar propiedades manualmente entre widgets (acoplamiento excesivo) |
| **Observer** (nativo FileView) | Lectura de archivos | FileView de Quickshell observa cambios en archivos automáticamente | Polling con Timer (ineficiente, latencia) |
| **State** (enum + switch QML) | Mapeo de estado a visual | 5 estados del daemon con representación visual distinta | Clases State separadas (over-engineering para QML declarativo) |

---

## 4. Contratos de Integración

### 4.1 Archivos de Estado (Read-Only)

chappie-quickshell es **exclusivamente consumidor** de archivos de estado. Nunca escribe en ellos.

#### 4.1.1 `/tmp/chappie_tts_text.txt`

| Aspecto | Detalle |
|---|---|
| **Writer** | chappie-notification (tts_consumer) |
| **Reader** | ChappieTextWidget (via ChappieState) |
| **Format** | Texto plano, UTF-8 |
| **Contenido** | Texto que Chappie está diciendo |
| **Sync** | FileView watch (reactivo) |
| **Vaciado** | El writer limpia el archivo al finalizar TTS |

#### 4.1.2 `/tmp/chappie_tts_state.txt`

| Aspecto | Detalle |
|---|---|
| **Writer** | chappie-daemon (POST /play-tts handler) |
| **Reader** | ChappieTextWidget (via ChappieState) |
| **Format** | Texto plano, una línea |
| **Valores válidos** | `"speaking"` \| `"idle"` |
| **Sync** | FileView watch (reactivo) |
| **Semántica** | `speaking` = mostrar texto; `idle` = ocultar texto |

#### 4.1.3 `/tmp/chappie_text_enabled.txt`

| Aspecto | Detalle |
|---|---|
| **Writer** | chappie-daemon (client.sh TOGGLE_TEXT) |
| **Reader** | ChappieTextWidget (via ChappieState) |
| **Format** | Texto plano, una línea |
| **Valores válidos** | `"true"` \| `"false"` |
| **Sync** | FileView watch (reactivo) |
| **Semántica** | `true` = widget visible (si hay texto); `false` = widget oculto siempre |
| **Toggle** | Atajo `SUPER+ALT+T` (gestionado por chappie-daemon/Hyprland) |

#### 4.1.4 `/tmp/chappie_state.txt`

| Aspecto | Detalle |
|---|---|
| **Writer** | chappie-daemon |
| **Reader** | ChappieStatusWidget (via ChappieState) |
| **Format** | Texto plano, una línea |
| **Valores válidos** | `"idle"` \| `"listening"` \| `"thinking"` \| `"working"` \| `"speaking"` |
| **Sync** | FileView watch (reactivo) |

### 4.2 Matriz de Integración

| Archivo | Writer Externo | Widget Lector | Módulo Lector |
|---|---|---|---|
| `/tmp/chappie_tts_text.txt` | chappie-notification | ChappieTextWidget | ChappieState |
| `/tmp/chappie_tts_state.txt` | chappie-daemon | ChappieTextWidget | ChappieState |
| `/tmp/chappie_text_enabled.txt` | chappie-daemon | ChappieTextWidget | ChappieState |
| `/tmp/chappie_state.txt` | chappie-daemon | ChappieStatusWidget | ChappieState |

---

## 5. Reglas de Negocio

### 5.1 Visibilidad del Widget de Texto (ChappieTextWidget)

El widget de texto es visible **solo** cuando se cumplen **todas** las condiciones:

1. `chappie_text_enabled.txt` contiene `"true"`
2. `chappie_tts_state.txt` contiene `"speaking"`
3. `chappie_tts_text.txt` contiene texto no vacío

**Tabla de verdad:**

| text_enabled | tts_state | tts_text | Widget Visible |
|---|---|---|---|
| true | speaking | "Hola Creador" | **SÍ** |
| true | speaking | "" (vacío) | NO |
| true | idle | "Hola Creador" | NO |
| true | idle | "" | NO |
| false | speaking | "Hola Creador" | NO |
| false | idle | "" | NO |

### 5.2 Animaciones

| Evento | Animación | Duración | Easing |
|---|---|---|---|
| Widget aparece (visible: false → true) | FadeIn + SlideDown | 200ms | easeOut |
| Widget desaparece (visible: true → false) | FadeOut + SlideUp | 150ms | easeIn |
| Cambio de texto durante speaking | Crossfade | 100ms | linear |

### 5.3 Posicionamiento

| Widget | Posición | Margen |
|---|---|---|
| ChappieTextWidget | Arriba a la derecha, debajo de la barra de estado de Hyprland | top: 40px, right: 20px |
| ChappieStatusWidget | Arriba a la derecha, debajo del ChappieTextWidget | top: dinámico, right: 20px |

### 5.4 Estilo Visual

#### ChappieTextWidget
- Fondo: `#1a1a2e` con opacidad 0.9
- Borde: 1px, color `#0f3460`, con glow effect (radius: 8, color: `#0f3460`)
- Texto: color `#e0e0e0`, font-size: 14px, font-family: monospace
- Padding: 12px horizontal, 8px vertical
- Border radius: 8px
- Max width: 400px (text wrapping habilitado)

#### ChappieStatusWidget
- Fondo: transparente
- Ícono/indicador: círculo con color según estado
- Estados y colores:

| Estado | Color | Etiqueta |
|---|---|---|
| idle | `#4a4a4a` (gris) | "Idle" |
| listening | `#e94560` (rojo) | "Listening..." |
| thinking | `#f5a623` (amarillo) | "Thinking..." |
| working | `#0f3460` (azul) | "Working..." |
| speaking | `#16c784` (verde) | "Speaking..." |

- Texto: color dinámico según estado, font-size: 12px
- Animación del indicador: pulso suave (scale 1.0 → 1.1 → 1.0, duración 1.5s, loop) para estados activos (listening, thinking, working, speaking)

### 5.5 Comportamiento de Lectura

- Todos los archivos se leen mediante `FileView` de Quickshell.
- FileView provee watch nativo: cuando el archivo cambia en disco, la propiedad QML se actualiza automáticamente.
- No se implementa polling ni timers para lectura.
- Si un archivo no existe al inicio, el valor por defecto es:
  - `chappie_tts_text.txt` → `""` (vacío)
  - `chappie_tts_state.txt` → `"idle"`
  - `chappie_text_enabled.txt` → `"true"` (habilitado por defecto)
  - `chappie_state.txt` → `"idle"`

### 5.6 Toggle de Visibilidad

- El toggle `SUPER+ALT+T` **NO** es gestionado por chappie-quickshell.
- chappie-daemon (o Hyprland directamente) escribe `"true"` o `"false"` en `/tmp/chappie_text_enabled.txt`.
- chappie-quickshell solo reacciona al cambio del archivo.

---

## 6. Criterios de Aceptación

### 6.1 Funcionales

- [ ] **AC-01**: El widget de texto aparece con animación FadeIn+SlideDown cuando `tts_state` cambia a `"speaking"`, `text_enabled` es `"true"` y `tts_text` no está vacío.
- [ ] **AC-02**: El widget de texto desaparece con animación FadeOut+SlideUp cuando cualquiera de las 3 condiciones de visibilidad deja de cumplirse.
- [ ] **AC-03**: El widget de texto muestra el contenido exacto de `/tmp/chappie_tts_text.txt` sin transformación.
- [ ] **AC-04**: El widget de texto se oculta completamente cuando `text_enabled` es `"false"`, independientemente de los otros archivos.
- [ ] **AC-05**: El widget de estado muestra el indicador de color y etiqueta correctos para cada uno de los 5 estados del daemon.
- [ ] **AC-06**: El indicador del widget de estado tiene animación de pulso para estados activos (listening, thinking, working, speaking).
- [ ] **AC-07**: El indicador del widget de estado NO tiene animación de pulso cuando el estado es `idle`.
- [ ] **AC-08**: Ambos widgets se posicionan arriba a la derecha con los márgenes especificados.
- [ ] **AC-09**: Los widgets reaccionan a cambios en archivos de estado en menos de 500ms (FileView nativo).
- [ ] **AC-10**: Si un archivo de estado no existe al inicio, los valores por defecto se aplican correctamente.

### 6.2 No Funcionales

- [ ] **AC-11**: El consumo de CPU en idle (sin cambios de estado) es < 1%.
- [ ] **AC-12**: El consumo de RAM es < 50MB.
- [ ] **AC-13**: No hay polling ni timers para lectura de archivos (solo FileView watch).
- [ ] **AC-14**: El widget no escribe en ningún archivo de `/tmp/` (read-only consumer).
- [ ] **AC-15**: El shell.qml carga correctamente como entry point de Quickshell.

---

## 7. Estrategia de Testing

Dado que chappie-quickshell es un proyecto QML/Qt6 sin framework de tests unitarios estándar en Quickshell:

| Tipo | Herramienta | Cobertura esperada |
|---|---|---|
| Pruebas manuales | Escritura de archivos en `/tmp/` + verificación visual | 100% de AC funcionales |
| Smoke test | Script bash que simula el flujo completo de TTS | Happy path + toggle |

### 7.1 Script de Prueba Manual

Se creará un script `scripts/test-widget.sh` que:
1. Escribe valores en los archivos de `/tmp/` simulando el flujo de TTS.
2. Verifica visualmente que los widgets reaccionan correctamente.
3. Prueba el toggle escribiendo `true`/`false` en `chappie_text_enabled.txt`.

---

## 8. Seguridad

| Aspecto | Implementación |
|---|---|
| Lectura exclusiva | El widget solo lee archivos, nunca escribe |
| Sin red | No hay conexiones de red; solo filesystem local |
| Sin credenciales | No maneja API keys ni secretos |
| Path hardcoding | Las rutas `/tmp/chappie_*.txt` están hardcodeadas (aceptable para uso local) |

---

## 9. Operación

### 9.1 Inicio

- Quickshell carga `shell.qml` como entry point.
- Quickshell debe estar configurado para auto-inicio en Hyprland (fuera del scope de este proyecto).

### 9.2 Logs

- Quickshell provee logs propios vía stdout/stderr.
- No se implementa logging adicional en QML.

### 9.3 Health Check

- No aplica. El widget es pasivo; si los archivos no cambian, simplemente no hay actualización visual.

---

## 10. Dependencias Externas

| Dependencia | Tipo | Criticalidad | Fallback |
|---|---|---|---|
| Quickshell | Runtime | Alta | N/A (requisito del sistema) |
| Qt6 | Runtime | Alta | N/A (dependencia de Quickshell) |
| Hyprland | Compositor | Alta | N/A (Layer Surface requiere Hyprland) |
| Archivos `/tmp/chappie_*.txt` | Filesystem | Alta | Valores por defecto si no existen |

---

## 11. Lenguaje Ubicuo Local

| Término | Definición |
|---|---|
| Widget | Elemento visual renderizado por Quickshell |
| Overlay | Capa visual sobre el compositor Hyprland |
| FileView | Mecanismo nativo de Quickshell para leer archivos con watch reactivo |
| Toggle | Activación/desactivación de la visibilidad del widget de texto |
| Glow | Efecto visual de resplandor alrededor del borde del widget |
| Pulse | Animación de escala cíclica en el indicador de estado |
| Layer Surface | Protocolo de Hyprland para superficies overlay |

---

## 12. Suposiciones y Restricciones

### Suposiciones
1. Quickshell está instalado y funcional en el sistema.
2. Hyprland está corriendo como compositor.
3. Los archivos `/tmp/chappie_*.txt` son escritos por chappie-daemon y chappie-notification antes de que el widget los lea (o el widget usa valores por defecto).
4. El toggle `SUPER+ALT+T` es gestionado externamente (Hyprland keybind → chappie-daemon → archivo).

### Restricciones
1. No se soportan múltiples monitores en esta iteración (un solo widget en pantalla principal).
2. No se implementa configuración de posición/estilo vía archivo (hardcoded en QML).
3. No se implementa historial de textos TTS (solo el texto actual).

---

## 13. Historial de Cambios

| Fecha | Cambio | Autor |
|---|---|---|
| 2026-06-15 | Creación inicial de Master Spec | Planner (SDD) |

---

*Documento mantenido por: Cris*  
*Próxima revisión: Al cerrar el incremento `widget-initial`*
