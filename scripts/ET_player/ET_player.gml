function prompt_player_creation(w, h, hvalign, pmli) {
	
	#region Params
		
		
	#endregion
	
	#region Create Query
		
	    // Get Player Data
	    var p = M.FF.player.map_list[pmli]
	    M.FF.player.focus = pmli
		
	    #region Basic Info; Name - Gender Tab
			
	        // Todos: Multi-Line Bio text input?
			
	        // Make Frame; Dynamic; Tabbed; First
	        var gfi = gui_frame_create(w,h,M.FF.UID.char_basic)
			
	        // Shorten Accessors
	        var e = M.FF.frame.map_list[|gfi]
	        var tg = e[$"tg_cfg"]
			
	        // Config Frame
	        e[$"bg"] = true
	        e[$"fg"] = true
	        e[$"mode"] = FF_content.cmpnt
	        e[$"autosize"] = true
	        e[$"autodrag"] = true
	        e[$"hvalign"] = hvalign
	        e[$"title"] = true
	        e[$"tab_group"] = true
	        tg[$"uid"] = M.FF.UID.tg_char
			
	        #region Config Components
				
	            // Init
	            e[$"cmpnt_cfg"][$"varr"] = [[],[],[]]
	            var varr = e[$"cmpnt_cfg"][$"varr"]
	            e[$"cmpnt_cfg"][$"hvalign"] = [fa_middle,fa_center]
				
	            // Char Info header
	            varr[0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	            var cmp = varr[0][0]
	            cmp[$"w_pct"] = .975
	            cmp[$"h_pct"] = .01
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_left
	            cmp[$"hvalign"][1] = fa_top
	            cmp[$"str"] = "Character Info"
				
	            // First/Last Name Fields
	            varr[1][0] = input_field_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"First Name",FF_input.alpha,FF_action.char_fname,true)
	            cmp = varr[1][0]
	            cmp[$"w_pct"] = .45
	            cmp[$"h_pct"] = .1
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            cmp[$"inp_cfg"][$"limit"] = 18
	            cmp[$"inp_cfg"][$"str"] = "First"
	            varr[1][1] = input_field_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Last Name",FF_input.alpha,FF_action.char_lname,true)
	            cmp = varr[1][1]
	            cmp[$"w_pct"] = .45
	            cmp[$"h_pct"] = .1
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            cmp[$"inp_cfg"][$"limit"] = 18
	            cmp[$"inp_cfg"][$"str"] = "Last"
				
	            // Gender Toggles
	            varr[2][0] = toggle_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Male",M.FF.runtime_vertical_sync,[[FF_action.tog_tog,FF_action.inv,FF_action.char_male],noone,noone],true)
	            cmp = varr[2][0]
	            cmp[$"w_pct"] = .1
	            cmp[$"h_pct"] = .1
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            cmp[$"state"] = true
	            varr[2][1] = toggle_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Female",M.FF.runtime_vertical_sync,[[FF_action.tog_tog,FF_action.inv,FF_action.char_female],varr[2][0],noone],true)
	            cmp = varr[2][1]
	            cmp[$"w_pct"] = .1
	            cmp[$"h_pct"] = .1
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            varr[2][0][$"action"][1] = varr[2][1] // Set action for the first toggle now that the second one is created
				
	        #endregion
			
	        // Basic Info Tab Active First
	        e[$"active"] = true
			
	    #endregion
		
	    #region Appearance; Styles/Colors Tab
			
	        // Make Frame; Tabbed
	        var gfi = gui_frame_create(w,h,M.FF.UID.char_appear)
			
	        // Shorten Accessors
	        var e = M.FF.frame.map_list[|gfi]
	        var tg = e[$"tg_cfg"]
			
	        // Config Frame
	        e[$"bg"] = true
	        e[$"fg"] = true
	        e[$"mode"] = FF_content.cmpnt
	        e[$"autosize"] = true
	        e[$"autodrag"] = true
	        e[$"hvalign"] = hvalign
	        e[$"title"] = true
	        e[$"tab_group"] = true
	        tg[$"uid"] = M.FF.UID.tg_char
			
	        #region Config Components
				
	            // Init
	            e[$"cmpnt_cfg"][$"varr"] = [[],[],[],[],[]]
	            var varr = e[$"cmpnt_cfg"][$"varr"]
	            e[$"cmpnt_cfg"][$"hvalign"] = [fa_middle,fa_center]
				
	            // Char Appear Header
	            varr[0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	            var cmp = varr[0][0]
	            cmp[$"w_pct"] = .975
	            cmp[$"h_pct"] = .01
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_left
	            cmp[$"hvalign"][1] = fa_top
	            cmp[$"str"] = "Character Appearance"
				
	            #region Color Pickers + Labels
					
	                // First Row
	                varr[1][0] = label_create([0,0,0,0],e[$"fgc"],e[$"fga"],"Hair Color : ",[fa_middle,fa_center])
	                var cmp = varr[1][0]
	                cmp[$"w_pct"] = .3
	                cmp[$"h_pct"] = .15
	                varr[1][1] = color_picker_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],hair_color_arr(),FF_action.col_hair,true)
	                var cmp = varr[1][1]
	                cmp[$"w_pct"] = .6
	                cmp[$"h_pct"] = .15
	                cmp[$"hvalign"] = []
	                cmp[$"hvalign"][0] = fa_middle
	                cmp[$"hvalign"][1] = fa_center
					
	                // Next Row
	                varr[2][0] = label_create([0,0,0,0],e[$"fgc"],e[$"fga"],"Eye  Color : ",[fa_middle,fa_center])
	                var cmp = varr[2][0]
	                cmp[$"w_pct"] = .3
	                cmp[$"h_pct"] = .15
	                varr[2][1] = color_picker_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],eye_color_arr(),FF_action.col_eye,true)
	                var cmp = varr[2][1]
	                cmp[$"w_pct"] = .6
	                cmp[$"h_pct"] = .15
	                cmp[$"hvalign"] = []
	                cmp[$"hvalign"][0] = fa_middle
	                cmp[$"hvalign"][1] = fa_center
					
	                // Next Row
	                varr[3][0] = label_create([0,0,0,0],e[$"fgc"],e[$"fga"],"Skin Color : ",[fa_middle,fa_center])
	                var cmp = varr[3][0]
	                cmp[$"w_pct"] = .3
	                cmp[$"h_pct"] = .15
	                varr[3][1] = color_picker_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],skin_color_arr(),FF_action.col_skin,true)
	                var cmp = varr[3][1]
	                cmp[$"w_pct"] = .6
	                cmp[$"h_pct"] = .15
	                cmp[$"hvalign"] = []
	                cmp[$"hvalign"][0] = fa_middle
	                cmp[$"hvalign"][1] = fa_center
					
	                // Last Row
	                varr[4][0] = label_create([0,0,0,0],e[$"fgc"],e[$"fga"],"Underwear: ",[fa_middle,fa_center])
	                var cmp = varr[4][0]
	                cmp[$"w_pct"] = .3
	                cmp[$"h_pct"] = .15
	                varr[4][1] = color_picker_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cloth_color_arr(),FF_action.col_und,true)
	                var cmp = varr[4][1]
	                cmp[$"w_pct"] = .6
	                cmp[$"h_pct"] = .15
	                cmp[$"hvalign"] = []
	                cmp[$"hvalign"][0] = fa_middle
	                cmp[$"hvalign"][1] = fa_center
					
	            #endregion
				
	            // Preview
	            varr[5][0] = preview_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"",FF_action.none,true)
	            var cmp = varr[5][0]
	            cmp[$"w_pct"] = .4
	            cmp[$"h_pct"] = .6
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            cmp[$"ref"] = p
				
	        #endregion
			
	    #endregion
		
	    #region Attributes Tab
			
	        // Init
	        var gfi = gui_frame_create(w,h,M.FF.UID.char_att)
			
	        // Shorten Accessors
	        var e = M.FF.frame.map_list[|gfi]
	        var tg = e[$"tg_cfg"]
			
	        // Config Frame
	        e[$"bg"] = true
	        e[$"fg"] = true
	        e[$"mode"] = FF_content.cmpnt
	        e[$"autosize"] = true
	        e[$"autodrag"] = true
	        e[$"hvalign"] = hvalign
	        e[$"title"] = true
	        e[$"tab_group"] = true
	        tg[$"uid"] = M.FF.UID.tg_char
			
	        #region Config Components
				
	            // Init
	            e[$"cmpnt_cfg"][$"varr"] = [[],[],[],[],[],[],[],[],[]]
	            var varr = e[$"cmpnt_cfg"][$"varr"]
	            e[$"cmpnt_cfg"][$"hvalign"] = [fa_middle,fa_center]
				
	            // CFG
	            var cfg = p[$"att_cfg"]
				
	            // Stats Header
	            varr[0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	            var cmp = varr[0][0]
	            cmp[$"w_pct"] = .975
	            cmp[$"h_pct"] = .01
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_left
	            cmp[$"hvalign"][1] = fa_top
	            cmp[$"str"] = "Reassign Attribute Points"
				
	            #region State Iterators
					
		            // First Row
		            varr[1][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"end_cfg"],FF_action.iter_end,true)
		            var cmp = varr[1][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
		            // Next Row
		            varr[2][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"str_cfg"],FF_action.iter_str,true)
		            var cmp = varr[2][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
		            // Next Row
		            varr[3][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"dex_cfg"],FF_action.iter_dex,true)
		            var cmp = varr[3][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
		            // Next Row
		            varr[4][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"int_cfg"],FF_action.iter_int,true)
		            var cmp = varr[4][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
		            // Next Row
		            varr[5][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"cha_cfg"],FF_action.iter_cha,true)
		            var cmp = varr[5][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
		            // Last Row
		            varr[6][0] = iterator_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],cfg[$"fat_cfg"],FF_action.iter_fat,true)
		            var cmp = varr[6][0]
		            cmp[$"w_pct"] = .75
		            cmp[$"h_pct"] = .15
		            cmp[$"hvalign"] = []
		            cmp[$"hvalign"][0] = fa_middle
		            cmp[$"hvalign"][1] = fa_center
					
	            #endregion
				
	            // Point Header
	            varr[7][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.str_cmplx,noone,true)
	            var cmp = varr[7][0]
	            cmp[$"w_pct"] = .975
	            cmp[$"h_pct"] = .01
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            cmp[$"str_arr"] = ["Free: ",[cfg,FFk.free]," / ",[cfg,FFk.total]]
				
	            // Confirm/Cancel Buttons
	            varr[8][0] = button_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Confirm",FF_action.char_done,true)
	            var cmp = varr[8][0]
	            cmp[$"w_pct"] = .4
	            cmp[$"h_pct"] = .15
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
	            varr[8][1] = button_create([0,0,0,0],invert_array(e[$"bgc"]),e[$"bga"],invert_array(e[$"fgc"]),e[$"fga"],"Cancel",FF_action.char_cancel,true)
	            var cmp = varr[8][1]
	            cmp[$"w_pct"] = .4
	            cmp[$"h_pct"] = .15
	            cmp[$"hvalign"] = []
	            cmp[$"hvalign"][0] = fa_middle
	            cmp[$"hvalign"][1] = fa_center
				
	        #endregion
			
		    /* TODO TODO TODO TODO
			
		    #region Traits/Skills Tab
				
		        // Init
		        var gfi = gui_frame_create(w,h,"Traits and Skills")
				
		        // Shorten Accessors
		        var e = M.FF.frame.map_list[|gfi]
		        var tg = e[$"tg_cfg"]
				
		        // Config Frame
		        e[$"bg"] = true
		        e[$"fg"] = true
		        e[$"mode"] = FF_content.cmpnt
		        e[$"autosize"] = true
		        e[$"autodrag"] = true
		        e[$"hvalign"] = hvalign
		        e[$"title"] = true
		        e[$"tab_group"] = true
		        tg[$"uid"] = M.FF.UID.tg_char
				
		        #region Config Components
					
		            // Init
		            e[$"cmpnt_cfg"][$"varr"] = [[],[],[]]
		            var varr = e[$"cmpnt_cfg"][$"varr"]
		            e[$"cmpnt_cfg"][$"marginx"] = M.FF.margin.MD*2
					
		            // Trait/Skill Header
		            varr[0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
		            varr[0][0][$"w"] = e[$"w"]-(M.FF.margin.MD*2)
		            varr[0][0][$"w_mx"] = e[$"w"]
		            varr[0][0][$"w_mult"] = round2(varr[0][0][$"w"]/e[$"w"],2)
		            varr[0][0][$"str"] = "Character Traits & Skills"
		            varr[0][0][$"fill"] = false
		            varr[0][0][$"hvalign"][0] = fa_left
		            varr[0][0][$"hvalign"][1] = fa_bottom
		            varr[0][0][$"line_w"] = 1
					
		        #endregion
				
		    #endregion
			
		    */
			
		    // Finally (To update the global tab_group_active variable which is a map of arrays)
		    update_tabs()
			
		#endregion
		
	#endregion
	
	return gfi
	
}

