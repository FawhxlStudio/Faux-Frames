// From Color Picker
function goto_color() {
	
	// Params
	var cmp = argument0
	var goto = argument1
	
	// Init & Loop
	var found = false
	for(var i = 0; i < array_length_1d(cloth_color_arr()); i++) {
		
	    var c = cloth_color_arr()[i]
	    if(c == goto) {
			
	        found = true
	        cmp[$"opt_cfg"][$"val"] = i
	        break
			
	    }
		
	}
	
	return found
	
}

function dropdown_update() {
	
	#region Params&CFG
		
	    var cmp = argument0
	    var opt = cmp[$"opt_cfg"]
	    var menu = cmp[$"menu_cfg"]
	    var cell = cmp[$"cell_cfg"]
		
	#endregion
	
	// Update menu/cell sizing/positioning when menu is not open
	if(!cmp[$"state"]) {
		
	    menu[$"w_mx"] = (cmp[$"xy"][2]-cmp[$"xy"][0])-menu[$"offx"]
	    cell[$"w"] = menu[$"w_mx"]
	    menu[$"w"] = menu[$"w_mx"]
	    cell[$"h"] = M.FF.margin.BG*2
	    menu[$"h_mx"] = cell[$"h"]*6
	    menu[$"h"] = clamp(cell[$"h"]*array_length_1d(opt[$"arr"]),cell[$"h"],menu[$"h_mx"])
	    menu[$"scrollx"] = 0
	    menu[$"scrolly"] = cell[$"h"]*opt[$"val"]
		
	}
	
	// Keep menu inline with the dropdown field
	menu[$"xy"][0] = cmp[$"xy"][0]
	menu[$"xy"][1] = cmp[$"xy"][3]
	menu[$"xy"][2] = cmp[$"xy"][2]-menu[$"offx"]
	menu[$"xy"][3] = cmp[$"xy"][3]+menu[$"h"]
	
	return noone
	
}

function delete_entry() {
	
	var cmp = argument0
	
	switch(cmp[$"action"]) {
		
	    case FF_action.journal_entry: {
			
	        // If ref set..
	        if(!is_undefined(cmp[$"ref"]) or cmp[$"ref"] != noone) {
				
	            cmp[$"ref"] = noone
	            var varr = cmp[$"parent"][$"parent"][$"cmpnt_cfg"][$"varr"]
	            var contain = varr[1][2]
	            contain[$"ref"] = noone
	            var cmp_list = cmp[$"parent"][$"cmp_list"]
	            var e = list_find_self(cmp,cmp_list)
	            ds_list_delete(cmp_list,e)
				
	        }
			
			M.FF.frame.draw_break = true
	        break
			
	    }
		
	    default: break
		
	}
	
}

function input_field_update() {
	
	// Arg
	var cmp = argument0
	var npt = cmp[$"inp_cfg"]
	var crt = npt[$"carot_cfg"]
	
	// Init
	var xy = cmp[$"xy"]
	var str = cmp[$"str"]
	
	// Update Vars
	cmp[$"w"] = xy[2]-xy[0]
	cmp[$"h"] = xy[3]-xy[1]
	npt[$"w"] = cmp[$"w"]*.67
	cmp[$"offy"] = string_height_ext(str,M.FF.margin.SM,cmp[$"w"]*.5)
	
	return noone
	
}