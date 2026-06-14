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

**Pendiente** - Será implementado en Fase 2

## Estructura Esperada

```
chappie-quickshell/
├── shell.qml                      # Shell principal
├── widgets/
│   ├── ChappieTextWidget.qml      # Widget de texto TTS
│   └── ChappieStatusWidget.qml    # Widget de estado
├── modules/
│   └── ChappieState.qml           # Singleton para estado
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
