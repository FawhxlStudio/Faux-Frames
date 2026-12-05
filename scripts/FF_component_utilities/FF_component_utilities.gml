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
	var _top=cmp.xy[3]
    if(menu[$"keep_in_frame"] == true) {
        var _rt=global.ff.FF
        var _frame=_rt.frame.drawing_frame
        if(is_struct(_frame)) {
            var _bottom=_frame.xy[3]-_rt.surface_xy[1]
            var _ceiling=_frame.xy[1]-_rt.surface_xy[1]
            if(_top+menu.h>_bottom and cmp.xy[1]-menu.h>=_ceiling)
                _top=cmp.xy[1]-menu.h
        }
    }
    menu[$"xy"][1] = _top
	menu[$"xy"][2] = cmp[$"xy"][2]-menu[$"offx"]
	menu[$"xy"][3] = _top+menu.h
	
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


// Single-line native text synchronization. Do not trim valid free text,
// replay individual key presses, or calculate capacity from a stale caret.
function FF_input_field_sync(cmp) {
    var npt = cmp.inp_cfg
    var raw = keyboard_string
    var value = raw

    if(value != npt.str) {
        switch(npt.type) {
            case FF_input.num:
                if(value != "-") value = string_num(value)
                break
            case FF_input.posnum:
                value = string_posnum(value)
                break
            case FF_input.negnum:
                if(value != "-") value = string_negnum(value)
                break
            case FF_input.alpha: value = string_alpha(value); break
            case FF_input.alphanum: value = string_alphanum(value); break
        }
    }

    // Content validation is independent of presentation dimensions. Keep
    // configured character limits, but never delete input on a window resize.
    // Hosts can explicitly opt into the legacy pixel-width restriction.
    if(npt.limit != noone and string_length(value) > npt.limit)
        value = string_copy(value,1,max(0,npt.limit))
    if(cmp[$"limit_to_width"]==true and cmp[$"allow_long_text"]!=true) {
        var margin = global.ff.FF.margin
        var available = max(0,cmp.xy[2]-cmp.xy[0]-margin.SM-margin.STR_H-1)
        while(string_length(value)>0 and string_width(value)>available)
            value = string_copy(value,1,string_length(value)-1)
    }

    npt.str = value
    // Leave native input intact unless an actual validation rule rejected it.
    if(value != raw) keyboard_string = value
    return value
}
