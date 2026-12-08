# Faux Frames integration guide

## Downstream Manhwa RPG integration status (2026-12-07)

Manhwa RPG's dedicated integration is accepted and closed by its developer at host source checkpoint `0186deb`. Generic fixes and reusable prefabs developed in the RPG will continue to be ported here as appropriate, without RPG-specific dependencies. Independent standalone testing, comprehensive audit/rework and final framework documentation reconciliation are deferred until after RPG development. Current upstream source checkpoint `2826372` is not independently runtime accepted; the older F9 20/20 baseline below remains historical. Do not use RPG acceptance as evidence that the standalone Everything Template passes on the latest source.

Recent shared additions include theme-aware local JSON import/export dialogs, surface-relative text contrast, passive label/tooltip frames, custom label font support and opt-in height-filling label scaling. The host copy retains namespace and input/lifecycle adaptations; do not blindly replace it with upstream files. No runtime source change accompanies this status update.

## Accepted baseline

Pin the source to `f417372f3b5251ab146815454a5bcb901cd2357f` (FF-03h.4). Developer-reported GameMaker regression: manual pass, F9 20/20. Preserve that source revision when comparing downstream adaptations. Documentation commits do not alter the accepted runtime.

## Import boundary

Import the persistent `oFF` object (its .yy and nine GML event files), and the .gml/.yy pairs of these eleven scripts:

- FF_component_actions
- FF_component_creates
- FF_component_draws
- FF_component_utilities
- FF_debugs
- FF_frames
- FF_input
- FF_inventory
- FF_rendering
- FF_runtime
- FF_utilities

Register these twelve GameMaker resources in the host project's .yyp. Map their parent folder metadata to an existing/new host folder. Do not import the demo oMain, rMain, ET_* scripts, demo project options, or room initialization. The upstream project uses the Faux-Frames resource folder and has no required sprite or font assets.

## Host lifecycle

Create exactly one persistent oFF after the host initializes GUI dimensions. Its Create event sets global.ff = id; the runtime struct is global.ff.FF. Do not use a demo global.main or a second persistent instance. The host owns window/fullscreen/resolution, gameplay state, fonts, camera, audio, and presentation. Set GUI resolution through the host; the framework samples display_get_gui_width/height and device_mouse_x/y_to_gui(0).

oFF handles Begin Step input, deferred tab requests/disposals, End Step deltas/key repeat, normal draw hooks and Draw GUI layers, overlays, and Clean Up resource release. Optional dedicated callbacks: FF.on_begin_step, FF.on_begin_draw, FF.on_draw_gui_before. Do not assign the demo callbacks in an importing game. Set explicit GUI layering and restore draw state at the host boundary. Avoid relying on GUI-pass pointer routing as a same-Step gameplay input guard: design and test a pre-gameplay gate in the host.

## Frame API

- FF_frame_create(w,h,uid) returns a frame reference; configure it before opening. FF_frame_get(uid) is stable lookup; get_frame(uid) is legacy index lookup only.
- FF_frame_open, FF_frame_close, FF_frame_toggle, FF_frame_remove: closing preserves component data; removal invalidates registration and defers owned native resource disposal.
- FF_frame_set_layer uses FF_layer (background, hud, normal, overlay, modal). FF_frame_raise changes draw order without taking focus. FF_modal_open/close manage exclusive modal input.
- FF_frame_anchor / FF_frame_anchor_to / FF_frame_set_position define placement; FF_frame_set_size, FF_frame_set_constraints and FF_frame_set_aspect define dimensions. Relative size uses GUI fractions. Ctrl+drag resizes from bottom right.
- FF_tab_join, FF_tab_share_geometry, FF_tab_open, FF_tab_select, FF_tab_close support groups. Use FF_tab_request(group_uid,uid=noone,take_focus=true) from drawing callbacks so opening/switching does not interrupt rendering. Other immediate registry mutations during draw may still abort the current pass for safety.
- Frame component rows live in cmpnt_cfg.varr. Factories in FF_component_creates return structs. Supply dedicated on_action methods/callables or host action_handlers; do not rely on legacy numeric action IDs being callable.
- FF_pointer_blocked / FF_keyboard_blocked expose routing state; FF_component_pointer_here and FF_pointer_input are draw-context helpers. Do not replace host input bindings with demo bindings.

## Ownership and item presentation

The framework tracks its native lists, grids and surfaces. Use FF_list_create/destroy and FF_grid_create/destroy for framework-owned resources; do not give it ownership of authoritative gameplay inventories. Borrow host item references and sprites. Item presentation supports optional ui_sprite and ui_subimg on item definitions; otherwise text remains available, and stacked cursor items show quantities. Keep item IDs, stack limits, equipment rules, transfers and persistence authoritative in the host. A host adapter must validate transactions instead of treating the demo inventory as authoritative.

## Downstream compatibility

