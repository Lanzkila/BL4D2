# Kirin Menu / Builder synchronization — 25 October 2026

Single is maintained in ADL4D2; Modular is maintained in BL4D2.

| Repository | Active files |
| --- | --- |
| ADL4D2 | `Sourcemod/Scripting/Kirin Menu 2.0.sp`, shared `Kirin Menu 2.0 - Builder Menu.sp`, matching `Sourcemod/Plugins` binaries |
| BL4D2 | `sourcemod/scripting/Kirin Menu 2.0 Modular.sp`, `include/kirin_menu`, the root `include/kirin_*.inc` modules, shared Builder source and matching `sourcemod/plugins` binaries |

Menu version: v0.40.12.21 / reposync1. Builder version: 202.1.6.4.3.46-builder-handlers1.

- Burn Barricade uses `Handler_InteractiveProps`, `SpawnPropByModel`, `EntityManager_GetPlacementPoint` and `SpawnPropByModelAtPosition`. The standalone test menu/spawner is removed.
- Every placement reads the current camera. The board broad face, blockers and player-side gascan use measured model bounds; existing burn state and map saves remain valid.
- Drum, Explosive Cars, Gift, C4, Firezone and Generator are owned by Builder. The inactive BL4D2 Part 2 include copies are removed to keep one active owner.
- Firezone uses named categories. Decorative arrows, category ranges and redundant Builder menu labels are removed.
- Submenu Exit and Back return to their immediate parent (CBABC); only Kirin's main Exit closes the menu.
- SuperTank, Ghost Walk, Anomaly 55 and the existing integration controls remain present. Single is expanded from the complete Modular include graph, preserving its Hell Witch integration status page, Rest Area Firework style and Kuro turret controls.
- The manual-only item cleanup behavior already recorded in the patch package is preserved. Inventory, map items, projectiles and NPCs remain protected; the retired automatic scheduler tests now exercise the active manual path.
- `Sourcemod/Scripting/Hellwitch.sp` and `SpawnAlert v2.sp` in ADL4D2 already match the latest source-only patches. Their binaries are not rebuilt by this sync. Crazy Boomer optional alert remains commented out.
- BL4D2's build workflow now watches all required root includes and builds both Modular and Builder.

Validation: SourcePawn 1.12.0.7255, warnings treated as errors; all three plugins compile. 34 targeted repository tests pass, including production manual-cleanup functions executed against a simulated entity host. All 1,728 Single/Modular function bodies match. Builder source and binary are byte-identical in both repositories. ADL4D2's 136-source flat layout is preserved. Live L4D2 rendering/event timing has not been tested here.

The synchronization commit uses `[skip ci]`; matching binaries are included so saving this update does not require GitHub Actions minutes.
