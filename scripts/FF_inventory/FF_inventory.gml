function stack_can_take(slot) {
	
	#region Params
    
    
	#endregion
	
	// Return noone if slot and drag are empty
	if(slot[$"val_arr"] == noone and global.ff.FF.mouse_drag_list == noone) return noone
	
	// Otherwise grab references and compare stack sizes for space
	// Init Source (Slot)
	var src_ref = noone
	var src_stack = 0
	if(slot[$"val_arr"] == noone) {
		
	    src_ref = global.ff.FF.mouse_drag_list[|0][$"ref"]
		
	} else {
		
	    src_ref = slot[$"val_arr"][0][$"ref"]
	    src_stack = array_length_1d(slot[$"val_arr"])
		
	}
	
	// Init Destination (Drag List)
	var dst_ref = noone
	var dst_stack = 0
	if(global.ff.FF.mouse_drag_list == noone) {
		
	    dst_ref = slot[$"val_arr"][0][$"ref"]
		
	} else {
		
	    dst_ref = global.ff.FF.mouse_drag_list[|0][$"ref"]
	    dst_stack = ds_list_size(global.ff.FF.mouse_drag_list)
		
	}
	
	// Compare and return delta unless uids don't match or not able to give
	var delta = min((src_ref.stack_lim*global.ff.FF.stack_pickup_multiplier)-dst_stack, src_stack)
	if(src_ref.uid == dst_ref.uid
	    and delta > 0) return delta
	else return false
	
}

function stack_can_give(slot) {
	
	#region Params
		
		
	#endregion
	
	// Return noone if slot and drag are empty
	if(slot[$"val_arr"] == noone and global.ff.FF.mouse_drag_list == noone) return noone
	
	// Init Source (Drag List)
	var src_ref = noone
	var src_stack = 0
	if(global.ff.FF.mouse_drag_list == noone) {
		
	    src_ref = slot[$"val_arr"][0][$"ref"]
		
	} else {
		
	    src_ref = global.ff.FF.mouse_drag_list[|0][$"ref"]
	    src_stack = ds_list_size(global.ff.FF.mouse_drag_list)
		
	}
	
	// Otherwise grab references and compare stack sizes for space
	// Init Destination (Slot)
	var dst_ref = noone
	var dst_stack = 0
	if(slot[$"val_arr"] == noone) {
		
	    dst_ref = global.ff.FF.mouse_drag_list[|0][$"ref"]
		
	} else {
		
	    dst_ref = slot[$"val_arr"][0][$"ref"]
	    dst_stack = array_length_1d(slot[$"val_arr"])
		
	}
	
	// Compare and return delta unless uids don't match or not able to give
	var delta = min(src_stack, src_ref.stack_lim - dst_stack)
	if(src_ref.uid == dst_ref.uid
	    and delta > 0) return delta
	else return false
	
}

function slot_drag_type_check(drag_ref, slot_type) {
	
	// Params
	
	// If slot is noone then auto match
	if(slot_type == noone) {
		
	    if(global.ff.FF.debug_slot_grid_types)
	        trace("slot type match?: slot_type is noone (no type requirement; true)")
	    return true
		
	} else {
		
	    // If slot type noone, auto match
	    if(drag_ref == noone) {
			
	        if(global.ff.FF.debug_slot_grid_types)
	            trace("slot type match?: drag_ref is noone type (nothing to check; true)")
	        return true
			
	    } else {
			
	        if(is_array(drag_ref.slots)) {
				
	            for(var i = 0; i < array_length_1d(drag_ref.slots); i++) {
					
	                if(drag_ref.slots[i] == slot_type.uid) {
						
	                    if(global.ff.FF.debug_slot_grid_types)
	                        trace("slot type match?: " + string(drag_ref.slots[i])
	                            + " matches " + string(slot_type.uid) + " (match found; true)")
	                    return true
						
	                }
                
	            }
            
	       }
        
	    }
    
	}
	
	// Otherwise no match found, return false
	if(global.ff.FF.debug_slot_grid_types)
	    trace("slot type match?: No match found (requirements not met; false)")
	return false
	
}

// Optional item presentation: a host-owned sprite asset, with text fallback if absent.
function FF_draw_item_sprite(ref, xx, yy, max_w, max_h, alpha = 1) {
    if(!is_struct(ref)) return false
    var spr = ref[$"ui_sprite"]
    if(is_undefined(spr) or spr == noone) return false
    if(!sprite_exists(spr)) return false

    var subimg = ref[$"ui_subimg"]
    if(is_undefined(subimg)) subimg = 0
    var sw = max(1,sprite_get_width(spr))
    var sh = max(1,sprite_get_height(spr))
    var scl = min(max_w/sw,max_h/sh)
    if(scl <= 0) return false

    // Center the actual image rather than assuming its asset origin is centered.
    var dx = xx + (sprite_get_xoffset(spr)-sw/2)*scl
    var dy = yy + (sprite_get_yoffset(spr)-sh/2)*scl
    draw_sprite_ext(spr,subimg,dx,dy,scl,scl,0,c_white,alpha)
    return true
}
