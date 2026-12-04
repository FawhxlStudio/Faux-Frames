function dropdown_update(cmp) {
	
	#region Params&CFG
		
	    var opt = cmp[$"opt_cfg"]
	    var menu = cmp[$"menu_cfg"]
	    var cell = cmp[$"cell_cfg"]
		
	#endregion
	
	// Update menu/cell sizing/positioning when menu is not open
	if(!cmp[$"state"]) {
		
	    menu[$"w_mx"] = (cmp[$"xy"][2]-cmp[$"xy"][0])-menu[$"offx"]
	    cell[$"w"] = menu[$"w_mx"]
	    menu[$"w"] = menu[$"w_mx"]
	    cell[$"h"] = global.ff.FF.margin.BG*2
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

function input_field_update(cmp) {
	
	// Arg
	var npt = cmp[$"inp_cfg"]
	var crt = npt[$"carot_cfg"]
	
	// Init
	var xy = cmp[$"xy"]
	var str = cmp[$"str"]
	
	// Update Vars
	cmp[$"w"] = xy[2]-xy[0]
	cmp[$"h"] = xy[3]-xy[1]
	npt[$"w"] = cmp[$"w"]*.67
	cmp[$"offy"] = string_height_ext(str,global.ff.FF.margin.SM,cmp[$"w"]*.5)
	
	return noone
	
}

// Generic entry removal from a parent component list.
function FF_entry_delete(cmp) {
    var par = cmp[$"parent"]
    if(!is_struct(par)) return false
    var list = par[$"cmp_list"]
    if(is_undefined(list) or list == noone or is_struct(list) or !ds_exists(list, ds_type_list)) return false
    var i = list_find_self(cmp,list)
    if(i == noone) return false
    ds_list_delete(list,i)
    global.ff.FF.frame.draw_break = true
    return true
}
