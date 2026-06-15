#!/bin/bash
# test-widget.sh — Manual test script for chappie-quickshell widgets
#
# Simula el flujo completo de TTS escribiendo en los archivos de /tmp/
# para que un humano verifique visualmente que los widgets reaccionan.
#
# Requiere: chappie-quickshell running via Quickshell
# Uso:      ./scripts/test-widget.sh
#
# Archivos que escribe:
#   /tmp/chappie_tts_text.txt    — texto TTS
#   /tmp/chappie_tts_state.txt   — "speaking" | "idle"
#   /tmp/chappie_text_enabled.txt — "true" | "false"
#   /tmp/chappie_state.txt       — idle | listening | thinking | working | speaking
#
# Master Spec ref: §4.1 (Archivos de Estado), §7.1 (Script de Prueba Manual)
# ACs cubiertas: AC-01 a AC-10

CHAPPIE_TMP="/tmp"
TEXT_FILE="$CHAPPIE_TMP/chappie_tts_text.txt"
STATE_FILE="$CHAPPIE_TMP/chappie_tts_state.txt"
ENABLED_FILE="$CHAPPIE_TMP/chappie_text_enabled.txt"
DAEMON_STATE="$CHAPPIE_TMP/chappie_state.txt"

# ────────────────────────────────────────────────────────────────────
# Cleanup: resetear todos los archivos a valores idle
# ────────────────────────────────────────────────────────────────────
cleanup() {
    echo ""
    echo "[CLEANUP] Resetting all files to idle..."
    echo "idle" > "$STATE_FILE"
    echo "" > "$TEXT_FILE"
    echo "true" > "$ENABLED_FILE"
    echo "idle" > "$DAEMON_STATE"
    echo "[CLEANUP] Done."
}
trap cleanup EXIT

# ────────────────────────────────────────────────────────────────────
# Helper: escribe un valor en un archivo con feedback visual
# ────────────────────────────────────────────────────────────────────
write_file() {
    local path="$1"
    local value="$2"
    local label="$3"
    echo "  [WRITE] $label ← $value"
    echo "$value" > "$path"
}

# ────────────────────────────────────────────────────────────────────
# Inicio
# ────────────────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "       Chappie Widget Test Suite"
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "Make sure Quickshell is running with: quickshell shell.qml"
echo "Observe the widgets on your Hyprland desktop during each step."
echo ""

# ═══════════════════════════════════════════════════════════════════
# Step 1: Initialize — valores idle en todos los archivos
# ═══════════════════════════════════════════════════════════════════
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 1/10: Initializing files"
echo "  → Verify: TextWidget hidden (no text), StatusWidget shows"
echo "    'Idle' with gray circle, no pulse"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$STATE_FILE" "idle" "tts_state"
write_file "$TEXT_FILE" "" "tts_text"
write_file "$ENABLED_FILE" "true" "text_enabled"
write_file "$DAEMON_STATE" "idle" "chappie_state"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 2: Enable text — text_enabled = "true"
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 2/10: Enabling text display"
echo "  → Verify: No visible change yet (tts_state=idle, text empty)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$ENABLED_FILE" "true" "text_enabled"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 3: Start speaking — tts_state = "speaking"
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 3/10: TTS Speaking"
echo "  → Verify: TextWidget remains hidden (tts_text is empty)"
echo "  → StatusWidget not affected (reads chappie_state, not tts_state)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$STATE_FILE" "speaking" "tts_state"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 4: Write text — primer texto TTS
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 4/10: Writing TTS text"
echo "  → Verify: TextWidget appears with FadeIn+SlideDown"
echo "    animation. Shows: \"Hola Creador, ¿en qué puedo ayudarte?\""
echo "  → StatusWidget stays green 'Speaking...' with pulse"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$TEXT_FILE" "Hola Creador, ¿en qué puedo ayudarte?" "tts_text"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 5: Change text — segundo texto TTS
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 5/10: Changing TTS text"
echo "  → Verify: TextWidget content changes (crossfade animation)"
echo "    Shows: \"Chappie está funcionando correctamente. Todos"
echo "    los sistemas operativos.\""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$TEXT_FILE" "Chappie está funcionando correctamente. Todos los sistemas operativos." "tts_text"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 6: Finish speaking — tts_state = "idle" + vaciar texto
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 6/10: Finishing TTS (idle + clear text)"
echo "  → Verify: TextWidget disappears (FadeOut+SlideUp)"
echo "  → StatusWidget returns to 'Idle' with gray circle,"
echo "    pulse animation stops"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$STATE_FILE" "idle" "tts_state"
write_file "$TEXT_FILE" "" "tts_text"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 7: Toggle OFF — text_enabled = "false"
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 7/10: Toggle OFF text display"
echo "  → Even if we set speaking + text, TextWidget should stay"
echo "    hidden because text_enabled=false"
echo "  → Verify: TextWidget does NOT appear"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$ENABLED_FILE" "false" "text_enabled"
write_file "$STATE_FILE" "speaking" "tts_state"
write_file "$TEXT_FILE" "Este texto NO debería verse (toggle off)" "tts_text"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 8: Toggle ON — text_enabled = "true"
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 8/10: Toggle ON text display"
echo "  → Verify: TextWidget appears (was hidden, now visible)"
echo "    Shows the text written in step 7"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$ENABLED_FILE" "true" "text_enabled"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 9: Daemon states — iterar por los 5 estados
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 9/10: Cycling daemon states"
echo "  → Verify: StatusWidget updates color, label, and pulse"
echo "    for each state sequentially"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "  --- State: idle ---"
echo "  → Verify: Gray circle, 'Idle', no pulse"
write_file "$DAEMON_STATE" "idle" "chappie_state"
sleep 2

echo ""
echo "  --- State: listening ---"
echo "  → Verify: Red circle (#e94560), 'Listening...', pulse starts"
write_file "$DAEMON_STATE" "listening" "chappie_state"
sleep 2

echo ""
echo "  --- State: thinking ---"
echo "  → Verify: Orange circle (#f5a623), 'Thinking...', pulse continues"
write_file "$DAEMON_STATE" "thinking" "chappie_state"
sleep 2

echo ""
echo "  --- State: working ---"
echo "  → Verify: Blue circle (#0f3460), 'Working...', pulse continues"
write_file "$DAEMON_STATE" "working" "chappie_state"
sleep 2

echo ""
echo "  --- State: speaking ---"
echo "  → Verify: Green circle (#16c784), 'Speaking...', pulse continues"
write_file "$DAEMON_STATE" "speaking" "chappie_state"
sleep 2

# ═══════════════════════════════════════════════════════════════════
# Step 10: Cleanup — reset a valores idle
# ═══════════════════════════════════════════════════════════════════
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Step 10/10: Final cleanup"
echo "  → Verify: StatusWidget shows 'Idle' with gray circle,"
echo "    no pulse. TextWidget hidden."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
write_file "$STATE_FILE" "idle" "tts_state"
write_file "$TEXT_FILE" "" "tts_text"
write_file "$ENABLED_FILE" "true" "text_enabled"
write_file "$DAEMON_STATE" "idle" "chappie_state"
sleep 1

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "  Test complete."
echo "  All files have been reset to idle values."
echo "═══════════════════════════════════════════════════════════════"
echo ""
