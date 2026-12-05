function kb_hold_iter(synthesize_text = true) {
	
	// NOTE: Doesn'true work right in GMS1; but is fine in GMS2.
	if(keyboard_check(vk_nokey)
	    or keyboard_check_released(vk_anykey)) {
		
	    global.ff.FF.key_held = vk_nokey
	    global.ff.FF.key_heldi = noone
		
	} else if(keyboard_check_pressed(vk_anykey)
	    and global.ff.FF.key_held != keyboard_key) {
		
	    global.ff.FF.key_held = keyboard_key
	    global.ff.FF.key_heldi = 0
		
	} else {
		
	    /* DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG
	    if(global.ff.FF.caps_lock)
	        if(global.ff.FF.key_shift) global.ff.FF.key_held = string_lower(global.ff.FF.key_held)
	        else global.ff.FF.key_held = string_upper(global.ff.FF.key_held)
	    else if(global.ff.FF.key_shift) global.ff.FF.key_held = string_upper(global.ff.FF.key_held)
	    else global.ff.FF.key_held = string_lower(global.ff.FF.key_held)
	    */
		
	    var doKey = false
	    if(global.ff.FF.key_heldi < room_speed*1.5) {
	        if(global.ff.FF.key_heldi > round(room_speed/2)
	            and global.ff.FF.key_heldi%round(room_speed/4) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*2.5) {
	        if(global.ff.FF.key_heldi%round(room_speed/6) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*3) {
	        if(global.ff.FF.key_heldi%round(room_speed/8) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*4.5) {
	        if(global.ff.FF.key_heldi%round(room_speed/16) == 0)
	            doKey = true
	    } else doKey = true
		
	    global.ff.FF.key_heldi += 1
		
	    if(doKey and synthesize_text) {
			
	        switch(global.ff.FF.key_held) {
				
	            case vk_backspace: {
					
	                keyboard_string = string_copy(keyboard_string,1,string_length(keyboard_string)-1)
					
	                break
					
	            }
				
	            default: {
					
	                if(string_char_at(keyboard_string,string_length(keyboard_string)) == chr(global.ff.FF.key_held)) {
						
	                    if(global.ff.FF.key_shift) keyboard_string += string_trim2(string_char_at(keyboard_string,string_length(keyboard_string)),true,true,true)
	                    else keyboard_string += string_lower(string_trim2(string_char_at(keyboard_string,string_length(keyboard_string)),true,true,true))
						
	                }
					
	                break
					
	            }
				
	        }
			
	    }
    
		return noone
	
	}

}

#region Input routing

function FF_input_clear_component() {
    var registry = global.ff.FF.frame
    var cmp = registry.component_focus
    if(is_struct(cmp)) {
        switch(cmp[$"cmpnt_type"]) {
            case FF_component.inpf: cmp.state = false; break
            case FF_component.multf: cmp.selected = false; break
        }
    }
    registry.component_focus = noone
    registry.menu_override = false
    keyboard_string = ""
}

function FF_input_focus_frame(e) {
    if(!is_struct(e) or !e.registered or !e.active) return false
    var registry = global.ff.FF.frame
    var modal = FF_modal_top()
    if(modal != noone and modal != e) return false
    // An explicit focus request also raises an already-focused frame.
    if(FF_frame_at(registry.focus) == e) {
        set_top_frame(e.frame_index)
        return true
    }
    FF_input_clear_component()
    registry.focus = set_top_frame(e.frame_index)
    if(e.input) keyboard_string = e.con_cfg.inp_cfg.str
    return true
}

function FF_input_frame_live(e) {
    return is_struct(e) and e.registered and e.active
}

function FF_input_hit(e, xx, yy) {
    var margin = global.ff.FF.margin.SM
    var xy = e.xy
    return xx >= xy[0]-margin and xx <= xy[2]+margin
        and yy >= xy[1]-margin and yy <= xy[1]+FF_layout_visible_height(e)+margin
}

// Cancel a captured gesture without allowing its release to reach the world
// or another frame. Keep the UI block until all buttons have been released.
function FF_input_cancel_capture() {
    var registry = global.ff.FF.frame
    if(!registry.pointer_captured) return false
    registry.pointer_capture = noone
    registry.pointer_capture_ui = true
    registry.pointer_owner = noone
    registry.pointer_component = noone
    registry.pointer_blocked = true
    return true
}

// One route per GUI pass. Ownership uses references, not mutable draw indices.
function FF_input_route() {
    var runtime = global.ff.FF
    var registry = runtime.frame
    FF_frame_sort_layers()
    FF_validate_focus()
    var modal = FF_modal_sync()
    var focused = FF_frame_at(registry.focus)
    // Do not continuously raise the focused frame. Explicit raises must persist
    // independently of keyboard focus until another explicit focus request.

    var locked = noone
    if(modal != noone) locked = modal
    else if(FF_input_frame_live(focused) and focused.focus_lock) locked = focused
    var hovered = noone
    var component_owner = noone
    var popup_owner = noone
    var popup = noone

    for(var i = ds_list_size(registry.map_list)-1; i >= 0; i--) {
        var e = registry.map_list[|i]
        if(!e.active) continue
        if(modal != noone and e != modal) continue
        if(focused == noone and locked == noone and e.focus_lock) locked = e
        if(hovered == noone and e.pointer_enabled and FF_input_hit(e,runtime.mouse_gui_x-runtime.surface_xy[0],runtime.mouse_gui_y-runtime.surface_xy[1])) hovered = e
        if(e.ttl_cfg.mbtn) continue
        // Active component focus can be nested; dropdown overlays currently use root rows.
        if(registry.component_focus != noone and component_owner == noone) {
            var nodes = FF_component_tree_collect(e,[])
            if(FF_component_tree_contains(nodes,registry.component_focus)) {
                if(registry.component_focus[$"active"]) component_owner = e
            }
        }
        if(popup_owner == noone) {
            var rows = e.cmpnt_cfg.varr
            if(is_array(rows)) {
                for(var iy = 0; iy < array_length(rows); iy++) {
                    if(!is_array(rows[iy])) continue
                    for(var ix = 0; ix < array_length(rows[iy]); ix++) {
                        var cmp = rows[iy][ix]
                        if(!is_struct(cmp)) continue
                        if(cmp[$"cmpnt_type"] == FF_component.drop and cmp[$"active"] and cmp[$"state"]) {
                            popup_owner = e
                            popup = cmp
                            break
                        }
                    }
                    if(popup_owner != noone) break
                }
            }
        }
    }

    // Acquire fallback focus before rendering; never change focus between layers.
    if(focused == noone and locked != noone and modal == noone) {
        FF_input_focus_frame(locked)
        focused = locked
        component_owner = noone
    }

    if(registry.component_focus != noone and component_owner == noone) FF_input_clear_component()
    if(locked != noone and component_owner != noone and locked != component_owner) {
        FF_input_clear_component()
        component_owner = noone
    }

    // A popup under a different locked frame cannot retain the menu override.
    if(popup_owner != noone and locked != noone and popup_owner != locked) {
        popup.state = false
        popup = noone
        popup_owner = noone
    }

    var owner = hovered
    registry.pointer_component = noone
    if(locked != noone) owner = locked
    if(component_owner != noone) {
        owner = component_owner
        registry.pointer_component = registry.component_focus
    } else if(popup_owner != noone and (locked == noone or locked == popup_owner)) {
        owner = popup_owner
        registry.pointer_component = popup
    }
    registry.menu_override = (registry.component_focus != noone or popup_owner != noone)

    // Keep ownership from press through release, even if a callback closes the
    // frame. A gesture starting over the world cannot end on an unrelated UI.
    var pressed = runtime.MBLP or runtime.MBRP or runtime.MBMP
    if(pressed and !registry.pointer_captured) {
        registry.pointer_capture = owner
        registry.pointer_captured = true
        registry.pointer_capture_ui = (owner != noone)
        if(registry.pointer_component == noone and runtime.MBLP) {
            if(FF_input_frame_live(owner) and (owner.focus or owner.focus_lock)) FF_input_focus_frame(owner)
            else if(owner == noone and locked == noone) {
                FF_input_clear_component()
                registry.focus = noone
            }
        }
    }
    if(registry.pointer_captured) {
        if(registry.pointer_capture != noone and !FF_input_frame_live(registry.pointer_capture))
            FF_input_cancel_capture()
        owner = registry.pointer_capture
    }
    if(modal != noone and owner != modal) owner = noone
    registry.pointer_owner = owner
    registry.pointer_blocked = (owner != noone or locked != noone or registry.pointer_component != noone or (registry.pointer_captured and registry.pointer_capture_ui))
    registry.drawing_frame = noone
}

// Only the routed root frame receives pointer activity. Nested components use
// the same root, and drawing without input ownership remains possible.
function FF_pointer_here() {
    var registry = global.ff.FF.frame
    if(!FF_input_frame_live(registry.drawing_frame) or registry.drawing_frame != registry.pointer_owner) return false
    var modal = FF_modal_top()
    return modal == noone or modal == registry.drawing_frame
}

function FF_component_pointer_here(cmp) {
    var registry = global.ff.FF.frame
    if(!FF_pointer_here()) return false
    var e = registry.drawing_frame
    if(e.resize_gesture or e.drag_gesture) return false
    return registry.pointer_component == noone or registry.pointer_component == cmp
}

function FF_frame_pointer_here() {
    return FF_pointer_here() and global.ff.FF.frame.pointer_component == noone
}

function FF_pointer_input(key) {
    if(!FF_pointer_here()) return false
    var runtime = global.ff.FF
    var e = runtime.frame.drawing_frame
    if(key == "MBLR" and (e.resize_gesture or e.drag_gesture)) return false
    return runtime[$key]
}

function FF_pointer_blocked() {
    return FF_modal_top() != noone or global.ff.FF.frame.pointer_blocked
}

function FF_keyboard_blocked() {
    var registry = global.ff.FF.frame
    if(FF_modal_top() != noone or registry.component_focus != noone) return true
    var e = FF_frame_at(registry.focus)
    return FF_input_frame_live(e) and (e.input or e.focus_lock)
}

function FF_input_finish() {
    var runtime = global.ff.FF
    var registry = runtime.frame
    registry.drawing_frame = noone
    if(!runtime.MBL) {
        for(var i = 0; i < ds_list_size(registry.map_list); i++) {
            var e = registry.map_list[|i]
            e.resize_gesture = false
            e.drag_gesture = false
        }
    }
    if(!runtime.MBL and !runtime.MBR and !runtime.MBM) {
        registry.pointer_captured = false
        registry.pointer_capture = noone
        registry.pointer_capture_ui = false
    }
}

#endregion
