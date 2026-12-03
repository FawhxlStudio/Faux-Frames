function button_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.btn
		
	    // Other
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"i"] = 0
	    cmp[$"bgc_o"] = []
	    array_copy(cmp[$"bgc_o"],0,cmp[$"bgc"],0,array_length_1d(cmp[$"bgc"]))
		
	#endregion
	
	return cmp
	
}

function bind_button_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var opt = argument5
	    cmp[$"opt_cfg"] = {}
	    cmp[$"opt_cfg"][$"val"] = opt
	    var active = argument6
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.bnd_btn
		
	    // Additional Inits
	    cmp[$"bgc_o"] = []
	    array_copy(cmp[$"bgc_o"],0,cmp[$"bgc"],0,array_length_1d(cmp[$"bgc"]))
		
	#endregion
	
	return cmp
	
}

function color_picker_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var opt_arr = argument5
	    cmp[$"opt_cfg"] = {}
	    var opt = cmp[$"opt_cfg"]
	    opt[$"arr"] = opt_arr
	    opt[$"val"] = 0
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.col_pckr
		
	#endregion
	
	#region Additional
		
	    cmp[$"bgc_o"] = []
	    cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	    cmp[$"fgc_o"] = []
	    cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
		
	#endregion
	
	// Do Action (To Init Targets)
	color_picker_action(cmp)
	
	return cmp
	
}

function cmp_list_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var action = argument5
	    cmp[$"action"] = action
	    var active = argument6
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.cmp_list
		
	    // Other inits
	    cmp[$"cmp_list"] = ds_list_create()
	    cmp[$"cmp_list_toAdd"] = noone
	    cmp[$"parent"] = noone
	    cmp[$"surf_id"] = noone
	    cmp[$"surf_wh"] = [0,0]
	    cmp[$"surf_xy"] = [0,0]
	    cmp[$"resize"] = false
	    cmp[$"autosize"] = false
	    cmp[$"autodrag"] = false
	    cmp[$"scroll"] = true
	    cmp[$"scrolly"] = 0
	    cmp[$"scrolly_mn"] = 0
	    cmp[$"scrolly_mx"] = 0
	    cmp[$"cmpnt_cfg"] = {}
	    var cmpn = cmp[$"cmpnt_cfg"]
	    cmpn[$"varr"] = noone
	    cmpn[$"marginx"] = M.FF.margin.MD
	    cmpn[$"marginy"] = M.FF.margin.MD
	    cmpn[$"hvalign"] = [fa_middle,fa_top]
		
	#endregion
	
	return cmp
	
}

function container_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var action = argument5
	    cmp[$"action"] = action
	    var active = argument6
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.contain
		
	    // Additional Inits
	    cmp[$"cmpnt_cfg"] = {}
	    var cmpn = cmp[$"cmpnt_cfg"]
	    cmpn[$"varr"] = noone
	    cmpn[$"marginx"] = M.FF.margin.MD
	    cmpn[$"marginy"] = M.FF.margin.MD
	    cmpn[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"resize"] = false
	    cmp[$"autosize"] = false
	    cmp[$"autodrag"] = false
	    cmp[$"scroll"] = false
		
	    // Ref Init
	    cmp[$"ref"] = noone
	    cmp[$"load"] = false
		
	#endregion
	
	return cmp
	
}

function dropdown_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var opt_arr = argument5
	    cmp[$"opt_cfg"] = {}
	    var opt = cmp[$"opt_cfg"]
	    opt[$"arr"] = opt_arr
	    opt[$"val"] = 0
	    opt[$"scrolly"] = 0
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"state"] = false
	    cmp[$"cmpnt_type"] = FF_component.drop
		
	    // Addtional Inits (Dropdown Menu)
	    cmp[$"menu_cfg"] = {}
	    var menu = cmp[$"menu_cfg"]
	    menu[$"w_mx"] = (cmp[$"xy"][2]-cmp[$"xy"][0])
	    menu[$"w"] = menu[$"w_mx"]
	    cmp[$"cell_cfg"] = {}
	    var cell = cmp[$"cell_cfg"]
	    cell[$"w"] = menu[$"w_mx"]
	    cell[$"h"] = M.FF.margin.BG*2
	    menu[$"h_mx"] = cell[$"h"]*6
	    menu[$"h"] = clamp(cell[$"h"]*array_length_1d(opt[$"arr"]),cell[$"h"],menu[$"h_mx"])
	    menu[$"offx"] = 0
	    menu[$"offy"] = 0
	    menu[$"xy"] = array_create(4,noone)
	    menu[$"xy"][0] = cmp[$"xy"][0]
	    menu[$"xy"][1] = cmp[$"xy"][3]
	    menu[$"xy"][2] = cmp[$"xy"][2]-menu[$"offx"]
	    menu[$"xy"][3] = cmp[$"xy"][3]+menu[$"h"]
	    menu[$"scrollx"] = 0
	    menu[$"scrolly"] = cell[$"h"]*opt[$"val"]
	    cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	    cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
		
	#endregion
	
	return cmp
	
}

