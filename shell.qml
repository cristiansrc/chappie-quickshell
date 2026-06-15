import Quickshell
import "modules"
import "widgets"

/**
 * shell.qml — Entry point de Quickshell para chappie-quickshell.
 *
 * Configura un Layer Surface overlay de Hyprland que flota sobre
 * todas las ventanas sin capturar input de teclado y sin desplazar
 * otras ventanas (exclusiveZone: 0).
 *
 * Renderiza dos widgets hijos que se auto-posicionan con anchors:
 *   - ChappieTextWidget   (texto TTS en top-right)
 *   - ChappieStatusWidget (indicador de estado debajo del texto)
 *
 * El singleton ChappieState se carga una sola vez y es compartido
 * por ambos widgets via import "modules".
 *
 * §3.2 — Entry point del proyecto
 * §3.3 — Diagrama de componentes: shell.qml como raíz
 * §9.1 — Quickshell carga shell.qml como entry point
 */
Shell {
    id: root

    // ────────────────────────────────────────────────────────────────
    // Layer Surface: overlay flotante sobre todas las ventanas
    // ────────────────────────────────────────────────────────────────

    /// Capa overlay: el widget flota sobre otras ventanas
    layer: Layer.Overlay

    /// No capturar input de teclado (widget puramente visual)
    exclusiveZone: 0  // no desplazar otras ventanas

    /// No capturar input de teclado (defensa en profundidad)
    focusable: false

    // ────────────────────────────────────────────────────────────────
    // Widgets hijos
    // Cada widget se posiciona independientemente con anchors relativos
    // al Shell (parent). Z-order: TextWidget arriba de StatusWidget.
    // ────────────────────────────────────────────────────────────────

    ChappieTextWidget { }

    ChappieStatusWidget { }
}
