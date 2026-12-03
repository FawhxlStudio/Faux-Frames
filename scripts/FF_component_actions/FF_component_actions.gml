function button_action() {
	
	// Params
	var cmp = argument0
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.resume: {
			
	        // Ensure settings are closed; close console and close main menu
	        if(!is_tab_group_active(M.FF.UID.tg_stg)) {
				
	            var mm = M.FF.frame.map_list[|get_frame(M.FF.UID.main_menu)]
	            mm[$"active"] = false
	            M.FF.runtime_console[$"active"] = false
	            M.FF.main.game.state = M.FF.main.game.state_prv
				
	            for(var i = 0; i < ds_list_size(M.FF.frame.hold_list); i++) {
					
	                var e = M.FF.frame.hold_list[|i]
	                e[$"active"] = true
	                M.FF.frame.focus = get_frame(e[$"uid"])
					
	            }
				
	            ds_list_clear(M.FF.frame.hold_list)
				
	            M.FF.frame.draw_break = true
				
	        }
			
	        break
			
	    }
		
	    case FF_action.new_game: {
			
	        // Ensure settings are closed; close console and close main menu
	        if(!is_tab_group_active(M.FF.UID.tg_stg)) {
				
	            var mm = M.FF.frame.map_list[|get_frame(M.FF.UID.main_menu)]
	            mm[$"active"] = false
	            M.FF.runtime_console[$"active"] = false
				
	            // Set Game State to Play
	            M.FF.main.game.state = FF_game.char_create
				
	            #region Init Game
					
	                #region Init Players
						
	                    // Ensure M.FF.player.map_list is Empty
	                    if(!ds_list_empty(M.FF.player.map_list)) {
							
							
	                        ds_list_clear(M.FF.player.map_list)
	                        M.FF.player.focus = noone
							
	                    }
						
	                    #region Single Player
							
	                        // Init Player
	                        M.FF.player.map_list[|0] = {}
	                        init_char(0)
	                        // Create Player
	                        var gfi = prompt_player_creation(M.FF.margin.RW2,M.FF.margin.RH2,
	                            [fa_middle,fa_center],0)
							
	                    #endregion
						
	                #endregion
					
	                #region Init Entities
						
	                    // Ensure M.FF.entity.map_list is Empty
	                    if(!ds_list_empty(M.FF.entity.map_list)) {
							
							
	                        ds_list_clear(M.FF.entity.map_list)
	                        M.FF.entity.focus = noone
							
	                    }
						
	                    M.FF.entity.map_list[|0] = {}
	                    var e = M.FF.entity.map_list[|0]
						
	                    e[$"xx"] = M.FF.margin.RW4
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.food
						
	                    M.FF.entity.map_list[|1] = {}
	                    var e = M.FF.entity.map_list[|1]
						
	                    e[$"xx"] = M.FF.margin.RW2
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.water
						
	                    M.FF.entity.map_list[|2] = {}
	                    var e = M.FF.entity.map_list[|2]
						
	                    e[$"xx"] = M.FF.runtime_width-M.FF.margin.RW4
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.lava
						
	                    M.FF.entity.map_list[|3] = {}
	                    var e = M.FF.entity.map_list[|3]
						
	                    e[$"xx"] = M.FF.runtime_width-M.FF.margin.RW4
	                    e[$"yy"] = M.FF.margin.RH4
	                    e[$"rsz"] = 100
	                    e[$"type"] = FFv.bed
						
	                #endregion
					
	            #endregion
				
	        }
			
	        break
			
	    }
		
	    case FF_action.save: {
			
	        break
			
	    }
		
	    case FF_action.load: {
			
	        break
			
	    }
		
	    case FF_action.settings: {
			
	        if(!is_tab_group_active(M.FF.UID.tg_stg)) {
				
	            // Open Video frame since it is our first tab
	            var gfi = get_frame(M.FF.UID.stg_video)
	            gfi = set_top_frame(gfi)
	            var e = M.FF.frame.map_list[|gfi]
				
	            // Re Centerish Position
	            e[$"w"] = M.FF.runtime_width*.75
	            e[$"h"] = M.FF.runtime_height*.75
	            e[$"xy"][0] = M.FF.runtime_width*.125
	            e[$"xy"][1] = M.FF.runtime_height*.125
				
	            // Make active and set focus
	            e[$"active"] = true
	            if(e[$"focus"]) M.FF.frame.focus = gfi
				
	            M.FF.runtime_frame_delay = 1
				
	        }
			
	        break
			
	    }
		
	    case FF_action.ex: {
			
	        game_end()
			
	        break
			
	    }
		
	    case FF_action.gfx_apply: {
			
	        #region Resolution Update
				
	            M.FF.runtime_width = M.FF.runtime_width_next
	            M.FF.runtime_height = M.FF.runtime_height_next
	            M.FF.margin.RW2 = round(M.FF.runtime_width/2)
	            M.FF.margin.RW4 = round(M.FF.runtime_width/4)
	            M.FF.margin.RW8 = round(M.FF.runtime_width/8)
	            M.FF.margin.RW16 = round(M.FF.runtime_width/16)
	            M.FF.margin.RH2 = round(M.FF.runtime_height/2)
	            M.FF.margin.RH4 = round(M.FF.runtime_height/4)
	            M.FF.margin.RH8 = round(M.FF.runtime_height/8)
	            M.FF.margin.RH16 = round(M.FF.runtime_height/16)
				
	        #endregion
			
	        // AA + VSync Update
	        display_reset(M.FF.runtime_anti_alias,M.FF.runtime_vertical_sync)
			
	        break
			
	    }
		
	    case FF_action.char_done: {
			
	        #region Single Player
				
	            init_log(0)
	            init_inv(0)
	            fini_char(0)
				
	            // Close Creation Window
	            var gfi = get_frame(M.FF.UID.char_basic)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.FF.UID.char_appear)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.FF.UID.char_att)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var e = M.FF.frame.map_list[|get_frame(M.FF.command.inv.str + " : Player 0")]
	            e[$"cmpnt_cfg"][$"varr"][1][0][$"ref"] = M.FF.player.map_list[|0]
				
	            M.FF.frame.focus = noone
	            M.FF.frame.menu_override = false
	            M.FF.frame.component_focus = noone
				
	            // Finally (To update the global tab_group_active variable which is a map of arrays)
	            update_tabs()
				
	            M.FF.player.focus = noone
				
	            // Set Game State to True (Playing)
	            M.FF.main.game.state = FF_game.play
				
	            init_player_hud_stats(0)
				
	        #endregion
			
	        M.FF.frame.draw_break = true
			
	        break
			
	    }
		
	    case FF_action.char_cancel: {
			
	        var mm = M.FF.frame.map_list[|get_frame(M.FF.UID.main_menu)]
	        mm[$"active"] = true
	        M.FF.runtime_console[$"active"] = false
			
	        // Set Game State to NN (Main Menu/Not Paused)
	        M.FF.main.game.state = FF_game.none
			
	        #region Init Game
				
	            // Close Creation Window
	            var gfi = get_frame(M.FF.UID.char_basic)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.FF.UID.char_appear)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.FF.UID.char_att)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            M.FF.frame.focus = noone
	            M.FF.frame.menu_override = false
	            M.FF.frame.component_focus = noone
				
	            // Finally (To update the global tab_group_active variable which is a map of arrays)
	            update_tabs()
				
	            M.FF.player.focus = noone
				
	            // Ensure M.FF.player.map_list is Empty
	            if(!ds_list_empty(M.FF.player.map_list)) {
					
					
	                ds_list_clear(M.FF.player.map_list)
	                M.FF.player.focus = noone
					
	            }
				
	            // Ensure M.FF.entity.map_list is Empty
	            if(!ds_list_empty(M.FF.entity.map_list)) {
					
					
	                ds_list_clear(M.FF.entity.map_list)
	                M.FF.entity.focus = noone
					
	            }
				
	        #endregion
			
	        M.FF.frame.draw_break = true
			
	        break
			
	    }
		
	    case FF_action.journal_add: {
			
	        // If parent set..
	        if(!is_undefined(cmp[$"parent"]) or cmp[$"parent"] != noone) {
				
	            var l = cmp[$"parent"][$"cmp_list"]
	            var btn = entry_button_create([],cmp[$"bgc"],cmp[$"bga"],cmp[$"fgc"],cmp[$"fga"],"Entry "+string(cmp[$"i"]),FF_action.journal_entry,true)
	            btn[$"w_pct"] = 1
	            btn[$"h_pct"] = .1
	            btn[$"hvalign"] = [fa_left,fa_center]
	            btn[$"parent"] = cmp[$"parent"]
	            btn[$"ref"] = {}
	            var ref = btn[$"ref"]
	            ref[$"uid"] = "Entry "+string(cmp[$"i"])
	            ref[$"map_xy"] = noone
	            ref[$"color"] = cloth_color_arr()[0]
	            ref[$"str_arr"] = noone
	            ds_list_add(l,btn)
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	cmp[$"i"] += 1
	
	return noone
	
}

function bind_button_action() {
	
	var cmp = argument0
	
	M.FF.frame.menu_override = true
	M.FF.frame.component_focus = cmp
	
	return noone
	
}

function color_picker_action() {
	
	// Args
	var cmp = argument0
	var opt = cmp[$"opt_cfg"]
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.col_hair: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"col_hair"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
	        break
			
	    }
		
	    case FF_action.col_eye: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"col_eye"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
			
	        break
			
	    }
		
	    case FF_action.col_skin: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"col_skin"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
			
	        break
			
	    }
		
	    case FF_action.col_und: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"col_und"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function cmp_list_action() {
	
	var action = argument0
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function container_action() { // ISSUE HERE
	
	// Params
	var cmp = argument0
	
	// Action Logic
	/*
	switch(cmp[$"action"]) {
		
	    #region Journal Container
			
	        case FF_action.journal_entry: {
                
	            #region Component Gets
					
	                var varr = cmp[$"cmpnt_cfg"][$"varr"]
	                var title_inpf = varr[0][0]
	                var pin_btn = varr[1][0]        // TODO : Need Map
	                var color_pick = varr[1][1]     
	                var note_multf = varr[3][0]     // TODO : Need Multiline
					
	            #endregion
				
	            if(cmp[$"ref"] != noone) {
					
	                title_inpf[$"active"] = true
	                pin_btn[$"active"] = true
	                color_pick[$"active"] = true
	                note_multf[$"active"] = true
					
	                if(cmp[$"load"]) {
						
	                    title_inpf[$"inp_cfg"][$"str"] = cmp[$"ref"][$"uid"]
	                    // TODO Pin
	                    goto_color(color_pick,cmp[$"ref"][$"color"])
	                    // TODO Notes
	                    cmp[$"load"] = false
						
	                } else {
						
	                    cmp[$"ref"][$"uid"] = title_inpf[$"inp_cfg"][$"str"]
	                    // TODO Pin
	                    cmp[$"ref"][$"color"] = cloth_color_arr()[color_pick[$"opt_cfg"][$"val"]]
	                    // TODO Notes
						
	                }
					
	            } else {
					
	                title_inpf[$"inp_cfg"][$"str"] = ""
	                // TODO Pin
	                goto_color(color_pick,cloth_color_arr()[0])
	                // TODO Notes
	                cmp[$"load"] = false
					
	                title_inpf[$"active"] = false
	                pin_btn[$"active"] = false
	                color_pick[$"active"] = false
	                note_multf[$"active"] = false
					
	            }
				
	            break
				
	        }
			
	    #endregion
		
	    default: break
		
	}
	*/
	
	// Return
	return noone
	
}

function dropwdown_action() {
	
	#region Params&CFG
		
	    var cmp = argument0
	    var opt = cmp[$"opt_cfg"]
	    var menu = cmp[$"menu_cfg"]
	    var cell = cmp[$"cell_cfg"]
		
	#endregion
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.rwh: {
			
	        M.FF.runtime_width_next = opt[$"arr"][opt[$"val"]].w
	        M.FF.runtime_height_next = opt[$"arr"][opt[$"val"]].h
			
	        break
			
	    }
		
	    case FF_action.aa: {
			
	        M.FF.runtime_anti_alias = opt[$"arr"][opt[$"val"]].val
	        break
			
	    }
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function entry_button_action() {
	
	var cmp = argument0
	
	switch(cmp[$"action"]) {
		
	    case FF_action.journal_entry: {
			
	        // If ref set..
	        if(!is_undefined(cmp[$"ref"]) or cmp[$"ref"] != noone) {
				
	            var ref = cmp[$"ref"]
	            var varr = cmp[$"parent"][$"parent"][$"cmpnt_cfg"][$"varr"]
	            var contain = varr[1][2]
				
	            if(ref != contain[$"ref"]) {
					
	                contain[$"ref"] = ref
	                contain[$"load"] = true
					
	            } else contain[$"ref"] = noone
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	return noone
	
}

function horiz_space_action() {
	
	var action = argument0
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function input_field_action() {
	
	#region Params
		
	    var cmp = argument0
	    var npt = cmp[$"inp_cfg"]
	    var crt = npt[$"carot_cfg"]
		
	#endregion
	
	switch(cmp[$"action"]) {
		
	    case FF_action.set_rw: {
			
	        // Set Width Next
	        if(npt[$"str"] != "" and npt[$"str"] != noone) {
				
	            npt[$"str"] = string(clamp(int64(npt[$"str"]),800,3840))
	            M.FF.runtime_width_next = int64(npt[$"str"])
				
	        }
			
	        break
			
	    }
		
	    case FF_action.set_rh: {
			
	        // Set Height Next
	        if(npt[$"str"] != "" and npt[$"str"] != noone) {
				
	            npt[$"str"] = string(clamp(int64(npt[$"str"]),600,2160))
	            M.FF.runtime_height_next = int64(npt[$"str"])
				
	        }
			
	        break
			
	    }
		
	    case FF_action.char_fname: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"fname"] = npt[$"str"]
				
	        }
			
	        break
			
	    }
		
	    case FF_action.char_lname: {
			
	        if(M.FF.player.focus != noone) {
				
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            p[$"lname"] = npt[$"str"]
				
	        }
			
	        break
			
	    }
		
	    case FF_action.journal_uid: {
			
	        if(!is_undefined(cmp[$"ref"]) and cmp[$"ref"] != noone) {
				
	            cmp[$"ref"][$"uid"] = npt[$"str"]
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	return noone
	
}

function iterator_action() {
	
	// Args
	var cmp = argument0
	var dlt = argument1
	var opt = cmp[$"opt_cfg"]
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.iter_fat:
	    case FF_action.iter_cha:
	    case FF_action.iter_int:
	    case FF_action.iter_dex:
	    case FF_action.iter_str:
	    case FF_action.iter_end: {
			
	        if(M.FF.player.focus != noone) {
				
	            // Init
	            var p = M.FF.player.map_list[|M.FF.player.focus]
	            var stat = p[$"att_cfg"]
				
	            if(dlt == 1) { // Up Iter
					
	                if(stat[$"used"] == stat[$"total"]) // Cancel
	                    return noone
	                else {
						
	                    stat[$"used"] += 1
	                    stat[$"free"] -= 1
	                    opt[$"val"] += 1
						
	                }
					
	            } else { // Down Iter
					
	                if(stat[$"free"] == stat[$"total"]) // Cancel
	                    return noone
	                else {
						
	                    stat[$"used"] -= 1
	                    stat[$"free"] += 1
	                    opt[$"val"] -= 1
						
	                }
					
	            }
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function label_action() {
	
	var action = argument0
	
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function multi_field_action() {
	
	var cmp = argument0
	
	switch(cmp[$"action"]) {
		
	    default: break
		
	}
	
	return noone
	
}

function picker_action() {
	
	// Args
	var action = argument0
	
	// Logic
	switch(action) {
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function preview_action() {
	
	var action = argument0
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function slider_action() {
	
	// Args
	var cmp = argument0
	
	// Logic
	switch(cmp[$"action"]) {
		
	    #region Main Data Sliders
			
	        case FF_action.vol_master: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.FF.main.vol_master.str
	            cmp[$"val_mn"] = M.FF.main.vol_master.val_mn
	            cmp[$"val_mx"] = M.FF.main.vol_master.val_mx
	            cmp[$"sym"] = M.FF.main.vol_master.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.FF.main.vol_master.val_mn,M.FF.main.vol_master.val_mx)
				
	            // Apply
	            M.FF.main.vol_master.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_sfx: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.FF.main.vol_sfx.str
	            cmp[$"val_mn"] = M.FF.main.vol_sfx.val_mn
	            cmp[$"val_mx"] = M.FF.main.vol_sfx.val_mx
	            cmp[$"sym"] = M.FF.main.vol_sfx.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.FF.main.vol_sfx.val_mn,M.FF.main.vol_sfx.val_mx)
				
	            // Apply
	            M.FF.main.vol_sfx.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_music: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.FF.main.vol_music.str
	            cmp[$"val_mn"] = M.FF.main.vol_music.val_mn
	            cmp[$"val_mx"] = M.FF.main.vol_music.val_mx
	            cmp[$"sym"] = M.FF.main.vol_music.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.FF.main.vol_music.val_mn,M.FF.main.vol_music.val_mx)
				
	            // Apply
	            M.FF.main.vol_music.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_voice: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.FF.main.vol_voice.str
	            cmp[$"val_mn"] = M.FF.main.vol_voice.val_mn
	            cmp[$"val_mx"] = M.FF.main.vol_voice.val_mx
	            cmp[$"sym"] = M.FF.main.vol_voice.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.FF.main.vol_voice.val_mn,M.FF.main.vol_voice.val_mx)
				
	            // Apply
	            M.FF.main.vol_voice.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.difficulty_scale: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.FF.main.difficulty_scale.str
	            cmp[$"val_mn"] = M.FF.main.difficulty_scale.val_mn
	            cmp[$"val_mx"] = M.FF.main.difficulty_scale.val_mx
	            cmp[$"sym"] = M.FF.main.difficulty_scale.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.FF.main.difficulty_scale.val_mn,M.FF.main.difficulty_scale.val_mx)
				
	            // Apply
	            M.FF.main.difficulty_scale.val = cmp[$"val"]
				
	            break
				
	        }
			
	    #endregion
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function slot_grid_action() {
	
	var action = argument0
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function toggle_action() {
	
	// Arg
	var cmp = argument0
	
	// Init
	var action = cmp[$"action"]
	
	// Do Logic
	if(action != noone) {
		
	    switch(action[0][0]) {
			
	        #region Complex
				
	            #region Toggle Input Fields
					
	                case FF_action.tog_inpf: {
						
	                    for(var i = 1; i < array_length_1d(action); i++) {
							
	                        if(action[0][i] == FF_action.none) action[i][$"active"] = cmp[$"state"]         // Toggle Non-Inverse
	                        else if(action[0][i] == FF_action.inv) action[i][$"active"] = !cmp[$"state"]  // Toggle Inverse
	                        else if(action[0][i] == FF_action.win) {                                      // Toggle Display Mode Picker
								
	                            if(action[i][$"cmpnt_type"] == FF_component.pckr) {
									
	                                action[i][$"opt_cfg"][$"val"] = 0                                       // Set to windowed mode
	                                action[i][$"active"] = !cmp[$"state"]                           // Inverse Active of State
									
	                            } else action[i][$"active"] = !cmp[$"state"]
								
	                        }
							
						}
						
	                    break
						
	                }
					
	            #endregion
				
	            #region Toggle Toggles
					
	                case FF_action.tog_tog: {
						
	                    for(var i = 1; i < array_length_1d(action); i++) {
							
	                        if(action[0][i] == FF_action.none) action[i][$"state"] = true                      // Toggle Non-Inverse
	                        else if(action[0][i] == FF_action.inv) action[i][$"state"] = false                // Toggle Inverse
	                        else if(action[0][i] == FF_action.char_male and M.FF.player.focus != noone) {                 // Gender Toggle Male
								
	                            cmp[$"state"] = true
	                            M.FF.player.map_list[|M.FF.player.focus][$"gender"] = FFv.male
								
	                        } else if(action[0][i] == FF_action.char_female and M.FF.player.focus != noone) {             // Gender Toggle Female
								
	                            cmp[$"state"] = true
	                            M.FF.player.map_list[|M.FF.player.focus][$"gender"] = FFv.female
								
	                        }
							
	                    }
						
	                    break
						
	                }
					
	            #endregion
				
	        #endregion
			
	        #region Non-Complex
				
	            case FF_action.none: {
					
	                switch(action[1]) {
						
	                    case FF_action.vsync: {
							
	                        M.FF.runtime_vertical_sync = cmp[$"state"]
	                        break
							
	                    }
						
	                    case FF_action.tog_crouch: {
							
	                        M.FF.command.crouch.toggle = cmp[$"state"]
	                        break
							
	                    }
						
	                    case FF_action.tog_sprint: {
							
	                        M.FF.command.sprint.toggle = cmp[$"state"]
	                        break
							
	                    }
						
	                    case FF_action.char_gender: {
							
	                        if(M.FF.player.focus != noone) {
								
	                            var p = M.FF.player.map_list[|M.FF.player.focus]
	                            p[$"gender"] = npt[$"str"]
								
	                        }
							
	                        break
							
	                    }
						
	                }
					
	                break
					
	            }
				
	        #endregion
			
	        default: break
			
	    }
		
	}
	
	return noone
	
}

function vert_bar_action() {
	
	// Params
	var action = argument0
	
	// Logic
	switch(action) {
		
	    default: break
		
	}
	
	return noone
	
}

function vert_space_action() {
	
	// Params
	var action = argument0
	
	// Logic
	switch(action) {
    
	    default: break
    
	}
	
	return noone
	
}