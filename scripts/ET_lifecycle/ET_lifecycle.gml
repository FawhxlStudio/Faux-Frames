// Everything Template hooks invoked by oFF in the original event sequence.
function ET_begin_step() {
    var FF = global.ff.FF
    var ET = M.ET
    ET.main.scroll_spd = FF.scroll_spd
    if(keyboard_check_pressed(vk_f1)) {
        
        ET.runtime_console[$"active"] = !ET.runtime_console[$"active"]
        if(ET.runtime_console[$"active"]) {
            set_top_frame(get_frame(ET.UID.rt_console))
            FF.frame.focus = get_frame(ET.UID.rt_console)
            keyboard_string = ET.runtime_console[$"con_cfg"][$"inp_cfg"][$"str"]
        } else FF.frame.focus = noone
        
    } else if(ET.main.game.state != FF_game.none and ET.main.game.state != FF_game.pause and keyboard_check_pressed(ET.command.menu.ky)) {
        
        #region Toggle Main Menu n game state
            
            var mm = FF.frame.map_list[|get_frame(ET.UID.main_menu)]
            mm[$"active"] = true
            ET.main.game.state_prv = ET.main.game.state
            ET.main.game.state = FF_game.pause
            
        #endregion
        
        #region Insert resume button into menu
            
            var varr = mm[$"cmpnt_cfg"][$"varr"]
            var first_btn = cmpnt_find_type_first(varr,FF_component.btn)
            if(first_btn != noone) {
                var btn_h = varr[first_btn[0]][first_btn[1]][$"h_pct"]
                
                if(varr[first_btn[0]][first_btn[1]][$"action"] != FF_action.resume) {
                    
                    // Move everything up in the cmpnt array to fit resume button in
                    for(var iy = array_height_2d(varr)-1; iy >= first_btn[0]; iy--) 
                        varr[iy+1] = varr[iy]
                    
                    // Insert new button for resume
                    varr[first_btn[0]] = []
                    varr[first_btn[0]][0] = button_create([0,0,0,0],invert_array(mm[$"bgc"]),mm[$"bga"],invert_array(mm[$"fgc"]),mm[$"fga"],"Resume",FF_action.resume,true)
                    varr[first_btn[0]][0][$"w_pct"] = .5
                    varr[first_btn[0]][0][$"h_pct"] = btn_h
                    varr[first_btn[0]][0][$"hvalign"][0] = fa_middle
                    varr[first_btn[0]][0][$"hvalign"][1] = fa_center
                        
                }
                
            } else ET.runtime_console[$"out_cfg"][$"arr"][array_length_1d(ET.runtime_console[$"out_cfg"][$"arr"])] = "ERROR: COULDN'T FIND FIRST BUTTON IN MENU."
            
        #endregion
        
        #region Pop GUI Holds
            
            for(var i = 0; i < ds_list_size(FF.frame.map_list); i++) {
                
                var frame = FF.frame.map_list[|i]
                if(frame[$"uid"] == "Main") continue // Skip Main Menu
                else if(frame[$"active"]) {
                    
                    array_push(FF.frame.hold_list,frame)
                    frame[$"active"] = false
                    
                }
                
            }
            
        #endregion
        
        FF.frame.focus = noone
        FF.frame.draw_break = true
        
    }
}

function ET_draw_gui_before() {
    var FF = global.ff.FF
    var ET = M.ET
    #region In-Game GUI Stuff/Logic
        
        if(!FF.frame.ingame_override) {
        
        // We are doing Dynamic Entities here because
        // We need to draw tooltips on the GUI layer
        #region Dynamic Entities
                
                for(var i = 0; i < array_length(ET.entity.dynamic.map_list); i++) {
                    
                    var e = ET.entity.dynamic.map_list[i]
                    
                    #region Dynamic Entity Logic
                        
                        var xy = []
                        if(e[$"ref"].shape == FFv.circle) {
                            
                            xy[0] = (e[$"xx"]-(e[$"ref"].rsz*e[$"scl"]))-FF.margin.SM
                            xy[1] = (e[$"yy"]-(e[$"ref"].rsz*e[$"scl"]))-FF.margin.SM
                            xy[2] = (e[$"xx"]+(e[$"ref"].rsz*e[$"scl"]))+FF.margin.SM
                            xy[3] = (e[$"yy"]+(e[$"ref"].rsz*e[$"scl"]))+FF.margin.SM
                            
                        } else if(e[$"ref"].shape == FFv.rectangle) {
                            
                            xy[0] = (e[$"xx"]-((e[$"ref"].w/2)*e[$"scl"]))-FF.margin.SM
                            xy[1] = (e[$"yy"]-((e[$"ref"].h/2)*e[$"scl"]))-FF.margin.SM
                            xy[2] = (e[$"xx"]+((e[$"ref"].w/2)*e[$"scl"]))+FF.margin.SM
                            xy[3] = (e[$"yy"]+((e[$"ref"].h/2)*e[$"scl"]))+FF.margin.SM
                            
                        }
                        
                        if(mouse_x-FF.surface_xy[0] > xy[0] and mouse_x-FF.surface_xy[0] < xy[2]
                            and mouse_y-FF.surface_xy[1] > xy[1] and mouse_y-FF.surface_xy[1] < xy[3]) {
                            
                            #region Tooltip
                                
                                var type_str
                                if(e[$"ref"].type == FFv.food) type_str = "Food"
                                else if(e[$"ref"].type == FFv.resource) type_str = "Resource"
                                else if(e[$"ref"].type == FFv.weapon_tool) type_str = "Weapon/Tool"
                                else if(e[$"ref"].type == FFv.clothe_armor) type_str = "Clothe/Armor"
                                
                                var str_arr = [string(e[$"ref"].str)+" :",
                                    ["Weight : "+string(e[$"ref"].weight)],
                                    ["Type : "+type_str]]
                                
                                if(e[$"ref"].stack)
                                    str_arr[3] = ["Stack Limit: "+string(e[$"ref"].stack_lim)]
                                
                                // We pass console as the frame since we need
                                // to use some frame's colors/alphas and ET.runtime_console is
                                // the global console
                                draw_tool_tip(ET.runtime_console,str_arr)
                                
                            #endregion
                            
                            #region Pick Up
                                
                                if(FF.MBLP) {
                                    
                                    // Using 0 for singleplayer
                                    if(add_to_inv(0,e)) array_delete(ET.entity.dynamic.map_list,i,1)
                                    
                                }
                                
                            #endregion
                            
                        }
                        
                    #endregion
                    
                }
            
        #endregion
        
        }
        
    #endregion
}