function entry_button_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.ent_btn
		
	    // Other
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"del_btn"] = true
	    cmp[$"bgc_o"] = []
	    array_copy(cmp[$"bgc_o"],0,cmp[$"bgc"],0,array_length_1d(cmp[$"bgc"]))
		
	#endregion
	
	return cmp
	
}

function horiz_space_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var spcr_w = argument5
	    cmp[$"w"] = spcr_w
	    var spcr_h = argument6
	    cmp[$"h"] = spcr_h
	    var spcr_type = argument7
	    cmp[$"type"] = spcr_type
	    var action = argument8
	    cmp[$"action"] = action
	    var active = argument9
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.horiz_spcr
		
	    // Additional Inits
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"str"] = ""
	    cmp[$"fill"] = false
	    cmp[$"line_w"] = 1
	    cmp[$"offy"] = 0 // For adjusting seperator using txt on top/bottom
	    cmp[$"w_mx"] = 0
	    cmp[$"w_mult"] = 0
	    cmp[$"str_arr"] = []    // Used for Complex String Spacers when elements need to be updated
		
	#endregion
	
	return cmp
	
}

function input_field_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var inp_type = argument6
	    cmp[$"inp_cfg"] = {}
	    var npt = cmp[$"inp_cfg"]
	    npt[$"type"] = inp_type
	    var action = argument7
	    cmp[$"action"] = action
	    var active = argument8
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.inpf
		
	    #region Additional Inits
			
	        cmp[$"w"] = xy[0]+((xy[2]-xy[0])/2)
	        cmp[$"h"] = xy[1]+((xy[3]-xy[1])/2)
	        cmp[$"state"] = false
	        npt[$"str"] = ""
	        npt[$"carot_cfg"] = {}
	        var crt = npt[$"carot_cfg"]
	        crt[$"xy"] = [0,0,0,0]
	        npt[$"w"] = cmp[$"w"]*.5
	        cmp[$"offy"] = string_height_ext(str,M.FF.margin.SM,cmp[$"w"]*.5)
	        npt[$"limit"] = noone
	        cmp[$"force_bounds"] = false
			
	        // BG/FG Color Olds
	        cmp[$"bgc_o"] = []
	        cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	        cmp[$"fgc_o"] = []
	        cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
			
	    #endregion
		
	#endregion
	
	return cmp
	
}

function iterator_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var opt = argument5
	    cmp[$"opt_cfg"] = opt
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.iter
		
	#endregion
	
	#region Additional Inits
		
	    // BG/FG Color Olds
	    cmp[$"bgc_o"] = []
	    cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	    cmp[$"fgc_o"] = []
	    cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
		
	#endregion
	
	// Do Action (Init)
	iterator_action(cmp,1)
	
	return cmp
	
}

function label_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var fgc_arr = argument1
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument2
	    cmp[$"fga"] = fga
	    var str = argument3
	    cmp[$"str"] = str
	    var hvalign = argument4
	    cmp[$"hvalign"] = hvalign
	    cmp[$"cmpnt_type"] = FF_component.lbl
		
	#endregion
	
	// Additional Inits
	cmp[$"w_mx"] = 0
	cmp[$"w"] = string_width(cmp[$"str"])
	
	return cmp
	
}

function multi_field_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var action = argument5
	    cmp[$"action"] = action
	    var active = argument6
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.multf
		
	    // Other
	    cmp[$"selected"] = false
	    cmp[$"scroll"] = false
	    cmp[$"scrolly"] = 0
	    cmp[$"scrolly_mn"] = 0
	    cmp[$"scrolly_mx"] = 0
	    cmp[$"limit"] = noone
	    cmp[$"overwrite"] = false
	    cmp[$"str_cfg"] = {}
	    cmp[$"str_cfg"][$"type"] = noone
	    cmp[$"str_cfg"][$"hvalign"] = [fa_left,fa_top]
	    cmp[$"str_cfg"][$"limit"] = noone
	    cmp[$"str_cfg"][$"str"] = ""
	    cmp[$"str_cfg"][$"list_2d"] = ds_list_create()
	    cmp[$"str_cfg"][$"list_2d"][|0] = ds_list_create()
	    cmp[$"str_cfg"][$"write"] = true
	    cmp[$"str_cfg"][$"read"] = true
	    cmp[$"str_cfg"][$"bgc"] = cmp[$"bgc"]
	    cmp[$"str_cfg"][$"bga"] = cmp[$"bga"]
	    cmp[$"str_cfg"][$"fgc"] = cmp[$"fgc"]
	    cmp[$"str_cfg"][$"fga"] = cmp[$"fga"]
	    cmp[$"str_cfg"][$"marginx"] = M.FF.margin.MD
	    cmp[$"str_cfg"][$"marginy"] = M.FF.margin.MD
	    cmp[$"carot_cfg"] = {}
	    cmp[$"carot_cfg"][$"carot_end"] = true
	    cmp[$"carot_cfg"][$"xx"] = 0
	    cmp[$"carot_cfg"][$"yy"] = 0
	    cmp[$"carot_cfg"][$"xy"] = [0,0,0,0]
	    cmp[$"carot_cfg"][$"select_rng"] = noone
	    cmp[$"carot_cfg"][$"fgc"] = cmp[$"fgc"]
	    cmp[$"carot_cfg"][$"fga"] = cmp[$"fga"]
		
	#endregion
	
	return cmp
	
}

