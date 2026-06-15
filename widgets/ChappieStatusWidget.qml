import Quickshell
import "modules" as Modules

/**
 * ChappieStatusWidget — Indicador de estado del daemon Chappie.
 *
 * Muestra un círculo coloreado con etiqueta que refleja el estado actual
 * del daemon (idle, listening, thinking, working, speaking) según el archivo
 * /tmp/chappie_state.txt leído vía ChappieState.
 *
 * - Estados activos (listening, thinking, working, speaking): animación de pulso
 * - Estado idle: sin pulso, color gris
 * - Estados desconocidos: fallback a idle
 */
Rectangle {
    id: statusWidget
    color: "transparent"

    // ────────────────────────────────────────────────────────────────
    // Posicionamiento: top-right debajo del TextWidget
    // topMargin: 40 (TextWidget) + ~30 (altura TextWidget) + 10 (gap) = 80
    // ────────────────────────────────────────────────────────────────
    anchors.top: parent.top
    anchors.topMargin: 80
    anchors.right: parent.right
    anchors.rightMargin: 20

    // Ajustar tamaño al contenido del Row
    width: row.implicitWidth
    height: row.implicitHeight

    // ────────────────────────────────────────────────────────────────
    // Estado bindeado al singleton ChappieState
    // ────────────────────────────────────────────────────────────────
    readonly property string currentState: Modules.ChappieState.chappieState

    // ────────────────────────────────────────────────────────────────
    // Mapeo de estados a color (según §5.4 de la Master Spec)
    // ────────────────────────────────────────────────────────────────
    readonly property var stateColors: ({
        "idle": "#4a4a4a",
        "listening": "#e94560",
        "thinking": "#f5a623",
        "working": "#0f3460",
        "speaking": "#16c784"
    })

    // ────────────────────────────────────────────────────────────────
    // Mapeo de estados a etiqueta (según §5.4 de la Master Spec)
    // ────────────────────────────────────────────────────────────────
    readonly property var stateLabels: ({
        "idle": "Idle",
        "listening": "Listening...",
        "thinking": "Thinking...",
        "working": "Working...",
        "speaking": "Speaking..."
    })

    // ────────────────────────────────────────────────────────────────
    // Fallback: si el estado no es uno de los 5 conocidos, usar idle
    // ────────────────────────────────────────────────────────────────
    readonly property bool knownState: currentState === "idle"
        || currentState === "listening"
        || currentState === "thinking"
        || currentState === "working"
        || currentState === "speaking"

    readonly property string effectiveState: knownState ? currentState : "idle"

    /// Color del estado actual (fallback a gris idle)
    readonly property color stateColor: stateColors[effectiveState]

    /// Etiqueta del estado actual (fallback a "Idle")
    readonly property string stateLabel: stateLabels[effectiveState]

    /// true si el daemon está en un estado activo (no idle)
    readonly property bool isActive: effectiveState !== "idle"

    // ────────────────────────────────────────────────────────────────
    // Layout horizontal: círculo indicador + etiqueta
    // ────────────────────────────────────────────────────────────────
    Row {
        id: row
        spacing: 6

        // ────────────────────────────────────────────────────────────
        // Círculo indicador de estado
        // ────────────────────────────────────────────────────────────
        Rectangle {
            id: indicator
            width: 12
            height: 12
            radius: 6
            color: stateColor

            // ────────────────────────────────────────────────────────
            // Animación de pulso para estados activos
            // Scale: 1.0 → 1.1 → 1.0, duración 1.5s ciclo, loop infinito
            // Solo se ejecuta cuando isActive === true (estado ≠ idle)
            // ────────────────────────────────────────────────────────
            SequentialAnimation {
                id: pulseAnimation
                loops: Animation.Infinite
                running: statusWidget.isActive

                NumberAnimation {
                    target: indicator
                    property: "scale"
                    from: 1.0
                    to: 1.1
                    duration: 750
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    target: indicator
                    property: "scale"
                    from: 1.1
                    to: 1.0
                    duration: 750
                    easing.type: Easing.InOutSine
                }
            }
        }

        // ────────────────────────────────────────────────────────────
        // Etiqueta de estado
        // ────────────────────────────────────────────────────────────
        Text {
            text: statusWidget.stateLabel
            color: statusWidget.stateColor
            font.pixelSize: 12
            verticalAlignment: Text.AlignVCenter
        }
    }
}
