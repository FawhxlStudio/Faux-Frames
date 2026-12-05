# Faux Frames integration guide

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
