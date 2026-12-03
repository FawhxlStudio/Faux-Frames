// Frame identity, state and appearance. Layout is initialized by gui_frame_create().
function FFFrame(_w, _h, _uid) constructor {
    
    #region Defaults
    
    w = _w
    h = _h
    uid = _uid
    bg = false
    fg = false
    active = false
    drag = false
    autodrag = false
    focus = false
    scroll = false
    resize = false
    resize_w = true      // Resize_w and h are true 
    resize_h = true      // Because they depend on resize anyway
    autosize = false
    title = false
    xbtn = false
    pbtn = false
    mbtn = false
    output = false
    input = false
    drag_override = false
    tab_group = false
    owner = noone     // Player Specific Frame
    bga = 1
    bgc = [global.ff.FF.color.black.rgb,global.ff.FF.color.black.rgb,global.ff.FF.color.gray.darker.rgb,global.ff.FF.color.gray.darker.rgb]
    fga = 1
    fgc = [global.ff.FF.color.white.rgb,global.ff.FF.color.white.rgb,global.ff.FF.color.gray.lighter.rgb,global.ff.FF.color.gray.lighter.rgb]
    
    #endregion
    
}

function gui_frame_create(w, h, uid) {

	#region Init
    
	    // Args

	    if(global.ff.FF.debug) trace("Begin Create Frame: " + uid)
    
	    // Delete old frame w/ matching UID
	    var gfi = get_frame(uid)
	    if(gfi != noone) ds_list_delete(global.ff.FF.frame.map_list,gfi)
    
	    // Add to global.ff.FF.frame.map_list, get element to init
	    var i = ds_list_size(global.ff.FF.frame.map_list)
	    global.ff.FF.frame.map_list[|i] = new FFFrame(w, h, uid)
	    var e = global.ff.FF.frame.map_list[|i]
    
	#endregion

	#region Init XX/YY/W/H // Updatees
    
	    // Frame Auto Align
	    e.hvalign = [fa_middle,fa_center]
    
	    var w2 = e.w/2
	    var h2 = e.h/2
    
	    // Use: when we want to refrence frame from center origin
	    e.xy = []
	    e.xy[0] = global.ff.FF.margin.RW2 - w2                              // Updatee
	    e.xy[1] = global.ff.FF.margin.RH2 - h2                              // Updatee
	    e.xy[2] = e.xy[0] + e.w                     // Updatee
	    e.xy[3] = e.xy[1] + e.h                     // Updatee
	    e.wo = e.w                                      // Updatee
	    e.ho = e.h                                      // Updatee
	    e.xx = lerp(e.xy[0],e.xy[2],0.5)            // Updatee
	    e.yy = lerp(e.xy[1],e.xy[3],0.5)            // Updatee
	    e.marginx = global.ff.FF.margin.BG
	    e.marginy = global.ff.FF.margin.BG
	    e.content_ho = 0

	#endregion

	#region Label/Tab Defaults;
    
	    e.ttl_cfg = {}
	    var ttl = e.ttl_cfg
	    ttl.uid = string(uid)
	    ttl.xy = []
	    ttl.xy[0] = (e.xy[0])                           // Updatee
	    ttl.xy[1] = (e.xy[1])                           // Updatee
	    ttl.xy[2] = (e.xy[2])                           // Updatee
	    ttl.xy[3] = ((e.xy[1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	    ttl.w = ttl.xy[2]-ttl.xy[0]                 // Updatee
	    ttl.h = ttl.xy[3]-ttl.xy[1]                 // Updatee
	    ttl.xx = lerp(ttl.xy[0],ttl.xy[2],0.5)      // Updatee
	    ttl.yy = lerp(ttl.xy[1],ttl.xy[3],0.5)      // Updatee
	    ttl.w_mn = string_width(ttl.uid)                // label_active min width (for minimizing frame)
	    ttl.bga = 1
	    ttl.bgc = [c_dkgray,c_dkgray,c_black,c_black]
	    ttl.fga = 1
	    ttl.fgc = [c_ltgray,c_ltgray,c_white,c_white]
	    ttl.bgc_o = []
	    ttl.bgc_o = array_dupe(ttl.bgc_o,ttl.bgc)
	    ttl.fgc_o = []
	    ttl.fgc_o = array_dupe(ttl.fgc_o,ttl.fgc)
	    ttl.str_cfg = {}
	    ttl.str_cfg.bga = ttl.bga
	    ttl.str_cfg.bgc = ttl.bgc
	    ttl.str_cfg.fga = ttl.fga
	    ttl.str_cfg.fgc = ttl.fgc
	    ttl.pbtn = false
	    ttl.mbtn = false
	    e.tg_cfg = {}
	    var tg = e.tg_cfg
	    tg.uid = noone
	    tg.xy = []
	    tg.xy[0] = (e.xy[0])                            // Updatee
	    tg.xy[1] = (ttl.xy[3])                          // Updatee
	    tg.xy[2] = (e.xy[2])                            // Updatee
	    tg.xy[3] = ((tg.xy[1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	    tg.w = tg.xy[2]-tg.xy[0]                    // Updatee
	    tg.h = tg.xy[3]-tg.xy[1]                    // Updatee
	    tg.xx = lerp(tg.xy[0],tg.xy[2],0.5)         // Updatee
	    tg.yy = lerp(tg.xy[0],tg.xy[2],0.5)         // Updatee

	#endregion

	#region Content Inits
    
	    // Content Mode Flag
	    e.mode = FF_content.none
    
	    #region Console Defaults
        
	        e.con_cfg = {}
        
	        // Console
	        var con = e.con_cfg
	        con.fga = e.fga
	        con.fgc = e.fgc
	        con.bga = e.bga
	        con.bgc = e.bgc
	        con.sep = global.ff.FF.margin.STR_H
	        con.marginx = global.ff.FF.margin.SM
	        con.marginy = global.ff.FF.margin.SM
	        con.xy = []
	        con.xy[0] = e.xy[0] + con.marginx       // Updatee
	        con.xy[1] = e.xy[1] + con.marginy       // Updatee
	        if(e.title) con.xy[1] += ttl.h          // Updatee
	        if(e.tab_group) con.xy[1] += tg.h       // Updatee
	        con.xy[2] = e.xy[2] - con.marginx       // Updatee
	        con.xy[3] = e.xy[3] - con.marginy       // Updatee
	        con.w = con.xy[2] - con.xy[0]           // Updatee
	        con.h = con.xy[3] - con.xy[1]           // Updatee
	        con.xx = lerp(con.xy[0],con.xy[2],0.5)  // Updatee
	        con.yy = lerp(con.xy[1],con.xy[3],0.5)  // Updatee
	        con.offx = 0                                    // Updatee
	        con.offy = 0                                    // Updatee
	        con.hvalign = []
	        con.hvalign[0] = fa_left
	        con.hvalign[1] = fa_top
	        con.out_cfg = noone
	        con.inp_cfg = {}
        
	        // Input
	        var npt = con.inp_cfg
	        npt.arr = array_create(1,"")
	        npt.arri = 0
	        npt.xy = array_create(4,0)
	        npt.xy[0] = e.xy[0]
	        npt.xy[1] = e.xy[3]-(global.ff.FF.margin.STR_H+(global.ff.FF.margin.SM*2))
	        npt.xy[2] = e.xy[2]
	        npt.xy[3] = e.xy[3]
	        npt.str = ""
	        npt.time = true
	        npt.carot_cfg = {}
        
	        // Carot
	        var crt = npt.carot_cfg
	        crt.xy = array_create(4,0)
	        crt.xy[0] = (npt.xy[0]+global.ff.FF.margin.SM)+string_width(npt.str)
	        crt.xy[1] = npt.xy[1]+global.ff.FF.margin.SM
	        crt.xy[2] = (npt.xy[0]+(global.ff.FF.margin.SM+global.ff.FF.margin.STR_H))+string_width(npt.str)
	        crt.xy[3] = npt.xy[3]-global.ff.FF.margin.SM
    
	    #endregion
    
	    #region Components
        
	        e.cmpnt_cfg = {}
        
	        var cmpn = e.cmpnt_cfg
	        cmpn.varr = [[]]
	        cmpn.marginx = global.ff.FF.margin.SM
	        cmpn.marginy = global.ff.FF.margin.BG
	        cmpn.hvalign = [fa_middle,fa_center]
        
	    #endregion

	#endregion

	if(global.ff.FF.debug) trace("End Create Frame: " + uid + " index @ " + i)

	// Return index of new frame
	return i

}

function get_frame(uid) {

	// Args

	// Find Frame by UID; Return index in list
	for(var i = 0; i < ds_list_size(global.ff.FF.frame.map_list); i++) {
    
	    var e = global.ff.FF.frame.map_list[|i]
    
	    if(e[$"uid"] == uid) return i
    
	}

	// If not found return noone
	return noone

}

function frame_minimize(e) {
	
	var w2 = e[$"w"]/2
	var h2 = e[$"h"]/2
	
	#region Init CFG Vars
		
	    var ttl = e[$"ttl_cfg"]         // Title
	    var tg = e[$"tg_cfg"]           // Tag Group
	    var con = e[$"con_cfg"]         // Console
	    var out = con[$"out_cfg"]         // Output
	    var npt = con[$"inp_cfg"]        // Input
	    var crt = npt[$"carot_cfg"]     // Carot
	    var cmpn = e[$"cmpnt_cfg"]      // Component
		
	#endregion
	
	ttl[$"mbtn"] = !ttl[$"mbtn"]
	
	// Set new width/height; Made sloppy xx/yy adjustements
	// inorder to stop window from moving around when (un)minimizing
	if(ttl[$"mbtn"]) {
		
	    e[$"wo"] = e[$"w"]
	    e[$"ho"] = e[$"h"]
	    e[$"xy"][2] = e[$"xy"][0] + ttl[$"w_mn"]
	    e[$"xy"][3] = e[$"xy"][1] + ttl[$"h"]
	    e[$"w"] = e[$"xy"][2] - e[$"xy"][0]
	    e[$"h"] = e[$"xy"][3] - e[$"xy"][1]
		
	} else {
		
	    e[$"xy"][2] = e[$"xy"][0] + e[$"wo"]
	    e[$"xy"][3] = e[$"xy"][1] + e[$"ho"]
	    e[$"w"] = e[$"xy"][2] - e[$"xy"][0]
	    e[$"h"] = e[$"xy"][3] - e[$"xy"][1]
		
	}
	
	return noone
	
}

function update_tabs() {
	
	// Clear tab data
	global.ff.FF.frame.tab_array_map = {}
	
	// Iterate and repopulat tab data
	for(var i = 0; i < ds_list_size(global.ff.FF.frame.map_list); i++) {
		
	    var e = global.ff.FF.frame.map_list[|i]
	    if(!e[$"tab_group"]) continue // Skip if tab_group_active disabled
		
	    var tg = e[$"tg_cfg"]           // Tag Group
		
	    if(variable_struct_exists(global.ff.FF.frame.tab_array_map,string(tg[$"uid"])))
	        global.ff.FF.frame.tab_array_map[$string(tg[$"uid"])][array_length_1d(global.ff.FF.frame.tab_array_map[$string(tg[$"uid"])])] = e[$"uid"]
	    else global.ff.FF.frame.tab_array_map[$string(tg[$"uid"])] = [e[$"uid"]]
		
	}
	
	return noone
	
}

function enable_title_buttons(e) {
	
	// Args
	
	// Enable
	e[$"xbtn"] = true
	e[$"pbtn"] = true
	e[$"mbtn"] = true
	
	return noone
	
}

function disable_title_buttons(e) {
	
	// Args
	
	// Disable
	e[$"xbtn"] = false
	e[$"pbtn"] = false
	e[$"mbtn"] = false
	
	return noone
	
}

function is_tab_group_active(tab_group_uid) {
	
	// Arg
	
	// Iterate and repopulat tab data
	for(var i = 0; i < ds_list_size(global.ff.FF.frame.map_list); i++) {
		
	    var e = global.ff.FF.frame.map_list[|i]
	    if(e[$"tg_cfg"][$"uid"] == tab_group_uid and e[$"tab_group"] and e[$"active"]) return true
		
	}
	
	return false
	
}

function cmpnt_find_type_first(varr, toFind) {
	
	#region Params
		
		
	#endregion
	
	var result = noone
	var varrh = array_height_2d(varr)
	for(var iy = 0; iy < varrh; iy++) {
		
	    var varrw = array_length_2d(varr,iy)
	    for(var ix = 0; ix < varrw; ix++) {
			
	        if(varr[iy][ix][$"cmpnt_type"] == toFind) {
				
	            result = [iy,ix]
	            break
				
	        }
			
	    }
		
	    if(result != noone) break
		
	}
	
	return result
	
}

function cmpnt_find_type_last(varr, toFind) {
	
	#region Params
		
		
	#endregion
	
	var result = noone
	var varrh = array_height_2d(varr)
	for(var iy = 0; iy < varrh; iy++) {
		
	    var varrw = array_length_2d(varr,iy)
	    for(var ix = 0; ix < varrw; ix++) {
			
	        if(varr[iy][ix][$"cmpnt_type"] == toFind)
	            result = [iy,ix]
				
	    }
		
	}
	
	return result
	
}

function set_top_frame(gfi) {
	
	// Params
	
	if(!is_undefined(global.ff.FF.frame.map_list[|gfi]) and global.ff.FF.frame.map_list[|gfi] != noone) {
		
	    var e = global.ff.FF.frame.map_list[|gfi]
	    ds_list_delete(global.ff.FF.frame.map_list,gfi)
	    ds_list_add(global.ff.FF.frame.map_list,e)
		
	}
	
	return ds_list_size(global.ff.FF.frame.map_list)-1
	
}
