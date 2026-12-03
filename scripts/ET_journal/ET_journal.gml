function init_log(pmli) {
	
	// Param
	
	// Make Frame; Static
	var gfi = gui_frame_create(M.FF.runtime_width*0.9,M.FF.runtime_height*0.9,string("{0}{1}{2}",M.ET.command.log.str,M.ET.command.menu_infix,pmli))
	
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
	
	#region Component Config
		
	    // Init
	    cmpn[$"varr"] = [[],[]] // Have no clue why I have to do this here now, GMEdit issue.
	    cmpn[$"hvalign"] = [fa_middle,fa_center]
		
	    // Header 1
	    cmpn[$"varr"][0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H,FF_spacer.line,noone,true)
	    var cmp = cmpn[$"varr"][0][0]
	    cmp[$"w_pct"] = .975
	    cmp[$"h_pct"] = .01
	    cmp[$"hvalign"] = [fa_left,fa_top]
	    cmp[$"str"] = "Journal"
		
	    // Component List
	    var varr = cmpn[$"varr"]
	    varr[1][0] = cmp_list_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],FF_action.none,true)
	    var cmp = varr[1][0]
	    cmp[$"w_pct"] = .3
	    cmp[$"h_pct"] = .9
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"bg"] = true
	    cmp[$"fg"] = true
	    cmp[$"scroll"] = true
	    cmp[$"parent"] = e
	    ds_list_add(cmp[$"cmp_list"],button_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],"Add Entry",FF_action.journal_add,true))
	    var btn = cmp[$"cmp_list"][|ds_list_size(cmp[$"cmp_list"])-1]
	    btn[$"parent"] = cmp
	    btn[$"w_pct"] = 1
	    btn[$"h_pct"] = .1
	    btn[$"hvalign"] = [fa_middle,fa_center]
		
	    // Vert Spacer
	    varr[1][1] = vert_space_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],e[$"w"]*0.01,e[$"h"]-(cmpn[$"marginy"]*3),FF_spacer.line,FF_action.none,true)
	    var cmp = varr[1][1]
	    cmp[$"w_pct"] = .01
	    cmp[$"h_pct"] = .85
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"line_w"] = 3
		
	    // Container
	    varr[1][2] = container_create([0,0,0,0],e[$"bgc"],e[$"bga"],e[$"fgc"],e[$"fga"],FF_action.journal_entry,true)
	    var cmp = varr[1][2]
	    cmp[$"w_pct"] = .6
	    cmp[$"h_pct"] = .9
	    cmp[$"hvalign"] = [fa_middle,fa_center]
	    cmp[$"bg"] = true
	    cmp[$"fg"] = true
	    cmp[$"cmpnt_cfg"][$"varr"] = [[],[],[],[]]
	    cmp[$"cmpnt_cfg"][$"marginx"] = M.FF.margin.SM
		
	    #region Container Components Config
			
	        // First Row
	        var varr2 = cmp[$"cmpnt_cfg"][$"varr"]
	        varr2[0][0] = input_field_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],"Entry Title",FF_input.none,FF_action.journal_uid,true)
	        var cmp2 = varr2[0][0]
	        cmp2[$"w_pct"] = .975
	        cmp2[$"h_pct"] = .1
	        cmp2[$"hvalign"] = [fa_middle,fa_center]
	        cmp2[$"bg"] = true
	        cmp2[$"fg"] = true
			
	        // Next Row
	        varr2[1][0] = button_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],"Pin",FF_action.journal_pin,true)
	        var cmp2 = varr2[1][0]
	        cmp2[$"w_pct"] = .3
	        cmp2[$"h_pct"] = .1
	        cmp2[$"hvalign"] = [fa_middle,fa_center]
	        cmp2[$"bg"] = true
	        cmp2[$"fg"] = true
	        varr2[1][1] = color_picker_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],cloth_color_arr(),FF_action.journal_color,true)
	        var cmp2 = varr2[1][1]
	        cmp2[$"w_pct"] = .6
	        cmp2[$"h_pct"] = .1
	        cmp2[$"hvalign"] = [fa_middle,fa_center]
	        cmp2[$"bg"] = true
	        cmp2[$"fg"] = true
			
	        // Next Row
	        varr2[2][0] = horiz_space_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],e[$"w"]*0.95,cmpn[$"marginy"]*2,FF_spacer.line,FF_action.none,true)
	        var cmp2 = varr2[2][0]
	        cmp2[$"w_pct"] = .975
	        cmp2[$"h_pct"] = .01
	        cmp2[$"hvalign"] = [fa_middle,fa_center]
	        cmp2[$"line_w"] = 1
			
	        // Last Row
	        varr2[3][0] = multi_field_create([0,0,0,0],invert_array(cmp[$"bgc"]),cmp[$"bga"],invert_array(cmp[$"fgc"]),cmp[$"fga"],FF_action.journal_notes,true)
	        var cmp2 = varr2[3][0]
	        cmp2[$"w_pct"] = .975
	        cmp2[$"h_pct"] = .7
	        cmp2[$"hvalign"] = [fa_middle,fa_center]
	        cmp2[$"bg"] = true
	        cmp2[$"fg"] = true
	        cmp2[$"scroll"] = true
			
	    #endregion
		
	#endregion
	
	return noone
	
}

function delete_entry(cmp) {
	
	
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
