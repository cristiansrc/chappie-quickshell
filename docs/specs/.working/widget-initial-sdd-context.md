# Shared Context - Increment: widget-initial

**Increment Name:** widget-initial  
**Lifecycle Status:** `draft`  
**Project:** chappie-quickshell  
**Branch:** `feature/widget-initial`  
**Created:** 2026-06-15  
**Last Updated:** 2026-06-15

---

## Current status

`draft` — Master Spec local creada. Pendiente de revisión por Spec Validator.

---

## Canonical artifacts

| Artifact | Path | Status |
|---|---|---|
| Master Spec local | `projects/chappie-quickshell/docs/specs/master_spec.md` | `planning` |
| Shared Context | `projects/chappie-quickshell/docs/specs/.working/widget-initial-sdd-context.md` | `draft` |
| Technical Debt | `projects/chappie-quickshell/docs/specs/technical_debt.md` | Empty (no debt) |
| README | `projects/chappie-quickshell/README.md` | Active |
| .gitignore | `projects/chappie-quickshell/.gitignore` | Active |

**Nota:** Este proyecto no requiere OpenAPI (no expone endpoints HTTP), ni migraciones de BD (no usa base de datos), ni Graphify (proyecto QML pequeño sin dependencias complejas de código).

---

## Artifact evidence

| Artifact | Evidence | Result |
|---|---|---|
| Master Spec local | File created at `projects/chappie-quickshell/docs/specs/master_spec.md` | `pass` |
| Shared Context | File created at `projects/chappie-quickshell/docs/specs/.working/widget-initial-sdd-context.md` | `pass` |
| Branch `feature/widget-initial` | `.git/HEAD` → `ref: refs/heads/feature/widget-initial` | `pass` |
| Technical Debt | File exists at `projects/chappie-quickshell/docs/specs/technical_debt.md`, no active debt | `pass` |
| Global workspace_changes.md | Read at `docs/specs/workspace_changes.md`, no pending changes affecting chappie-quickshell | `pass` |
| Global Master Spec | Read at `docs/specs/master_spec.md`, chappie-quickshell listed as "Pend" | `pass` |

---

## Spec Validator Approval

**verdict:** pending  
**reviewed_at:** —  
**validator_agent:** spec-validator  
**artifact_set_reviewed:** —  
**summary:** Awaiting initial review  
**invalidated_by_changes_since:** none

---

## Decisions locked

| ID | Decisión | Justificación |
|---|---|---|
| D-01 | Arquitectura QML/Qt6 con Quickshell | Requisito del ecosistema; Hyprland usa Quickshell para widgets |
| D-02 | FileView para lectura de archivos | Mecanismo nativo de Quickshell; reactivo, sin polling |
| D-03 | Singleton `ChappieState.qml` para estado compartido | Evita pasar propiedades entre widgets; Quickshell soporta `pragma Singleton` |
| D-04 | Read-only consumer (nunca escribe archivos) | Alineado con integration-map.md global; los writers son chappie-daemon y chappie-notification |
| D-05 | Sin OpenAPI | El proyecto no expone endpoints HTTP; solo lee archivos de estado |
| D-06 | Sin migraciones de BD | El proyecto no usa base de datos |
| D-07 | Sin Graphify | Proyecto QML pequeño; no justifica grafo de dependencias |
| D-08 | Toggle gestionado externamente | chappie-daemon/Hyprland escriben en `chappie_text_enabled.txt`; el widget solo reacciona |
| D-09 | Valores por defecto si archivos no existen | Robustez: widget funciona aunque daemon no haya iniciado |
| D-10 | Estilo hardcoded en QML | Sin archivo de configuración externo en esta iteración; simplicidad |

---

## Validator findings

| ID | Severity | Finding | Artifact | Action Required |
|---|---|---|---|---|
| — | — | No findings yet (awaiting review) | — | — |

---

## Resolved findings

| ID | Original Finding | Resolution | Resolved At |
|---|---|---|---|
| — | — | — | — |

---

## Open questions

| ID | Question | Status | Impact |
|---|---|---|---|
| OQ-01 | ¿Quickshell soporta `pragma Singleton` en módulos QML personalizados? | Pending verification | Affects ChappieState.qml design |
| OQ-02 | ¿FileView de Quickshell soporta lectura de archivos que no existen al inicio sin error? | Pending verification | Affects default value handling |
| OQ-03 | ¿Layer Surface de Hyprland requiere configuración adicional en Quickshell? | Pending verification | Affects shell.qml setup |

---

## Stale terms guard

| Term | Status | Notes |
|---|---|---|
| "chappie-quickshell" | Active | Nombre del proyecto |
| "Quickshell" | Active | Framework QML/Qt6 para Hyprland |
| "FileView" | Active | Mecanismo nativo de Quickshell para lectura reactiva |
| "Layer Surface" | Active | Protocolo Hyprland para overlays |
| "widget" | Active | Elemento visual en QML |
| "toggle" | Active | Activación/desactivación de visibilidad |

No stale terms detected.

---

## Next action

**Action:** Submit to Spec Validator for initial review.  
**Owner:** Planner  
**Expected outcome:** `verdict: ready` or findings list for remediation.

---

## Decomposition Contract

**Status:** Not yet available (requires `verdict: ready` from Spec Validator + Human Plan Approval).

### Canonical paths (preview)

| Type | Path |
|---|---|
| Entry point | `shell.qml` |
| Widgets | `widgets/ChappieTextWidget.qml`, `widgets/ChappieStatusWidget.qml` |
| Modules | `modules/ChappieState.qml` |
| Test script | `scripts/test-widget.sh` |

### DB tables/columns

Not applicable (no database).

### Allowed task order (preview)

1. Create `modules/ChappieState.qml` (singleton with FileView instances)
2. Create `widgets/ChappieTextWidget.qml` (text display with visibility logic)
3. Create `widgets/ChappieStatusWidget.qml` (status indicator with colors/animations)
4. Create `shell.qml` (entry point, load widgets)
5. Create `scripts/test-widget.sh` (manual test script)
6. Update `README.md` with final structure

### Forbidden stale terms

- No usar "polling" ni "Timer" para lectura de archivos (usar FileView).
- No usar "HTTP" ni "REST" (no hay endpoints).
- No usar "database" ni "migration" (no hay BD).

---

*Documento mantenido por: Planner*  
*Próxima acción: Spec Validator review*
