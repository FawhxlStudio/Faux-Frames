function ET_button_action(cmp) {
	
	// Params
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.resume: {
			
	        // Ensure settings are closed; close console and close main menu
	        if(!is_tab_group_active(M.ET.UID.tg_stg)) {
				
	            var mm = M.FF.frame.map_list[|get_frame(M.ET.UID.main_menu)]
	            mm[$"active"] = false
	            M.ET.runtime_console[$"active"] = false
	            M.ET.main.game.state = M.ET.main.game.state_prv
				
	            for(var i = 0; i < array_length(M.FF.frame.hold_list); i++) {
					
	                var e = M.FF.frame.hold_list[i]
	                e[$"active"] = true
	                M.FF.frame.focus = get_frame(e[$"uid"])
					
	            }
				
	            M.FF.frame.hold_list = []
				
	            M.FF.frame.draw_break = true
				
	        }
			
	        break
			
	    }
		
	    case FF_action.new_game: {
			
	        // Ensure settings are closed; close console and close main menu
	        if(!is_tab_group_active(M.ET.UID.tg_stg)) {
				
	            var mm = M.FF.frame.map_list[|get_frame(M.ET.UID.main_menu)]
	            mm[$"active"] = false
	            M.ET.runtime_console[$"active"] = false
				
	            // Set Game State to Play
	            M.ET.main.game.state = FF_game.char_create
				
	            #region Init Game
					
	                #region Init Players
						
	                    // Ensure M.ET.player.map_list is Empty
	                    if((array_length(M.ET.player.map_list) > 0)) {
							
							
	                        M.ET.player.map_list = []
	                        M.ET.player.focus = noone
							
	                    }
						
	                    #region Single Player
							
	                        // Init Player
	                        M.ET.player.map_list[0] = {}
	                        init_char(0)
	                        // Create Player
	                        var gfi = prompt_player_creation(M.FF.margin.RW2,M.FF.margin.RH2,
	                            [fa_middle,fa_center],0)
							
	                    #endregion
						
	                #endregion
					
	                #region Init Entities
						
	                    // Ensure M.ET.entity.map_list is Empty
	                    if((array_length(M.ET.entity.map_list) > 0)) {
							
							
	                        M.ET.entity.map_list = []
	                        M.ET.entity.focus = noone
							
	                    }
						
	                    M.ET.entity.map_list[0] = {}
	                    var e = M.ET.entity.map_list[0]
						
	                    e[$"xx"] = M.FF.margin.RW4
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.food
						
	                    M.ET.entity.map_list[1] = {}
	                    var e = M.ET.entity.map_list[1]
						
	                    e[$"xx"] = M.FF.margin.RW2
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.water
						
	                    M.ET.entity.map_list[2] = {}
	                    var e = M.ET.entity.map_list[2]
						
	                    e[$"xx"] = M.FF.runtime_width-M.FF.margin.RW4
	                    e[$"yy"] = M.FF.runtime_height-M.FF.margin.RH4
	                    e[$"rsz"] = 50
	                    e[$"type"] = FFv.lava
						
	                    M.ET.entity.map_list[3] = {}
	                    var e = M.ET.entity.map_list[3]
						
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
			
	        if(!is_tab_group_active(M.ET.UID.tg_stg)) {
				
	            // Open Video frame since it is our first tab
	            var gfi = get_frame(M.ET.UID.stg_video)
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
	            var gfi = get_frame(M.ET.UID.char_basic)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.ET.UID.char_appear)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.ET.UID.char_att)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var e = M.FF.frame.map_list[|get_frame(M.ET.command.inv.str + " : Player 0")]
	            e[$"cmpnt_cfg"][$"varr"][1][0][$"ref"] = M.ET.player.map_list[0]
				
	            M.FF.frame.focus = noone
	            M.FF.frame.menu_override = false
	            M.FF.frame.component_focus = noone
				
	            // Finally (To update the global tab_group_active variable which is a map of arrays)
	            update_tabs()
				
	            M.ET.player.focus = noone
				
	            // Set Game State to True (Playing)
	            M.ET.main.game.state = FF_game.play
				
	            init_player_hud_stats(0)
				
	        #endregion
			
	        M.FF.frame.draw_break = true
			
	        break
			
	    }
		
	    case FF_action.char_cancel: {
			
	        var mm = M.FF.frame.map_list[|get_frame(M.ET.UID.main_menu)]
	        mm[$"active"] = true
	        M.ET.runtime_console[$"active"] = false
			
	        // Set Game State to NN (Main Menu/Not Paused)
	        M.ET.main.game.state = FF_game.none
			
	        #region Init Game
				
	            // Close Creation Window
	            var gfi = get_frame(M.ET.UID.char_basic)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.ET.UID.char_appear)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            var gfi = get_frame(M.ET.UID.char_att)
	            var e = M.FF.frame.map_list[|gfi]
	            e[$"active"] = false
	            ds_list_delete(M.FF.frame.map_list,gfi)
				
	            M.FF.frame.focus = noone
	            M.FF.frame.menu_override = false
	            M.FF.frame.component_focus = noone
				
	            // Finally (To update the global tab_group_active variable which is a map of arrays)
	            update_tabs()
				
	            M.ET.player.focus = noone
				
	            // Ensure M.ET.player.map_list is Empty
	            if((array_length(M.ET.player.map_list) > 0)) {
					
					
	                M.ET.player.map_list = []
	                M.ET.player.focus = noone
					
	            }
				
	            // Ensure M.ET.entity.map_list is Empty
	            if((array_length(M.ET.entity.map_list) > 0)) {
					
					
	                M.ET.entity.map_list = []
	                M.ET.entity.focus = noone
					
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
            btn.on_update = ET_journal_entry_update
            btn.on_delete = delete_entry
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


	return noone
	
}

function ET_color_picker_action(cmp) {
	
	// Args
	var opt = cmp[$"opt_cfg"]
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.col_hair: {
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
	            p[$"col_hair"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
	        break
			
	    }
		
	    case FF_action.col_eye: {
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
	            p[$"col_eye"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
			
	        break
			
	    }
		
	    case FF_action.col_skin: {
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
	            p[$"col_skin"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
			
	        break
			
	    }
		
	    case FF_action.col_und: {
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
	            p[$"col_und"] = opt[$"arr"][opt[$"val"]]
				
	        }
			
	        break
			
	    }
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function ET_container_action(cmp) { // ISSUE HERE
	
	// Params
	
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

function ET_dropwdown_action(cmp) {
	
	#region Params&CFG
		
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

function ET_entry_button_action(cmp) {
	
	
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

function ET_input_field_action(cmp) {
	
	#region Params
		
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
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
	            p[$"fname"] = npt[$"str"]
				
	        }
			
	        break
			
	    }
		
	    case FF_action.char_lname: {
			
	        if(M.ET.player.focus != noone) {
				
	            var p = M.ET.player.map_list[M.ET.player.focus]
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

function ET_iterator_action(cmp, dlt) {
	
	// Args
	var opt = cmp[$"opt_cfg"]
	
	// Logic
	switch(cmp[$"action"]) {
		
	    case FF_action.iter_fat:
	    case FF_action.iter_cha:
	    case FF_action.iter_int:
	    case FF_action.iter_dex:
	    case FF_action.iter_str:
	    case FF_action.iter_end: {
			
	        if(M.ET.player.focus != noone) {
				
	            // Init
	            var p = M.ET.player.map_list[M.ET.player.focus]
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

function ET_slider_action(cmp) {
	
	// Args
	
	// Logic
	switch(cmp[$"action"]) {
		
	    #region Main Data Sliders
			
	        case FF_action.vol_master: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.ET.main.vol_master.str
	            cmp[$"val_mn"] = M.ET.main.vol_master.val_mn
	            cmp[$"val_mx"] = M.ET.main.vol_master.val_mx
	            cmp[$"sym"] = M.ET.main.vol_master.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.ET.main.vol_master.val_mn,M.ET.main.vol_master.val_mx)
				
	            // Apply
	            M.ET.main.vol_master.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_sfx: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.ET.main.vol_sfx.str
	            cmp[$"val_mn"] = M.ET.main.vol_sfx.val_mn
	            cmp[$"val_mx"] = M.ET.main.vol_sfx.val_mx
	            cmp[$"sym"] = M.ET.main.vol_sfx.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.ET.main.vol_sfx.val_mn,M.ET.main.vol_sfx.val_mx)
				
	            // Apply
	            M.ET.main.vol_sfx.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_music: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.ET.main.vol_music.str
	            cmp[$"val_mn"] = M.ET.main.vol_music.val_mn
	            cmp[$"val_mx"] = M.ET.main.vol_music.val_mx
	            cmp[$"sym"] = M.ET.main.vol_music.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.ET.main.vol_music.val_mn,M.ET.main.vol_music.val_mx)
				
	            // Apply
	            M.ET.main.vol_music.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.vol_voice: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.ET.main.vol_voice.str
	            cmp[$"val_mn"] = M.ET.main.vol_voice.val_mn
	            cmp[$"val_mx"] = M.ET.main.vol_voice.val_mx
	            cmp[$"sym"] = M.ET.main.vol_voice.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.ET.main.vol_voice.val_mn,M.ET.main.vol_voice.val_mx)
				
	            // Apply
	            M.ET.main.vol_voice.val = cmp[$"val"]
				
	            break
				
	        }
			
	        case FF_action.difficulty_scale: {
				
	            // Ensure Slider Paramaters Match Requested
	            cmp[$"str"] = M.ET.main.difficulty_scale.str
	            cmp[$"val_mn"] = M.ET.main.difficulty_scale.val_mn
	            cmp[$"val_mx"] = M.ET.main.difficulty_scale.val_mx
	            cmp[$"sym"] = M.ET.main.difficulty_scale.sym
				
	            // Ensure Clamp
	            cmp[$"val"] = clamp(cmp[$"val"],M.ET.main.difficulty_scale.val_mn,M.ET.main.difficulty_scale.val_mx)
				
	            // Apply
	            M.ET.main.difficulty_scale.val = cmp[$"val"]
				
	            break
				
	        }
			
	    #endregion
		
	    default: break
		
	}
	
	// Return
	return noone
	
}

function ET_toggle_action(cmp) {
	
	// Arg
	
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
	                        else if(action[0][i] == FF_action.char_male and M.ET.player.focus != noone) {                 // Gender Toggle Male
								
	                            cmp[$"state"] = true
	                            M.ET.player.map_list[M.ET.player.focus][$"gender"] = FFv.male
								
	                        } else if(action[0][i] == FF_action.char_female and M.ET.player.focus != noone) {             // Gender Toggle Female
								
	                            cmp[$"state"] = true
	                            M.ET.player.map_list[M.ET.player.focus][$"gender"] = FFv.female
								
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
							
	                        M.ET.command.crouch.toggle = cmp[$"state"]
	                        break
							
	                    }
						
	                    case FF_action.tog_sprint: {
							
	                        M.ET.command.sprint.toggle = cmp[$"state"]
	                        break
							
	                    }
						
	                    case FF_action.char_gender: {
							
	                        if(M.ET.player.focus != noone) {
								
	                            var p = M.ET.player.map_list[M.ET.player.focus]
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

// From Color Picker
function goto_color(cmp, goto) {
	
	// Params
	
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


// Temporary journal-specific hooks; removed during FF-02f.
function ET_journal_entry_update(cmp) {
    if(cmp[$"ref"] != noone) {
                
	                cmp[$"str"] = cmp[$"ref"][$"uid"]
	                // TODO Pin
	                var c = get_color_rgb(cmp[$"ref"][$"color"].rgb)
	                cmp[$"bgc"] = []
	                cmp[$"bgc"][0] = cmp[$"ref"][$"color"].rgb
	                cmp[$"bgc"][1] = cmp[$"ref"][$"color"].rgb
	                cmp[$"bgc"][2] = make_color_rgb(c[0]/2,c[1]/2,c[2]/2)
	                cmp[$"bgc"][3] = make_color_rgb(c[0]/2,c[1]/2,c[2]/2)
	                // TODO Notes
                
	            }
}

function ET_preview_draw(cmp, ref, xx, yy) {
    if(ref[$"type"] != FFv.player) return noone
    var scl = clamp(cmp[$"w"]/(ref[$"rsz"]*3),0,1)
    draw_player_at(ref,xx,yy,scl)
}

function ET_register_ui_actions() {
    var handlers = global.ff.FF.action_handlers
    handlers[$string(FF_component.btn)] = ET_button_action
    handlers[$string(FF_component.col_pckr)] = ET_color_picker_action
    handlers[$string(FF_component.contain)] = ET_container_action
    handlers[$string(FF_component.drop)] = ET_dropwdown_action
    handlers[$string(FF_component.ent_btn)] = ET_entry_button_action
    handlers[$string(FF_component.inpf)] = ET_input_field_action
    handlers[$string(FF_component.iter)] = ET_iterator_action
    handlers[$string(FF_component.sldr)] = ET_slider_action
    handlers[$string(FF_component.togl)] = ET_toggle_action
}
