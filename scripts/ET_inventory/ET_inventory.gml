function init_inv(pmli) {
	
	// Param
	
	// Make Frame; Static
	var gfi = gui_frame_create(M.FF.runtime_width*0.9,M.FF.runtime_height*0.9,string("{0}{1}{2}",M.ET.command.inv.str,M.ET.command.menu_infix,pmli))
	
	// Shorten Accessors
	var e = M.FF.frame.map_list[|gfi]
	var cmpn = e[$"cmpnt_cfg"]
	
	// Config Frame
	e[$"bg"] = true
	e[$"fg"] = true
	e[$"mode"] = FF_content.cmpnt
	e[$"focus_lock"] = true
	e[$"autodrag"] = true
	e[$"hvalign"][0] = fa_middle
	e[$"hvalign"][1] = fa_center
	e[$"owner"] = pmli
	
	#region Config Components
		
	    // Init
	    cmpn[$"marginx"] = M.FF.margin.MD
	    cmpn[$"varr"] = [[],[],[],[]] // Have no clue why I have to do this here now, GMEdit issue.
	    e[$"cmpnt_cfg"][$"hvalign"] = [fa_middle,fa_center]
		
	    // Header 1
	    cmpn[$"varr"][0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	    var cmp = cmpn[$"varr"][0][0]
	    cmp[$"w_pct"] = .975
	    cmp[$"h_pct"] = .01
	    cmp[$"hvalign"] = []
	    cmp[$"hvalign"][0] = fa_left
	    cmp[$"hvalign"][1] = fa_top
	    cmp[$"str"] = "Equipment"
		
	    // Entity Preview + Equipment Slots
	    var w2 = e[$"w"]-(cmpn[$"marginx"]*6)
	    cmpn[$"varr"][1][0] = preview_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Preview",FF_action.none,true)
	    var cmp = cmpn[$"varr"][1][0]
	    cmp[$"w_pct"] = .3
	    cmp[$"h_pct"] = .4
	    cmp[$"hvalign"] = [fa_left,fa_center]
	    cmp[$"ref"] = M.ET.player.map_list[pmli]
    cmp.on_draw = ET_preview_draw
		
	    // Wear Slots
	    cmpn[$"varr"][1][1] = slot_grid_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],3,4,"Wear",FF_action.none,true)
	    var cmp = cmpn[$"varr"][1][1]
	    cmp[$"w_pct"] = .3
	    cmp[$"h_pct"] = .4
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"type"] = FF_grids.wear
	    cmp[$"parent"] = e
	    var g = cmp[$"grid"]
	    g[#0,0][$"type"] = M.ET.slot_type.wear.back
	    g[#1,0][$"type"] = M.ET.slot_type.wear.head
	    g[#2,0][$"type"] = M.ET.slot_type.wear.hands
	    g[#0,1][$"type"] = M.ET.slot_type.wear.r_shoulder
	    g[#1,1][$"type"] = M.ET.slot_type.wear.torso
	    g[#2,1][$"type"] = M.ET.slot_type.wear.l_shoulder
	    g[#0,2][$"type"] = M.ET.slot_type.wear.r_arm
	    g[#1,2][$"type"] = M.ET.slot_type.wear.waist
	    g[#2,2][$"type"] = M.ET.slot_type.wear.l_arm
	    g[#0,3][$"type"] = M.ET.slot_type.wear.r_leg
	    g[#1,3][$"type"] = M.ET.slot_type.wear.feet
	    g[#2,3][$"type"] = M.ET.slot_type.wear.l_arm
		
	    // Wield Slots
	    cmpn[$"varr"][1][2] = slot_grid_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],2,1,"Wield/Hold",FF_action.none,true)
	    var cmp = cmpn[$"varr"][1][2]
	    cmp[$"w_pct"] = .3
	    cmp[$"h_pct"] = .4
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"type"] = FF_grids.wield
	    cmp[$"parent"] = e
	    var g = cmp[$"grid"]
	    g[#0,0][$"type"] = M.ET.slot_type.wear.r_hand
	    g[#1,0][$"type"] = M.ET.slot_type.wear.l_hand
		
	    // Header 2
	    cmpn[$"varr"][2][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	    var cmp = cmpn[$"varr"][2][0]
	    cmp[$"w_pct"] = .975
	    cmp[$"h_pct"] = .01
	    cmp[$"hvalign"] = []
	    cmp[$"hvalign"][0] = fa_left
	    cmp[$"hvalign"][1] = fa_top
	    cmp[$"str"] = "Inventory"
		
	    // Inventory Slots
	    cmpn[$"varr"][3][0] = slot_grid_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],10,10,noone,FF_action.none,true)
	    var cmp = cmpn[$"varr"][3][0]
	    cmp[$"w_pct"] = .975
	    cmp[$"h_pct"] = .41
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"type"] = FF_grids.inv
	    cmp[$"parent"] = e
	    cmp[$"scl_w"] = true
	    cmp[$"scroll"] = true
	    cmp[$"grid_nums"] = true
		
	#endregion
	
	return noone
	
}

function add_to_inv(pmli, e) {
    
    #region Inventory reference
    
    var inv = get_p_inv(pmli)
    if(!is_struct(inv) or !is_struct(e)) return false
    var ref = e[$"ref"]
    if(!is_struct(ref)) return false
    var g = inv[$"cmpnt_cfg"][$"varr"][3][0][$"grid"]
    var gw = ds_grid_width(g)
    var gh = ds_grid_height(g)
    
    #endregion
    
    #region Find existing compatible stack
    
    if(ref.stack) {
        for(var iy = 0; iy < gh; iy++) {
            for(var ix = 0; ix < gw; ix++) {
                var slot = g[#ix,iy]
                var stack = slot[$"val_arr"]
                if(!is_array(stack)) continue
                var count = array_length(stack)
                if(count == 0 or count >= ref.stack_lim) continue
                if(stack[0][$"ref"].uid != ref.uid) continue
                if(!slot_drag_type_check(ref,slot[$"type"])) continue
                array_push(stack,e)
                slot.val_arr = stack
                return true
            }
        }
    }
    
    #endregion
    
    #region Find free compatible slot
    
    for(var iy = 0; iy < gh; iy++) {
        for(var ix = 0; ix < gw; ix++) {
            var slot = g[#ix,iy]
            if(slot[$"val"] != noone) continue
            var stack = slot[$"val_arr"]
            if(is_array(stack) and array_length(stack) > 0) continue
            if(!slot_drag_type_check(ref,slot[$"type"])) continue
            if(ref.stack) {
                slot.val = noone
                slot.val_arr = [e]
            } else {
                slot.val = e
                slot.val_arr = noone
            }
            return true
        }
    }
    
    #endregion
    
    // Keep the world item if no inventory slot can accept it.
    return false
    
}

function get_p_inv(pmli) {
	
	// Param
	
	var res = noone
	var gfml_sz = ds_list_size(M.FF.frame.map_list)
	for(var i = 0; i < gfml_sz; i++) {
		
	    var e = M.FF.frame.map_list[|i]
		
	    if(e[$"uid"] != string("{0}{1}{2}",M.ET.command.inv.str,M.ET.command.menu_infix,pmli)) continue
	    else { 
			
	        res = e
	        break
			
	    }
		
	}
	
	return res
	
}
