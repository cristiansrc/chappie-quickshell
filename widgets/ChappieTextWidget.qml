import Quickshell
import "modules" as Modules

/**
 * ChappieTextWidget — Widget de texto TTS con visibilidad condicional y animaciones.
 *
 * Muestra el texto que Chappie está diciendo en tiempo real, obtenido reactivamente
 * desde ChappieState (que lee /tmp/chappie_tts_text.txt via FileView).
 *
 * §5.1 — Visibilidad: 3 condiciones AND
 * §5.2 — Animaciones: FadeIn+SlideDown (aparecer), FadeOut+SlideUp (desaparecer), Crossfade (cambio texto)
 * §5.3 — Posicionamiento: anclado top-right (top:40, right:20)
 * §5.4 — Estilo visual: bg #1a1a2e, border #0f3460, text #e0e0e0, monospace 14px
 */
Item {
    id: root

    // ────────────────────────────────────────────────────────────────────
    // ChappieState singleton
    // Provee propiedades reactivas: ttsText, ttsState, textEnabled
    // ────────────────────────────────────────────────────────────────────
    readonly property var state: Modules.ChappieState

    // ────────────────────────────────────────────────────────────────────
    // Visibilidad — 3 condiciones AND (§5.1, tabla de verdad)
    //   1. textEnabled === "true"
    //   2. ttsState === "speaking"
    //   3. ttsText no vacío
    // ────────────────────────────────────────────────────────────────────
    readonly property bool widgetVisible: state.textEnabled === "true"
        && state.ttsState === "speaking"
        && state.ttsText.length > 0

    // Offset de deslizamiento vertical para animación SlideDown/SlideUp
    property real slideOffset: 0

    // ────────────────────────────────────────────────────────────────────
    // Posicionamiento (§5.3): anclado top-right
    //   top: 40px, right: 20px
    //   slideOffset se suma a topMargin durante animaciones
    // ────────────────────────────────────────────────────────────────────
    anchors.top: parent.top
    anchors.topMargin: 40 + slideOffset
    anchors.right: parent.right
    anchors.rightMargin: 20

    // Tamaño determinado por el contenido del widget interno
    width: textWidget.width
    height: textWidget.height

    // ────────────────────────────────────────────────────────────────────
    // Glow effect — Rectangle detrás del widget con color #0f3460
    // Se extiende 2px más allá del widget para crear un resplandor sutil
    // ────────────────────────────────────────────────────────────────────
    Rectangle {
        id: glow
        anchors.fill: textWidget
        anchors.margins: -2
        radius: 8
        color: "#0f3460"
        opacity: textWidget.opacity * 0.222  // proporcional a textWidget.opacity para evitar glow fantasma
    }

    // ────────────────────────────────────────────────────────────────────
    // Widget de texto principal
    // Usa opacidad en lugar de visible para permitir animaciones
    // ────────────────────────────────────────────────────────────────────
    Rectangle {
        id: textWidget

        // Opacidad: 0.9 cuando visible, 0 cuando oculto (animado via states/transitions)
        opacity: root.widgetVisible ? 0.9 : 0

        // ────────────────────────────────────────────────────────────────
        // Estilo visual (§5.4)
        // ────────────────────────────────────────────────────────────────
        color: "#1a1a2e"
        border.color: "#0f3460"
        border.width: 1
        radius: 8

        // Tamaño dinámico: padding horizontal 12px, vertical 8px
        width: textContent.width + 24
        height: textContent.height + 16

        // ────────────────────────────────────────────────────────────────
        // Estados — animaciones de entrada/salida (§5.2)
        //   "shown"  → widgetVisible === true
        //   "hidden" → widgetVisible === false
        // ────────────────────────────────────────────────────────────────
        states: [
            State {
                name: "shown"
                when: root.widgetVisible
                PropertyChanges {
                    target: textWidget
                    opacity: 0.9
                }
            },
            State {
                name: "hidden"
                when: !root.widgetVisible
                PropertyChanges {
                    target: textWidget
                    opacity: 0
                }
            }
        ]

        transitions: [
            // ── Aparecer (hidden → shown): FadeIn + SlideDown ───────────
            // Opacity: 0 → 0.9, 200ms, Easing.OutQuad
            // Slide: y -10 → 0 (desliza hacia abajo), 200ms, Easing.OutQuad
            Transition {
                from: "hidden"
                to: "shown"

                NumberAnimation {
                    target: textWidget
                    property: "opacity"
                    from: 0
                    to: 0.9
                    duration: 200
                    easing.type: Easing.OutQuad
                }

                NumberAnimation {
                    target: root
                    property: "slideOffset"
                    from: -10
                    to: 0
                    duration: 200
                    easing.type: Easing.OutQuad
                }
            }

            // ── Desaparecer (shown → hidden): FadeOut + SlideUp ─────────
            // Opacity: 0.9 → 0, 150ms, Easing.InQuad
            // Slide: y 0 → +10 (desliza hacia abajo mientras se oculta), 150ms, Easing.InQuad
            Transition {
                from: "shown"
                to: "hidden"

                NumberAnimation {
                    target: textWidget
                    property: "opacity"
                    from: 0.9
                    to: 0
                    duration: 150
                    easing.type: Easing.InQuad
                }

                NumberAnimation {
                    target: root
                    property: "slideOffset"
                    from: 0
                    to: 10
                    duration: 150
                    easing.type: Easing.InQuad
                }
            }
        ]

        // ────────────────────────────────────────────────────────────────
        // Texto TTS — contenido de /tmp/chappie_tts_text.txt
        //   Color: #e0e0e0, Font: 14px monospace
        //   Padding: 12px horizontal, 8px vertical
        //   Wrap: WordWrap, Max-width: 400px
        //   Crossfade al cambiar el texto (100ms, linear)
        // ────────────────────────────────────────────────────────────────
        Text {
            id: textContent
            text: state.ttsText
            color: "#e0e0e0"
            font.pixelSize: 14
            font.family: "monospace"
            leftPadding: 12
            rightPadding: 12
            topPadding: 8
            bottomPadding: 8
            wrapMode: Text.WordWrap
            maximumWidth: 400

            // Crossfade: 1 → 0.7 → 1 en 100ms total (linear)
            Behavior on text {
                SequentialAnimation {
                    NumberAnimation {
                        target: textContent
                        property: "opacity"
                        to: 0.7
                        duration: 50
                        easing.type: Easing.Linear
                    }
                    NumberAnimation {
                        target: textContent
                        property: "opacity"
                        to: 1.0
                        duration: 50
                        easing.type: Easing.Linear
                    }
                }
            }
        }
    }
}