GameMaker macros and global function names are shared across scripts. Audit all imported symbols against the host before compilation. For Manhwa RPG specifically, known collisions include MBL/MBLP/MBLR, MBM/MBMP/MBMR, MBR/MBRP/MBRR, the macro c, and utility names chance and round2. Prefer namespaced framework fields and helper names consistently in the downstream copy, including dynamic string-key accesses. Do not modify host gameplay macros or utility semantics merely to import this library. Record downstream changes separately from the accepted upstream revision.

## Acceptance gates

1. Standalone baseline: already accepted, manual regression and F9 20/20.
2. Host import: all assets registered, no duplicate global names, compile with existing interfaces unchanged.
3. Runtime: single persistent instance; correct GUI bounds and mouse scaling; clean room transitions; no shared draw-state contamination; no UI click-through or keyboard conflicts.
4. Migration: main/settings, HUD, inventory/equipment, toolbar, crafting and city interfaces in stages. Keep host gameplay and custom presentation authoritative.
5. Consolidated host regression: menu/audio/fullscreen, save/load, cinematics, player controls, inventory transactions and city interactions. No claim of host runtime success before GameMaker validation.

## Post-baseline single-line input correction

The Manhwa RPG integration probe and rapid-typing correction were accepted by the developer. The generic correction is ported here without RPG-specific input gates or renamed mouse-button fields. Single-line input consumes the complete native keyboard_string, seeds it only when acquiring focus, preserves unrestricted whitespace, and synchronizes before blur/submit. Existing validation limits apply to the current candidate. Legacy multiline repeat remains; other controls retain key-repeat timing. Standalone GameMaker retest pending for this post-baseline change (F9 20/20 refers to the original f417372 checkpoint). Test rapid entry, spaces, held keys/Backspace, refocusing, immediate Enter, console and multiline behavior before declaring this revision a new standalone accepted baseline.

## Portable theme system — v1

Shared implementation is mirrored in Faux-Frames and Manhwa-Game. The framework loads `faux_frames/ui_theme.json` in each application's own save area. Version 1 schema: `{"format":"faux-frames-ui-theme","version":1,"mode":"gradient_custom","roles":{"button":{"bgc5":[0.67,[255,255,255],[255,0,0],[255,0,0],[255,0,0]]}}}`. Stable role names map to frame/title/title_text/console and component types. Background and foreground are independently optional; missing roles preserve authored colors. Corner order TL,TR,BR,BL; RGB integers 0–255, alpha 0–1. Invalid/unsupported themes are rejected, not partly applied. A file from either application may be copied to the other application's save-area path before launch. No gameplay save or settings JSON schema changes.

Gradient Simple edits two palette endpoints with brightness, alpha and horizontal/vertical/two diagonal orientations. Gradient Custom edits selected corner's RGB via numeric fields and shared alpha. Efficient Simple uses first color and retains the remaining stored corners; framework rectangle and text operations branch to ordinary non-gradient primitives and restore draw state. Actual performance impact requires benchmarking, not a guarantee. Editor chrome is deliberately theme-exempt to preserve a route to resetting unreadable palettes; swatch previews the edited values. Semantic custom host draw content (meters/item graphics) remains independent. Renderer applies a revision to nodes lazily rather than scanning all trees every frame. `FF_theme_self_test()` is a pure-data test entry point, not run here.

Shared `FF_theme_ui_build(frame, standalone)` prefab: mode at top, element/foreground-background selection, opacity, mode-dependent controls, live swatch, per-element reset, Export JSON. The RPG integrates with existing settings snapshot/Save Changes/Default All/Cancel Changes; the template includes explicit Save theme and Revert buttons. Export is a two-stage native-frame dialog (directory text and filename; Cancel on second stage returns to directory). On Windows/macOS the final built-in get_save_filename_ext grants sandbox authorization; user can change the destination there. No filesystem sandbox disable or extensions. Unsupported targets fall back to an application-local exports directory with no overwrite. Export preserves full versioned theme including custom corners and mode. Native editor and exports require actual GameMaker testing. Pinned native overlay tooltips now follow the UI tab and Export JSON button, with an explicit Open Discord browser action and Copy invite fallback (no service API). Display includes an Efficient UI on/off shortcut preserving the prior gradient mode. The RPG Controls tab and real command rebinding remain a separate pending workstream; existing Everything Template controls are unchanged. Existing RPG legacy oDebug direct console remains outside theme render hooks. UI.06 regression still pending; this independent workstream does not change inventory behavior.

Source organization: shared implementation lives in the new `scripts/FF_theme/FF_theme.gml` asset under Faux-Frames in both projects. Efficient UI shortcut is a native toggle. Pure-data checks are available through FF_theme_self_test; benchmark and GameMaker compile/runtime verification remain outstanding.

## Theme and binding pre-test refinements
The RPG-tested component input/layout fixes have been synchronized to the reusable framework with its original input field names. Integer slider values, strict press, fitting, dropdown placement and gesture reset support the theme prefab. The new FF_host_bind_button_create helper permits host-managed key capture and validation while preserving existing Everything Template binding code. Long export path input is retained and fit visually. Opacity/brightness readouts remain visible. No runner compilation or performance comparison was executed here.

