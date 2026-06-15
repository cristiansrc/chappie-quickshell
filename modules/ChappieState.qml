pragma Singleton
import Quickshell
import Quickshell.Io

/**
 * ChappieState — Singleton de estado compartido para chappie-quickshell.
 *
 * Centraliza las 4 instancias de FileView para lectura reactiva de los archivos
 * de estado escritos por chappie-daemon y chappie-notification en /tmp/.
 *
 * Los widgets consumen las propiedades readonly expuestas, no los FileView directamente.
 */
QtObject {
    id: state

    // ────────────────────────────────────────────────────────────────
    // FileView: /tmp/chappie_tts_text.txt
    // Writer: chappie-notification (tts_consumer)
    // Contenido: Texto que Chappie está diciendo en tiempo real.
    // Valores: Cualquier texto UTF-8. Vacío cuando no hay TTS activo.
    // ────────────────────────────────────────────────────────────────
    property FileView ttsTextView: FileView {
        path: "/tmp/chappie_tts_text.txt"
        watchChanges: true
        onFileChanged: reload()
    }

    // ────────────────────────────────────────────────────────────────
    // FileView: /tmp/chappie_tts_state.txt
    // Writer: chappie-daemon (POST /play-tts handler)
    // Contenido: Estado del TTS.
    // Valores válidos: "speaking" | "idle"
    // ────────────────────────────────────────────────────────────────
    property FileView ttsStateView: FileView {
        path: "/tmp/chappie_tts_state.txt"
        watchChanges: true
        onFileChanged: reload()
    }

    // ────────────────────────────────────────────────────────────────
    // FileView: /tmp/chappie_text_enabled.txt
    // Writer: chappie-daemon (client.sh TOGGLE_TEXT)
    // Contenido: Toggle de visibilidad del widget de texto.
    // Valores válidos: "true" | "false"
    // ────────────────────────────────────────────────────────────────
    property FileView textEnabledView: FileView {
        path: "/tmp/chappie_text_enabled.txt"
        watchChanges: true
        onFileChanged: reload()
    }

    // ────────────────────────────────────────────────────────────────
    // FileView: /tmp/chappie_state.txt
    // Writer: chappie-daemon
    // Contenido: Estado global del daemon Chappie.
    // Valores válidos: "idle" | "listening" | "thinking" | "working" | "speaking"
    // ────────────────────────────────────────────────────────────────
    property FileView chappieStateView: FileView {
        path: "/tmp/chappie_state.txt"
        watchChanges: true
        onFileChanged: reload()
    }

    // ────────────────────────────────────────────────────────────────
    // Propiedades reactivas de solo lectura
    // Mapean el contenido de cada FileView a string con valor por defecto
    // cuando el archivo no existe o está vacío (según §5.5 de la spec).
    // ────────────────────────────────────────────────────────────────

    /// Texto TTS actual. Default: "" (vacío)
    readonly property string ttsText: ttsTextView.text() || ""

    /// Estado del TTS. Default: "idle"
    readonly property string ttsState: ttsStateView.text().trim() || "idle"

    /// Toggle de visibilidad del texto. Default: "true" (habilitado)
    readonly property string textEnabled: textEnabledView.text().trim() || "true"

    /// Estado del daemon. Default: "idle"
    readonly property string chappieState: chappieStateView.text().trim() || "idle"
}