function picker_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var opt_arr = argument5
	    cmp[$"opt_cfg"] = {}
	    var opt = cmp[$"opt_cfg"]
	    opt[$"arr"] = opt_arr
	    opt[$"val"] = 0
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.pckr
		
	#endregion
	
	#region Additional
		
	    cmp[$"bgc_o"] = []
	    cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	    cmp[$"fgc_o"] = []
	    cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
		
	#endregion
	
	return cmp
	
}

function preview_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.preview
		
	#endregion
	
	// Additional Inits
	cmp[$"w"] = xy[2] - xy[0]
	cmp[$"h"] = xy[3] - xy[1]
	cmp[$"hvalign"] = [fa_middle,fa_center]
	cmp[$"ref"] = noone
	
	return cmp
	
}

function slider_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var sym = argument6
	    cmp[$"sym"] = sym
	    var val = argument7
	    cmp[$"val"] = val
	    var val_mn = argument8
	    cmp[$"val_mn"] = val_mn
	    var val_mx = argument9
	    cmp[$"val_mx"] = val_mx
	    var action = argument10
	    cmp[$"action"] = action
	    var active = argument11
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.sldr
		
	    // Additional
	    cmp[$"num_dec"] = 2
		
	#endregion
	
	return cmp
	
}

function slot_grid_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var columns = argument5
	    var rows = argument6
	    cmp[$"grid"] = ds_grid_create(columns,rows)
	    var str = argument7
	    cmp[$"str"] = str
	    var action = argument8
	    cmp[$"action"] = action
	    var active = argument9
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.slot_grid
		
	#endregion
	
	#region Additional Inits
		
	    cmp[$"w"] = xy[2] - xy[0]
	    cmp[$"h"] = xy[3] - xy[1]
	    cmp[$"bg"] = true
	    cmp[$"fg"] = true
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"scl_w"] = false
	    cmp[$"scl_h"] = false
	    cmp[$"scrolly"] = 0
	    cmp[$"scroll"] = false
	    cmp[$"grid_nums"] = false
	    cmp[$"type"] = FF_grids.none
	    cmp[$"parent"] = noone
	    cmp[$"bgc_o"] = []
	    array_copy(cmp[$"bgc_o"],0,cmp[$"bgc"],0,array_length_1d(cmp[$"bgc"]))
		
	#endregion
	
	#region Additional Grid Inits
		
	    var n = 0
	    for(var iy = 0; iy < ds_grid_height(cmp[$"grid"]); iy++) {
			
	        for(var ix = 0; ix < ds_grid_width(cmp[$"grid"]); ix++) {
				
	            n += 1
	            cmp[$"grid"][#ix,iy] = {}
	            var ge = cmp[$"grid"][#ix,iy]
	            ge[$"type"] = noone
	            ge[$"val"] = noone
	            ge[$"val_arr"] = noone
				
	        }
			
	    }
		
	#endregion
	
	return cmp
	
}

function toggle_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = invert_array(fgc_arr)
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var ste = argument6
	    cmp[$"state"] = ste
	    var action = argument7
	    cmp[$"action"] = action
	    var active = argument8
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.togl
		
	#endregion
	
	#region Additional
		
	    cmp[$"bgc_o"] = []
	    cmp[$"bgc_o"] = array_dupe(cmp[$"bgc_o"],cmp[$"bgc"])
	    cmp[$"fgc_o"] = []
	    cmp[$"fgc_o"] = array_dupe(cmp[$"fgc_o"],cmp[$"fgc"])
		
	#endregion
	
	return cmp
	
}

function vert_bar_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var str = argument5
	    cmp[$"str"] = str
	    var action = argument6
	    cmp[$"action"] = action
	    var active = argument7
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.vbar
		
	    // Other Inits
	    cmp[$"w"] = 15
	    cmp[$"h"] = M.FF.margin.BG*6
	    cmp[$"val_arr"] = noone
	    cmp[$"str_arr"] = []
		
	#endregion
	
	return cmp
	
}

function vert_space_create() {
	
	#region Args
		
	    var cmp = {}
	    var xy = argument0
	    cmp[$"xy"] = xy
	    var bgc_arr = argument1
	    cmp[$"bgc"] = bgc_arr
	    var bga = argument2
	    cmp[$"bga"] = bga
	    var fgc_arr = argument3
	    cmp[$"fgc"] = fgc_arr
	    var fga = argument4
	    cmp[$"fga"] = fga
	    var spcr_w = argument5
	    cmp[$"w"] = spcr_w
	    var spcr_h = argument6
	    cmp[$"h"] = spcr_h
	    var spcr_type = argument7
	    cmp[$"type"] = spcr_type
	    var action = argument8
	    cmp[$"action"] = action
	    var active = argument9
	    cmp[$"active"] = active
	    cmp[$"cmpnt_type"] = FF_component.vert_spcr
		
	    // Additional Inits
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"line_w"] = 1
		
	#endregion
	
	return cmp
	
}