function init_player_hud_stats(pmli) {
	
	// Params
	
	// Init Stat Vars
	var p = M.FF.player.map_list[pmli]
	var cfg = p[$"stat_cfg"]
	var hea = cfg[$"hea_cfg"]
	var man = cfg[$"man_cfg"]
	var sta = cfg[$"sta_cfg"]
	var hun = cfg[$"hun_cfg"]
	var thi = cfg[$"thi_cfg"]
	var sle = cfg[$"sle_cfg"]
	var spe = cfg[$"spe_cfg"]
	
	// Init GUI Vars
	var gfi = gui_frame_create(M.FF.margin.RW4,M.FF.margin.RH4,string("{0}{1}{2}",M.FF.UID.hud_stat[0],pmli,M.FF.UID.hud_stat[1]))
	var e = M.FF.frame.map_list[|gfi]
	e[$"fg"] = true
	e[$"mode"] = FF_content.cmpnt
	e[$"hvalign"] = [fa_left,fa_top]
	e[$"autodrag"] = true
	e[$"autosize"] = true
	     
	#region Componet Config
		
	    // Init Components
	    e[$"cmpnt_cfg"][$"varr"] = [[],[]]
	    var varr = e[$"cmpnt_cfg"][$"varr"]
	    e[$"cmpnt_cfg"][$"hvalign"] = [fa_middle,fa_center]
		
	    // Stats header
	    varr[0][0] = horiz_space_create([0,0,0,0],e[$"fgc"],e[$"bga"],e[$"fgc"],e[$"bga"],e[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
	    var cmp = varr[0][0]
	    cmp[$"w_pct"] = .975
	    cmp[$"h_pct"] = .01
	    cmp[$"hvalign"] = []
	    cmp[$"hvalign"][0] = fa_left
	    cmp[$"hvalign"][1] = fa_top
	    cmp[$"str"] = "Stats"
		
	    #region Vertical Bars
			
	        // Health
	        varr[1][0] = vert_bar_create([0,0,0,0],[M.FF.color.red.rgb,M.FF.color.red.rgb,M.FF.color.red.dark.rgb,M.FF.color.red.dark.rgb],1,
	                        [M.FF.color.red.dark.rgb,M.FF.color.red.dark.rgb,M.FF.color.red.rgb,M.FF.color.red.rgb],1,"Health",FF_action.none,true) // Health
	        var cmp = varr[1][0]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[hea,FFk.val],[hea,FFk.val_mn],[hea,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Health:",[[hea,FFk.val]," / ",[hea,FFk.val_mx]]]
			
	        // Mana
	        varr[1][1] = vert_bar_create([0,0,0,0],[M.FF.color.blue.neon.rgb,M.FF.color.blue.neon.rgb,M.FF.color.blue.dark.rgb,M.FF.color.blue.dark.rgb],1,
	                        [M.FF.color.blue.dark.rgb,M.FF.color.blue.dark.rgb,M.FF.color.blue.neon.rgb,M.FF.color.blue.neon.rgb],1,"Mana",FF_action.none,true) // Mana
	        var cmp = varr[1][1]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[man,FFk.val],[man,FFk.val_mn],[man,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Mana:",[[man,FFk.val]," / ",[man,FFk.val_mx]]]
			
	        // Stamina
	        varr[1][2] = vert_bar_create([0,0,0,0],[M.FF.color.white.rgb,M.FF.color.white.rgb,M.FF.color.gray.darker.rgb,M.FF.color.gray.darker.rgb],1,
	                        [M.FF.color.gray.darker.rgb,M.FF.color.gray.darker.rgb,M.FF.color.white.rgb,M.FF.color.white.rgb],1,"Stamina",FF_action.none,true) // Stamina
	        var cmp = varr[1][2]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[sta,FFk.val],[sta,FFk.val_mn],[sta,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Stamina:",[[sta,FFk.val]," / ",[sta,FFk.val_mx]]]
			
	        // Hunger
	        varr[1][3] = vert_bar_create([0,0,0,0],[M.FF.color.bronze.rgb,M.FF.color.bronze.rgb,M.FF.color.brown.rgb,M.FF.color.brown.rgb],1,
	                        [M.FF.color.brown.rgb,M.FF.color.brown.rgb,M.FF.color.bronze.rgb,M.FF.color.bronze.rgb],1,"Hunger",FF_action.none,true) // Hunger
	        var cmp = varr[1][3]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[hun,FFk.val],[hun,FFk.val_mn],[hun,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Hunger:",[[hun,FFk.val]," / ",[hun,FFk.val_mx]]]
			
	        // Thirst
	        varr[1][4] = vert_bar_create([0,0,0,0],[M.FF.color.cyan.rgb,M.FF.color.cyan.rgb,M.FF.color.cyan.dark.rgb,M.FF.color.cyan.dark.rgb],1,
	                        [M.FF.color.cyan.dark.rgb,M.FF.color.cyan.dark.rgb,M.FF.color.cyan.rgb,M.FF.color.cyan.rgb],1,"Thirst",FF_action.none,true) // Thirst
	        var cmp = varr[1][4]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[thi,FFk.val],[thi,FFk.val_mn],[thi,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Thirst:",[[thi,FFk.val]," / ",[thi,FFk.val_mx]]]
			
	        // Sleep
	        varr[1][5] = vert_bar_create([0,0,0,0],[M.FF.color.purple.rgb,M.FF.color.purple.rgb,M.FF.color.purple.dark.rgb,M.FF.color.purple.dark.rgb],1,
	                        [M.FF.color.purple.dark.rgb,M.FF.color.purple.dark.rgb,M.FF.color.purple.rgb,M.FF.color.purple.rgb],1,"Sleep",FF_action.none,true) // Sleep
	        var cmp = varr[1][5]
	        cmp[$"w_pct"] = .075
	        cmp[$"h_pct"] = .75
	        cmp[$"hvalign"] = []
	        cmp[$"hvalign"][0] = fa_middle
	        cmp[$"hvalign"][1] = fa_center
	        cmp[$"val_arr"] = [[sle,FFk.val],[sle,FFk.val_mn],[sle,FFk.val_mx]]
	        cmp[$"str_arr"] = ["Sleep:",[[sle,FFk.val]," / ",[sle,FFk.val_mx]]]
			
	    #endregion
		
	#endregion
	
	// Activate
	e[$"active"] = true
	
	return noone
	
}

function init_char_sheet() {
	
	return noone
	
}

function init_char(pmli) {
	
	// Param
	
	// Init
	var p = M.FF.player.map_list[pmli]
	
	// Misc
	p[$"type"] = FFv.player
	
	// Position/Size Vars
	p[$"xx"] = M.FF.margin.RW2
	p[$"yy"] = M.FF.margin.RH2
	p[$"rsz"] = 67
	
	// Info Init
	p[$"fname"] = "First"
	p[$"lname"] = "Last"
	p[$"gender"] = FFv.male
	
	// Colors Init
	p[$"col_hair"] = hair_color_arr()[0]
	p[$"col_eye"] = eye_color_arr()[0]
	p[$"col_skin"] = skin_color_arr()[0]
	p[$"col_und"] = cloth_color_arr()[0]
	
	#region Attribute Init
		
	    // ATT CFG
	    p[$"att_cfg"] = {}
	    var cfg = p[$"att_cfg"]
	    cfg[$"free"] = M.FF.attribute.free
	    cfg[$"used"] = M.FF.attribute.used
	    cfg[$"total"] = M.FF.attribute.total
		
	    // Endurance CFG
	    cfg[$"end_cfg"] = {}
	    var cfg2 = cfg[$"end_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.endurance.uid
	    cfg2[$"str"] = M.FF.attribute.endurance.str
	    cfg2[$"val"] = M.FF.attribute.endurance.val
	    cfg2[$"val_mn"] = M.FF.attribute.endurance.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.endurance.val_mx
	    cfg2[$"desc"] = M.FF.attribute.endurance.desc
		
	    // Strength CFG
	    cfg[$"str_cfg"] = {}
	    cfg2 = cfg[$"str_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.strength.uid
	    cfg2[$"str"] = M.FF.attribute.strength.str
	    cfg2[$"val"] = M.FF.attribute.strength.val
	    cfg2[$"val_mn"] = M.FF.attribute.strength.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.strength.val_mx
	    cfg2[$"desc"] = M.FF.attribute.strength.desc
		
	    // Dexterity CFG
	    cfg[$"dex_cfg"] = {}
	    cfg2 = cfg[$"dex_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.dexterity.uid
	    cfg2[$"str"] = M.FF.attribute.dexterity.str
	    cfg2[$"val"] = M.FF.attribute.dexterity.val
	    cfg2[$"val_mn"] = M.FF.attribute.dexterity.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.dexterity.val_mx
	    cfg2[$"desc"] = M.FF.attribute.dexterity.desc
		
	    // Intelligence CFG
	    cfg[$"int_cfg"] = {}
	    cfg2 = cfg[$"int_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.intelligence.uid
	    cfg2[$"str"] = M.FF.attribute.intelligence.str
	    cfg2[$"val"] = M.FF.attribute.intelligence.val
	    cfg2[$"val_mn"] = M.FF.attribute.intelligence.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.intelligence.val_mx
	    cfg2[$"desc"] = M.FF.attribute.intelligence.desc
		
	    // Charisma CFG
	    cfg[$"cha_cfg"] = {}
	    cfg2 = cfg[$"cha_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.charisma.uid
	    cfg2[$"str"] = M.FF.attribute.charisma.str
	    cfg2[$"val"] = M.FF.attribute.charisma.val
	    cfg2[$"val_mn"] = M.FF.attribute.charisma.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.charisma.val_mx
	    cfg2[$"desc"] = M.FF.attribute.charisma.desc
		
	    // Fate CFG
	    cfg[$"fat_cfg"] = {}
	    cfg2 = cfg[$"fat_cfg"]
	    cfg2[$"uid"] = M.FF.attribute.fate.uid
	    cfg2[$"str"] = M.FF.attribute.fate.str
	    cfg2[$"val"] = M.FF.attribute.fate.val
	    cfg2[$"val_mn"] = M.FF.attribute.fate.val_mn
	    cfg2[$"val_mx"] = M.FF.attribute.fate.val_mx
	    cfg2[$"desc"] = M.FF.attribute.fate.desc
		
	#endregion
	
	return noone
	
}

function fini_char(pmli) {
	
	// Param
	
	// Init
	var p = M.FF.player.map_list[pmli]
	
	// Position/Size Vars
	p[$"xx"] = M.FF.margin.RW2
	p[$"yy"] = M.FF.margin.RH2
	p[$"rsz"] = 100
	
	#region Stats
		
	    // STAT CFG
	    p[$"stat_cfg"] = {}
	    var cfg = p[$"stat_cfg"]
		
	    // Health CFG
	    cfg[$"hea_cfg"] = {}
	    var cfg2 = cfg[$"hea_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.vHealth.mod_varr
	    cfg2[$"str"] = M.FF.stat.vHealth.str
	    cfg2[$"val"] = M.FF.stat.vHealth.val
	    cfg2[$"val_mn"] = M.FF.stat.vHealth.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.vHealth.val_mx
	    cfg2[$"type"] = M.FF.stat.vHealth.type
	    cfg2[$"rate"] = M.FF.stat.vHealth.rate
	    cfg2[$"rate_type"] = M.FF.stat.vHealth.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.vHealth.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Mana CFG
	    cfg[$"man_cfg"] = {}
	    var cfg2 = cfg[$"man_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.mana.mod_varr
	    cfg2[$"str"] = M.FF.stat.mana.str
	    cfg2[$"val"] = M.FF.stat.mana.val
	    cfg2[$"val_mn"] = M.FF.stat.mana.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.mana.val_mx
	    cfg2[$"type"] = M.FF.stat.mana.type
	    cfg2[$"rate"] = M.FF.stat.mana.rate
	    cfg2[$"rate_type"] = M.FF.stat.mana.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.mana.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Stamina CFG
	    cfg[$"sta_cfg"] = {}
	    var cfg2 = cfg[$"sta_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.stamina.mod_varr
	    cfg2[$"str"] = M.FF.stat.stamina.str
	    cfg2[$"val"] = M.FF.stat.stamina.val
	    cfg2[$"val_mn"] = M.FF.stat.stamina.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.stamina.val_mx
	    cfg2[$"type"] = M.FF.stat.stamina.type
	    cfg2[$"rate"] = M.FF.stat.stamina.rate
	    cfg2[$"rate_type"] = M.FF.stat.stamina.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.stamina.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Hunger CFG
	    cfg[$"hun_cfg"] = {}
	    var cfg2 = cfg[$"hun_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.hunger.mod_varr
	    cfg2[$"str"] = M.FF.stat.hunger.str
	    cfg2[$"val"] = M.FF.stat.hunger.val
	    cfg2[$"val_mn"] = M.FF.stat.hunger.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.hunger.val_mx
	    cfg2[$"type"] = M.FF.stat.hunger.type
	    cfg2[$"rate"] = M.FF.stat.hunger.rate
	    cfg2[$"rate_type"] = M.FF.stat.hunger.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.hunger.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Thirst CFG
	    cfg[$"thi_cfg"] = {}
	    var cfg2 = cfg[$"thi_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.thirst.mod_varr
	    cfg2[$"str"] = M.FF.stat.thirst.str
	    cfg2[$"val"] = M.FF.stat.thirst.val
	    cfg2[$"val_mn"] = M.FF.stat.thirst.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.thirst.val_mx
	    cfg2[$"type"] = M.FF.stat.thirst.type
	    cfg2[$"rate"] = M.FF.stat.thirst.rate
	    cfg2[$"rate_type"] = M.FF.stat.thirst.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.thirst.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Sleep CFG
	    cfg[$"sle_cfg"] = {}
	    var cfg2 = cfg[$"sle_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.sleep.mod_varr
	    cfg2[$"str"] = M.FF.stat.sleep.str
	    cfg2[$"val"] = M.FF.stat.sleep.val
	    cfg2[$"val_mn"] = M.FF.stat.sleep.val_mn
	    cfg2[$"val_mx"] = M.FF.stat.sleep.val_mx
	    cfg2[$"type"] = M.FF.stat.sleep.type
	    cfg2[$"rate"] = M.FF.stat.sleep.rate
	    cfg2[$"rate_type"] = M.FF.stat.sleep.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.sleep.val_mx)
	    cfg2[$"pct"] = pct(cfg2[$"val"],cfg2[$"val_mn"],cfg2[$"val_mx"])
		
	    // Speed CFG
	    cfg[$"spe_cfg"] = {}
	    var cfg2 = cfg[$"spe_cfg"]
	    cfg2[$"mod_varr"] = M.FF.stat.vSpeed.mod_varr
	    cfg2[$"str"] = M.FF.stat.vSpeed.str
	    cfg2[$"val"] = M.FF.stat.vSpeed.val
	    cfg2[$"type"] = M.FF.stat.vSpeed.type
	    cfg2[$"rate_type"] = M.FF.stat.vSpeed.rate_type
		
	    init_stat(p,cfg2,M.FF.stat.vSpeed.val)
	    cfg2[$"pct"] = 1
		
	    // PCT Totals
	    cfg[$"need_pct"] = round2(((cfg[$"hun_cfg"][$"pct"] + cfg[$"thi_cfg"][$"pct"]
	                        + cfg[$"sle_cfg"][$"pct"])/3)*100,2)/100
	    cfg[$"condition_pct"] = round2(((cfg[$"hea_cfg"][$"pct"] + cfg[$"man_cfg"][$"pct"]
	                        + cfg[$"sta_cfg"][$"pct"])/3)*100,2)/100
		
	#endregion
	
	return noone
	
}

function init_stat(p, cfg2, stat_dlt) {
	
	// Params
	
	for(var iy = 0; iy < array_height_2d(cfg2[$"mod_varr"]); iy++) {
		
	    var mo = cfg2[$"mod_varr"][iy][0]
	    var va = cfg2[$"mod_varr"][iy][1] 
		
	    var keys = variable_struct_get_names(p[$"att_cfg"])
	    for(var iz = 0; iz < array_length(keys); iz++) {
	        var ky = keys[iz]
			
	        if(!is_undefined(p[$"att_cfg"][$ky][$"uid"])
	            and p[$"att_cfg"][$ky][$"uid"] == mo.uid) {
				
	            var dlt = round2(stat_dlt * ((p[$"att_cfg"][$ky][$"val"]-1) * va),1)
				
	            if(cfg2[$"type"] == FFv.pos) { // Positive Value Type Mod
					
	                cfg2[$"val_mx"] += dlt
	                cfg2[$"val"] = clamp(cfg2[$"val"]+dlt,cfg2[$"val_mn"],cfg2[$"val_mx"])
					
	            } else if(cfg2[$"type"] == FFv.neu) { // Neutral Value Type Mod
					
	                cfg2[$"val"] += dlt
					
	            } else if(cfg2[$"type"] == FFv.neg) { // Negative Value Type Mod
					
	                cfg2[$"val_mx"] += dlt
	                cfg2[$"val"] = clamp(cfg2[$"val"]-dlt,cfg2[$"val_mn"],cfg2[$"val_mx"])
					
	            }
				
	        }
			
			
	    }
		
	}
	
}

function get_stat_mods(p, cfg) {
	
	// Params
	
	var res_val = 0
	for(var iy = 0; iy < array_height_2d(cfg[$"mod_varr"]); iy++) {
		
	    var base_attribute = cfg[$"mod_varr"][iy][0]
	    var weight = cfg[$"mod_varr"][iy][1] 
		
	    var keys = variable_struct_get_names(p[$"att_cfg"])
	    for(var iz = 0; iz < array_length(keys); iz++) {
	        var ky = keys[iz]
			
	        if(!is_undefined(p[$"att_cfg"][$ky][$"uid"])
	            and p[$"att_cfg"][$ky][$"uid"] == base_attribute.uid)
	            res_val += p[$"att_cfg"][$ky][$"val"]*weight
			
			
	    }
		
	}
	
	return res_val
	
}

function get_limit(val, pol) {
	
	// Params
	// Polarity
	
	if(pol == FFv.pos) {
		
	    if(val > M.FF.limit.pos.most) return M.FF.limit.pos.most
	    else if(val > M.FF.limit.pos.highest) return M.FF.limit.pos.highest
	    else if(val > M.FF.limit.pos.higher) return M.FF.limit.pos.higher
	    else if(val > M.FF.limit.pos.high) return M.FF.limit.pos.high
	    else if(val > M.FF.limit.pos.medium_high) return M.FF.limit.pos.medium_high
	    else if(val > M.FF.limit.pos.medium) return M.FF.limit.pos.medium
	    else if(val > M.FF.limit.pos.medium_low) return M.FF.limit.pos.medium_low
	    else if(val > M.FF.limit.pos.low) return M.FF.limit.pos.low
	    else if(val > M.FF.limit.pos.lower) return M.FF.limit.pos.lower
	    else if(val > M.FF.limit.pos.lowest) return M.FF.limit.pos.lowest
	    else return M.FF.limit.pos.least
		
	} else if(pol == FFv.neg) {
		
	    if(val > M.FF.limit.neg.most) return M.FF.limit.neg.most
	    else if(val > M.FF.limit.neg.highest) return M.FF.limit.neg.highest
	    else if(val > M.FF.limit.neg.higher) return M.FF.limit.neg.higher
	    else if(val > M.FF.limit.neg.high) return M.FF.limit.neg.high
	    else if(val > M.FF.limit.neg.medium_high) return M.FF.limit.neg.medium_high
	    else if(val > M.FF.limit.neg.medium) return M.FF.limit.neg.medium
	    else if(val > M.FF.limit.neg.medium_low) return M.FF.limit.neg.medium_low
	    else if(val > M.FF.limit.neg.low) return M.FF.limit.neg.low
	    else if(val > M.FF.limit.neg.lower) return M.FF.limit.neg.lower
	    else if(val > M.FF.limit.neg.lowest) return M.FF.limit.neg.lowest
	    else return M.FF.limit.neg.least
		
	}
	
}

function draw_player_at(p, xx, yy, scl) {
	draw_set_alpha(1)
	
	// Draw Body
	draw_set_color(p[$"col_skin"].rgb)
	draw_circle(xx,yy,p[$"rsz"]*scl,false)
	
	// Draw Underwear (outline)
	draw_set_color(p[$"col_und"].rgb)
	draw_circle(xx,yy,p[$"rsz"]*scl,true)
	draw_circle(xx,yy,(p[$"rsz"]+1)*scl,true)
	draw_circle(xx,yy,(p[$"rsz"]+2)*scl,true)
	draw_circle(xx,yy,(p[$"rsz"]+3)*scl,true)
	draw_circle(xx,yy,(p[$"rsz"]+4)*scl,true)
	
	// Draw Hair
	var xy = []
	if(p[$"gender"] == FFv.male) {
		
	    xy[0] = xx-((p[$"rsz"]*scl)*.25)
	    xy[1] = yy-((p[$"rsz"]*scl)*1.34)
	    xy[2] = xx+((p[$"rsz"]*scl)*.25)
		
	} else {
		
	    xy[0] = xx-(p[$"rsz"]*scl)
	    xy[1] = yy-((p[$"rsz"]*scl)*1.05)
	    xy[2] = xx+(p[$"rsz"]*scl)
		
	}
	xy[3] = yy-((p[$"rsz"]*scl)*.6)
	
	var w = xy[3]-xy[1]
	var l = xy[2]-xy[0]
	draw_set_color(p[$"col_hair"].rgb)
	draw_rectangle(xy[0],xy[1],xy[2],xy[3],false)
	if(p[$"gender"] == FFv.female) {
    
	    draw_rectangle(xy[0]-(w/2),xy[1],xy[0]+(w/2),xy[1]+l+w,false)
	    draw_rectangle(xy[2]+(w/2),xy[1],xy[2]-(w/2),xy[1]+l+w,false)
    
	}
	
	// Draw Eyes
	draw_set_color(p[$"col_eye"].rgb)
	draw_circle(xx-((p[$"rsz"]*scl)/4),yy-((p[$"rsz"]*scl)/4),(p[$"rsz"]*scl)/4,false)
	draw_circle(xx+((p[$"rsz"]*scl)/4),yy-((p[$"rsz"]*scl)/4),(p[$"rsz"]*scl)/4,false)
	
	// Draw Mouth
	draw_set_color(p[$"col_eye"].rgb)
	draw_line_width(xx-((p[$"rsz"]*scl)/2),yy+((p[$"rsz"]*scl)/2),
	    xx+((p[$"rsz"]*scl)/2),yy+((p[$"rsz"]*scl)/2),5)
	
}