## Theme editor refinement — universal palettes and aligned rows
Gradient Simple and Efficient Simple now edit one optional `universal` record with `bgc5` and `fgc5`, shared by all applicable non-exempt components and frames. Gradient Custom alone exposes the component dropdown and edits the preserved per-role `roles` map. Both Simple modes share the stored four corners; flat reads the first. Old v1 files remain valid; previous per-role colors are retained in Gradient Custom, with no arbitrary conversion into a universal palette. Unset palettes retain authored colors. Reset Palette clears only the selected universal field; Reset Component clears only the selected custom field. Component names and direction/corner labels are capitalized. Shared editor uses native labeled sliders, avoids duplicate hover value, and lays visible rows over the entire frame content area with a common centered horizontal track, range gutters, right-justified side labels and matching row edges. Layout is opt-in on the theme prefab; no other frames changed. Source review only; runner validation pending.

## Live theme editing and component samples
Both Simple modes now theme the editor's ordinary controls/frame/title immediately, using the existing next-step theme revision; no separate preview row. Mode/palette/component selectors and reset retain readable recovery colors. Custom restores the editor's authored chrome and displays a cached sample matching the selected role. Buttons, sliders, pickers (Option1–3), grayscale color picker (Black/Gray/White), iterator, toggle, dropdown (Option1–3), input, label, binding and entry buttons use native components and isolated sample actions. Frame/title/console, grids/lists, multiline/preview/container, bars and separators use read-only structural samples to avoid additional live frames or inventory state. Existing role overrides still apply live outside the editor. Samples are not serialized or routed into host gameplay commands. Runtime verification pending.

## Default Simple palette synchronization
The Simple-mode fallback no longer samples an arbitrary host button (RPG buttons use solid black). It derives RGB endpoints from the native FFFrame grayscale palette: background black (0) to darker gray (64), foreground white (255) to lighter gray (192), top-to-bottom. The same RGB fallback drives rendering and editor values before any edit and after reset. Authored per-node alpha is preserved until the user explicitly sets universal alpha; the editor reads the original UI frame alpha as the default reference. Custom mode retains per-role authored defaults and stored overrides. Picker hue selection retains its full-brightness option, while its swatch shows the effective brightness-scaled RGB at full opacity. Existing explicit overrides and version 1 files remain valid; no schema changes. Added six default-palette checks to FF_theme_self_test. Runtime verification pending.

## Single-line input text fitting and alignment
All native single-line input values now render middle-left using proportional width/height fitting inside the actual field rectangle, capped at the authored font size. Insets and caret space adapt to narrow/short fields; the end-of-text caret shares the same scaled width and vertical center and is hidden on blur/commit. Existing captions above the fields remain unchanged. Input filtering and explicit character limits are retained; pixel-width truncation is no longer the default, preventing window resizing from deleting typed text. Hosts that intentionally require the legacy width restriction may set `limit_to_width=true` (unless `allow_long_text=true`). Multiline fields and other components are unchanged. Test RGB and export fields while resizing both focused and unfocused, long text, Enter/blur, rapid typing, and both theme rendering modes. GameMaker runtime verification pending.

## Canonical gradient corner order
All theme and native component palettes use clockwise [TL, TR, BR, BL], corresponding to exported color5 [alpha, TL, TR, BR, BL]. Native GameMaker rectangle/text APIs use the same ordering. Removed reverse-index draw arguments from grid, entry and scrollbar paths, removed toggle constructor reversal, and replaced press palette reversal with same-corner brightness feedback. Dropdown option hover uses opacity rather than mutating the palette. Slider track draws BGC and its fill samples the full FGC track gradient; split picker/dropdown/iterator backgrounds sample the parent gradient where applicable. Recovery controls participate in Simple themes, with neutral fallback only when foreground opacity is below 20% or average palette luminance contrast is under 32. Active tabs, enabled toggles and fills retain their semantic foreground treatment. No schema migration. Host-specific gameplay drawings, semantic swatches and legacy debug console remain independent. Eight additional pure-data corner checks added; visual runner verification pending.


## Native fitted typography (2026-12-08)

Ported from Manhwa RPG GP-01.7a, host source `e2f18ef` (developer-reported 5/5 targeted visual checks and 451 automated PASS / 0 FAIL / 0 SKIP). Standalone framework runtime verification remains deferred, not claimed passed.

- Optional `global.ff.FF.text_font_families` is an array of font asset arrays ordered smallest to largest within each family. Host registers its own assets; framework references no RPG fonts. Unregistered fonts retain their original family and requested scale. `FF_text_fit_plan(text, scale)` chooses the largest native raster fitting the requested dimensions when shrinking, otherwise the smallest available raster with residual scaling. `FF_theme_text_fitted` draws at rounded coordinates, preserves theme color/alpha, and restores font and texture filter state. Only fractional transforms enable filtering temporarily.
- Fitted buttons and labels use the shared helper. Button vertical padding is capped at 8% of available height per side (or existing small margin, whichever is less). Text input/caret transforms and non-fitted draw paths are unchanged. Host-specific slot abbreviations and font registration are intentionally not ported. Existing upstream differences in component draws are preserved.
