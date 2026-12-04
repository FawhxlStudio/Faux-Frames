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

// Numeric legacy action IDs can overlap built-in function indices.
// Never use is_callable() to distinguish an enum ID from a callback.
// Use a method in action, or an explicit on_action callback (including named scripts).
function FF_dispatch_action(cmp, delta = 0) {
    var callback = cmp[$"on_action"]
    if(!FF_has_callback(callback)) {
        var action = cmp[$"action"]
        if(is_method(action)) callback = action
        else callback = global.ff.FF.action_handlers[$string(cmp.cmpnt_type)]
    }

    if(!FF_has_callback(callback)) return noone

    if(cmp.cmpnt_type == FF_component.iter) return callback(cmp, delta)
    return callback(cmp)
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

