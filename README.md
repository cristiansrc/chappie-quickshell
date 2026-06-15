# chappie-quickshell

**Widget de Quickshell para visualización de texto TTS y estado de Chappie**

---

## Responsabilidad

- Mostrar texto de lo que Chappie está diciendo
- Toggle de visualización con atajo (SUPER+ALT+T)
- Mostrar estado de Chappie (escuchando, pensando, trabajando, hablando)
- Animaciones de entrada/salida
- Integración con Hyprland

## Estado

**Implementado** — Incremento widget-initial completado

## Estructura Real

```
chappie-quickshell/
├── shell.qml                      # Entry point (carga módulos y widgets)
├── widgets/
│   ├── ChappieTextWidget.qml      # Widget de texto TTS
│   └── ChappieStatusWidget.qml    # Widget de estado del daemon
├── modules/
│   └── ChappieState.qml           # Singleton: FileView + estado compartido
├── scripts/
│   └── test-widget.sh             # Script de prueba manual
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

## Widgets

### ChappieTextWidget
- Posición: Arriba a la derecha, debajo de la barra
- Lee: `/tmp/chappie_tts_text.txt`, `/tmp/chappie_tts_state.txt`, `/tmp/chappie_text_enabled.txt`
- Muestra texto con animación de entrada/salida
- Estilo: Fondo semi-transparente, borde con glow, texto blanco

### ChappieStatusWidget
- Posición: Arriba a la derecha, debajo del texto
- Lee: `/tmp/chappie_state.txt`
- Muestra ícono/animación según estado
- Estados: idle, listening, thinking, working, speaking

## Ejecución

### Requisitos
- Quickshell (framework QML/Qt6 para Hyprland)
- Qt6
- Hyprland

### Iniciar el widget
```bash
quickshell shell.qml
```

### Probar manualmente
```bash
./scripts/test-widget.sh
```
Este script simula el flujo completo de TTS escribiendo en los archivos de `/tmp/`.

## Archivos de Estado (Lee)

- `/tmp/chappie_tts_text.txt` - Texto TTS actual
- `/tmp/chappie_tts_state.txt` - Estado TTS (speaking/idle)
- `/tmp/chappie_text_enabled.txt` - Toggle de texto (true/false)
- `/tmp/chappie_state.txt` - Estado del daemon

## Tecnología

- QML/Qt6
- Quickshell framework
- FileView para lectura de archivos en tiempo real

## Integraciones

- **chappie-daemon:** Lee archivos de estado
- **chappie-notification:** Lee archivos de estado
- **Hyprland:** Layer surface para overlay

---

*Proyecto parte del workspace chappie-workspace*
