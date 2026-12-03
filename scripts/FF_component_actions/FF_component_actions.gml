function bind_button_action(cmp) {
	
	
	global.ff.FF.frame.menu_override = true
	global.ff.FF.frame.component_focus = cmp
	
	return noone
	
}

function cmp_list_action(action) {
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function horiz_space_action(action) {
	
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function label_action(action) {
	
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function multi_field_action(cmp) {
	
	
	switch(cmp[$"action"]) {
		
	    default: break
		
	}
	
	return noone
	
}

function picker_action(action) {
	
	// Args
	
	// Logic
	switch(action) {
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function preview_action(action) {
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function slot_grid_action(action) {
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function vert_bar_action(action) {
	
	// Params
	
	// Logic
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function vert_space_action(action) {
	
	// Params
	
	// Logic
	switch(action) {
    
	    default: break
    
	}
	
	return noone
	
}

// A callable component action takes precedence over the optional host adapter.
// The host adapter preserves numeric action IDs for existing projects.
function FF_dispatch_action(cmp, delta = 0) {
    var action = cmp[$"action"]
    if(is_callable(action)) {
        if(cmp.cmpnt_type == FF_component.iter) return action(cmp, delta)
        return action(cmp)
    }
    var handler = global.ff.FF.action_handlers[$string(cmp.cmpnt_type)]
    if(is_callable(handler)) {
        if(cmp.cmpnt_type == FF_component.iter) return handler(cmp, delta)
        return handler(cmp)
    }
    return noone
}

function button_action(cmp) {
    FF_dispatch_action(cmp)
    cmp.i += 1
    return noone
}

function color_picker_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function container_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function dropwdown_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function entry_button_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function input_field_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function iterator_action(cmp, dlt) {
    FF_dispatch_action(cmp, dlt)
    return noone
}

function slider_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

function toggle_action(cmp) {
    FF_dispatch_action(cmp)
    return noone
}

