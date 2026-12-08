// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function button_draw(cmp){
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    var strict_press = (cmp[$"require_press"] == true)
	    var runtime = global.ff.FF
	    if(strict_press and (runtime.MBLP or !runtime.MBL and !runtime.MBLR)) cmp.press_owned = false
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        if(strict_press and FF_pointer_input("MBLP")) cmp.press_owned = true
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Do Action if Clicked on
	        if(FF_pointer_input("MBLR") and (!strict_press or cmp.press_owned)) {
				
	            // Undepress look
	            cmp[$"bgc"] = []
	            array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
				
	            // Do Action
	            button_action(cmp)
				
	        } else if(FF_pointer_input("MBL") and (!strict_press or cmp.press_owned) and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])  // Depress look
			
	    } else {
			
	        in_cmp = false
			
	        // Undo depress look if outside button but orginally depressed button
	        if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"])) {
				
	            cmp[$"bgc"] = []
	            array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
				
	        }
			
	    }
	
	#endregion
	
	if(strict_press and runtime.MBLR) cmp.press_owned = false
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(cmp[$"hvalign"][0])
	    draw_set_valign(cmp[$"hvalign"][1])
	    var txt = cmp[$"str"]
		
	    // X/Y Init as Middle/Center
	    var txtx = (((cmp.xy[2]-cmp.xy[0])/2)+cmp.xy[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
		
	    // Otherwise Init XY according to alignment
	    if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0]+global.ff.FF.margin.MD
	    else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]-global.ff.FF.margin.MD
	    if(cmp[$"hvalign"][1] == fa_top) txty = cmp.xy[1]+global.ff.FF.margin.MD
	    else if(cmp[$"hvalign"][1] == fa_bottom) txty = cmp.xy[3]-global.ff.FF.margin.MD
		
	    var txtw = cmp.xy[2]-cmp.xy[0]
	    if(cmp[$"fit_text"] == true) {
	        var available_w = max(1,txtw-2*global.ff.FF.margin.SM)
	        var _height=max(1,cmp.xy[3]-cmp.xy[1]);
	        var available_h=max(1,_height-2*min(global.ff.FF.margin.SM,floor(_height*0.08)))
	        var scale = min(1,available_w/max(1,string_width(txt)),available_h/max(1,string_height(txt)))
	        FF_theme_text_fitted(txtx,txty,txt,scale,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
	    } else if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function bind_button_draw(cmp) {
    // Optional host-owned binding transaction; no direct mutation of a key struct.
    if(cmp[$"host_binding"]==true) {
        var _inside=button_draw(cmp);
        // Semantic conflict state overrides all theme gradients, opacity and hover.
        if(cmp[$"theme_binding_conflict"]==true) {
            var _a=draw_get_alpha(),_c=draw_get_color(),_h=draw_get_halign(),_v=draw_get_valign();
            draw_set_alpha(1); draw_set_color(c_red);
            draw_rectangle(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],false);
            draw_set_color(c_black);
            draw_rectangle(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],true);
            draw_set_halign(fa_center); draw_set_valign(fa_middle);
            var _scale=min(1,max(1,cmp.xy[2]-cmp.xy[0]-6)/max(1,string_width(cmp.str)),
                max(1,cmp.xy[3]-cmp.xy[1]-4)/max(1,string_height(cmp.str)));
            draw_text_transformed((cmp.xy[0]+cmp.xy[2])*0.5,(cmp.xy[1]+cmp.xy[3])*0.5,cmp.str,_scale,_scale,0);
            draw_set_alpha(_a); draw_set_color(_c); draw_set_halign(_h); draw_set_valign(_v);
        }
        return _inside;
    }
	
	#region Params
		
	    var opt = cmp[$"opt_cfg"]
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and (!global.ff.FF.frame.menu_override or global.ff.FF.frame.component_focus == cmp) and !cmp[$"override"]) {
			
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Do Action if Clicked on
	        if(FF_pointer_input("MBLR") and global.ff.FF.frame.component_focus != cmp) {
				
	            // Undepress look
	            cmp[$"bgc"] = []
	            array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
				
	            // Do Action + Delay
	            bind_button_action(cmp)
	            global.ff.FF.runtime_frame_delay = 2
				
	        } else if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])  // Depress look
			
	    } else {
			
	        in_cmp = false
			
	        // Undo depress look if outside button but orginally depressed button
	        if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"])) {
				
	            cmp[$"bgc"] = []
	            array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
				
	        }
			
	    }
		
	    if(global.ff.FF.frame.component_focus == cmp and global.ff.FF.runtime_frame_delay <= 0) {
			
	        var key_got = noone
			
	        /* May not work in GMEdit
			
	        // Do direct key checks
	        if(keyboard_check_direct(vk_anykey)) {
				
	            key_got = true
	            if(keyboard_check_direct(vk_lshift)) variable_instance_set(opt[$"val"],"ky",vk_lshift)
	            else if(keyboard_check_direct(vk_lcontrol)) variable_instance_set(opt[$"val"],"ky",vk_lcontrol)
	            else if(keyboard_check_direct(vk_lalt)) variable_instance_set(opt[$"val"],"ky",vk_lalt)
	            else if(keyboard_check_direct(vk_rshift)) variable_instance_set(opt[$"val"],"ky",vk_rshift)
	            else if(keyboard_check_direct(vk_rcontrol)) variable_instance_set(opt[$"val"],"ky",vk_rcontrol)
	            else if(keyboard_check_direct(vk_ralt)) variable_instance_set(opt[$"val"],"ky",vk_ralt)
	            else {
					
	                key_got = false
					
	            }
				
	            if(key_got) {
					
	                global.ff.FF.frame.menu_override = false
	                global.ff.FF.frame.component_focus = noone
					
	            }
				
	        }
			
	        */
			
	        if(keyboard_check_pressed(vk_anykey) and (!key_got or key_got == noone)) {
				
	            // key_got is set to false if last else statement is executed
	            // Used to initiate keyboard direct checks
	            key_got = true
	            if(keyboard_check_pressed(vk_enter)) variable_instance_set(opt[$"val"],"ky",vk_enter)
	            else if(keyboard_check_pressed(vk_return)) variable_instance_set(opt[$"val"],"ky",vk_enter)
	            else if(keyboard_check_pressed(vk_shift)) variable_instance_set(opt[$"val"],"ky",vk_shift)
	            else if(keyboard_check_pressed(vk_control)) variable_instance_set(opt[$"val"],"ky",vk_control)
	            else if(keyboard_check_pressed(vk_alt)) variable_instance_set(opt[$"val"],"ky",vk_alt)
	            else if(keyboard_check_pressed(vk_escape)) variable_instance_set(opt[$"val"],"ky",vk_escape)
	            else if(keyboard_check_pressed(vk_space)) variable_instance_set(opt[$"val"],"ky",vk_space)
	            else if(keyboard_check_pressed(vk_backspace)) variable_instance_set(opt[$"val"],"ky",vk_backspace)
	            else if(keyboard_check_pressed(vk_tab)) variable_instance_set(opt[$"val"],"ky",vk_tab)
	            else if(keyboard_check_pressed(vk_pause)) variable_instance_set(opt[$"val"],"ky",vk_pause)
	            else if(keyboard_check_pressed(vk_printscreen)) variable_instance_set(opt[$"val"],"ky",vk_printscreen)
	            else if(keyboard_check_pressed(vk_left)) variable_instance_set(opt[$"val"],"ky",vk_left)
	            else if(keyboard_check_pressed(vk_right)) variable_instance_set(opt[$"val"],"ky",vk_right)
	            else if(keyboard_check_pressed(vk_up)) variable_instance_set(opt[$"val"],"ky",vk_up)
	            else if(keyboard_check_pressed(vk_down)) variable_instance_set(opt[$"val"],"ky",vk_down)
	            else if(keyboard_check_pressed(vk_home)) variable_instance_set(opt[$"val"],"ky",vk_home)
	            else if(keyboard_check_pressed(vk_end)) variable_instance_set(opt[$"val"],"ky",vk_end)
	            else if(keyboard_check_pressed(vk_delete)) variable_instance_set(opt[$"val"],"ky",vk_delete)
	            else if(keyboard_check_pressed(vk_insert)) variable_instance_set(opt[$"val"],"ky",vk_insert)
	            else if(keyboard_check_pressed(vk_pageup)) variable_instance_set(opt[$"val"],"ky",vk_pageup)
	            else if(keyboard_check_pressed(vk_pagedown)) variable_instance_set(opt[$"val"],"ky",vk_pagedown)
	            else if(keyboard_check_pressed(vk_f1)) variable_instance_set(opt[$"val"],"ky",vk_f1)
	            else if(keyboard_check_pressed(vk_f2)) variable_instance_set(opt[$"val"],"ky",vk_f2)
	            else if(keyboard_check_pressed(vk_f3)) variable_instance_set(opt[$"val"],"ky",vk_f3)
	            else if(keyboard_check_pressed(vk_f4)) variable_instance_set(opt[$"val"],"ky",vk_f4)
	            else if(keyboard_check_pressed(vk_f5)) variable_instance_set(opt[$"val"],"ky",vk_f5)
	            else if(keyboard_check_pressed(vk_f6)) variable_instance_set(opt[$"val"],"ky",vk_f6)
	            else if(keyboard_check_pressed(vk_f7)) variable_instance_set(opt[$"val"],"ky",vk_f7)
	            else if(keyboard_check_pressed(vk_f8)) variable_instance_set(opt[$"val"],"ky",vk_f8)
	            else if(keyboard_check_pressed(vk_f9)) variable_instance_set(opt[$"val"],"ky",vk_f9)
	            else if(keyboard_check_pressed(vk_f10)) variable_instance_set(opt[$"val"],"ky",vk_f10)
	            else if(keyboard_check_pressed(vk_f11)) variable_instance_set(opt[$"val"],"ky",vk_f11)
	            else if(keyboard_check_pressed(vk_f12)) variable_instance_set(opt[$"val"],"ky",vk_f12)
	            else if(keyboard_check_pressed(vk_numpad0)) variable_instance_set(opt[$"val"],"ky",vk_numpad0)
	            else if(keyboard_check_pressed(vk_numpad1)) variable_instance_set(opt[$"val"],"ky",vk_numpad1)
	            else if(keyboard_check_pressed(vk_numpad2)) variable_instance_set(opt[$"val"],"ky",vk_numpad2)
	            else if(keyboard_check_pressed(vk_numpad3)) variable_instance_set(opt[$"val"],"ky",vk_numpad3)
	            else if(keyboard_check_pressed(vk_numpad4)) variable_instance_set(opt[$"val"],"ky",vk_numpad4)
	            else if(keyboard_check_pressed(vk_numpad5)) variable_instance_set(opt[$"val"],"ky",vk_numpad5)
	            else if(keyboard_check_pressed(vk_numpad6)) variable_instance_set(opt[$"val"],"ky",vk_numpad6)
	            else if(keyboard_check_pressed(vk_numpad7)) variable_instance_set(opt[$"val"],"ky",vk_numpad7)
	            else if(keyboard_check_pressed(vk_numpad8)) variable_instance_set(opt[$"val"],"ky",vk_numpad8)
	            else if(keyboard_check_pressed(vk_numpad9)) variable_instance_set(opt[$"val"],"ky",vk_numpad9)
	            else if(keyboard_check_pressed(vk_divide)) variable_instance_set(opt[$"val"],"ky",vk_divide)
	            else if(keyboard_check_pressed(vk_multiply)) variable_instance_set(opt[$"val"],"ky",vk_multiply)
	            else if(keyboard_check_pressed(vk_subtract)) variable_instance_set(opt[$"val"],"ky",vk_subtract)
	            else if(keyboard_check_pressed(vk_add)) variable_instance_set(opt[$"val"],"ky",vk_add)
	            else if(keyboard_check_pressed(vk_decimal)) variable_instance_set(opt[$"val"],"ky",vk_decimal)
	            else if(string_lettersdigits(chr(keyboard_key)) != "") variable_instance_set(opt[$"val"],"ky",keyboard_key)
	            else key_got = false
				
	            if(key_got) {
					
	                global.ff.FF.frame.menu_override = false
	                global.ff.FF.frame.component_focus = noone
					
	            }
				
	        } else {
				
	            var mouse_got = true
	            if(mouse_check_button_pressed(mb_left)) variable_instance_set(opt[$"val"],"ky",mb_left)
	            else if(mouse_check_button_pressed(mb_right)) variable_instance_set(opt[$"val"],"ky",mb_right)
	            else if(mouse_check_button_pressed(mb_middle)) variable_instance_set(opt[$"val"],"ky",mb_middle)
	            else if(mouse_wheel_up()) variable_instance_set(opt[$"val"],"ky","mb_up")
	            else if(mouse_wheel_down()) variable_instance_set(opt[$"val"],"ky","mb_down")
	            else mouse_got = false
				
	            if(mouse_got) {
					
	                global.ff.FF.frame.menu_override = false
	                global.ff.FF.frame.component_focus = noone
					
	            }
				
	        }
			
	    }
	
	#endregion
	
	#region Text
		
	    if(opt[$"val"].ky == (vk_enter)) opt[$"str"] = "Enter"
	    else if(opt[$"val"].ky == (vk_shift)) opt[$"str"] = "Shift"
	    else if(opt[$"val"].ky == (vk_control)) opt[$"str"] = "Ctrl"
	    else if(opt[$"val"].ky == (vk_alt)) opt[$"str"] = "Alt"
	    else if(opt[$"val"].ky == (vk_escape)) opt[$"str"] = "Esc"
	    else if(opt[$"val"].ky == (vk_space)) opt[$"str"] = "Space"
	    else if(opt[$"val"].ky == (vk_backspace)) opt[$"str"] = "Backspace"
	    else if(opt[$"val"].ky == (vk_tab)) opt[$"str"] = "Tab"
	    else if(opt[$"val"].ky == (vk_pause)) opt[$"str"] = "Pause"
	    else if(opt[$"val"].ky == (vk_printscreen)) opt[$"str"] = "Print Screen"
	    else if(opt[$"val"].ky == (vk_left)) opt[$"str"] = "Left Arrow"
	    else if(opt[$"val"].ky == (vk_right)) opt[$"str"] = "Right Arrow"
	    else if(opt[$"val"].ky == (vk_up)) opt[$"str"] = "Up Arrow"
	    else if(opt[$"val"].ky == (vk_down)) opt[$"str"] = "Down Arrow"
	    else if(opt[$"val"].ky == (vk_home)) opt[$"str"] = "Home"
	    else if(opt[$"val"].ky == (vk_end)) opt[$"str"] = "End"
	    else if(opt[$"val"].ky == (vk_delete)) opt[$"str"] = "Delete"
	    else if(opt[$"val"].ky == (vk_insert)) opt[$"str"] = "Insert"
	    else if(opt[$"val"].ky == (vk_pageup)) opt[$"str"] = "Page Up"
	    else if(opt[$"val"].ky == (vk_pagedown)) opt[$"str"] = "Page Down"
	    else if(opt[$"val"].ky == (vk_f1)) opt[$"str"] = "F1"
	    else if(opt[$"val"].ky == (vk_f2)) opt[$"str"] = "F2"
	    else if(opt[$"val"].ky == (vk_f3)) opt[$"str"] = "F3"
	    else if(opt[$"val"].ky == (vk_f4)) opt[$"str"] = "F4"
	    else if(opt[$"val"].ky == (vk_f5)) opt[$"str"] = "F5"
	    else if(opt[$"val"].ky == (vk_f6)) opt[$"str"] = "F6"
	    else if(opt[$"val"].ky == (vk_f7)) opt[$"str"] = "F7"
	    else if(opt[$"val"].ky == (vk_f8)) opt[$"str"] = "F8"
	    else if(opt[$"val"].ky == (vk_f9)) opt[$"str"] = "F9"
	    else if(opt[$"val"].ky == (vk_f10)) opt[$"str"] = "F10"
	    else if(opt[$"val"].ky == (vk_f11)) opt[$"str"] = "F11"
	    else if(opt[$"val"].ky == (vk_f12)) opt[$"str"] = "F12"
	    else if(opt[$"val"].ky == (vk_numpad0)) opt[$"str"] = "Num 0"
	    else if(opt[$"val"].ky == (vk_numpad1)) opt[$"str"] = "Num 1"
	    else if(opt[$"val"].ky == (vk_numpad2)) opt[$"str"] = "Num 2"
	    else if(opt[$"val"].ky == (vk_numpad3)) opt[$"str"] = "Num 3"
	    else if(opt[$"val"].ky == (vk_numpad4)) opt[$"str"] = "Num 4"
	    else if(opt[$"val"].ky == (vk_numpad5)) opt[$"str"] = "Num 5"
	    else if(opt[$"val"].ky == (vk_numpad6)) opt[$"str"] = "Num 6"
	    else if(opt[$"val"].ky == (vk_numpad7)) opt[$"str"] = "Num 7"
	    else if(opt[$"val"].ky == (vk_numpad8)) opt[$"str"] = "Num 8"
	    else if(opt[$"val"].ky == (vk_numpad9)) opt[$"str"] = "Num 9"
	    else if(opt[$"val"].ky == (vk_divide)) opt[$"str"] = "Divide"
	    else if(opt[$"val"].ky == (vk_multiply)) opt[$"str"] = "Multiply"
	    else if(opt[$"val"].ky == (vk_subtract)) opt[$"str"] = "Subtract"
	    else if(opt[$"val"].ky == (vk_add)) opt[$"str"] = "Add"
	    else if(opt[$"val"].ky == (vk_decimal)) opt[$"str"] = "Decimal"
	    /* Commented out, does not seem to work in GMEdit
	    else if(opt[$"val"].ky == (vk_lshift)) opt[$"str"] = "L Shift"
	    else if(opt[$"val"].ky == (vk_lcontrol)) opt[$"str"] = "L Ctrl"
	    else if(opt[$"val"].ky == (vk_lalt)) opt[$"str"] = "L Alt"
	    else if(opt[$"val"].ky == (vk_rshift)) opt[$"str"] = "R Shift"
	    else if(opt[$"val"].ky == (vk_rcontrol)) opt[$"str"] = "R Ctrl"
	    else if(opt[$"val"].ky == (vk_ralt)) opt[$"str"] = "R Alt"
	    */
	    else if(opt[$"val"].ky == (mb_left)) opt[$"str"] = "Mouse Left"
	    else if(opt[$"val"].ky == (mb_right)) opt[$"str"] = "Mouse Right"
	    else if(opt[$"val"].ky == (mb_middle)) opt[$"str"] = "Mouse Middle"
	    else if(opt[$"val"].ky == ("mb_up")) opt[$"str"] = "Wheel Up"
	    else if(opt[$"val"].ky == ("mb_down")) opt[$"str"] = "Wheel Down"
	    else opt[$"str"] = string(chr(opt[$"val"].ky))
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = ""
	    if(global.ff.FF.frame.component_focus != cmp) txt = opt[$"str"]
	    else txt = "PRESS TO BIND"
	    var txtx = (((cmp.xy[2]-cmp.xy[0])/2)+cmp.xy[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = cmp.xy[2]-cmp.xy[0]
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function color_picker_draw(cmp) {
	
	#region Params&CFG
		
	    var opt = cmp[$"opt_cfg"]
	    var col = opt[$"arr"][opt[$"val"]].rgb
        var _actual=cmp[$"theme_swatch_rgb"];
        if(is_real(_actual)) col=_actual;
		
	#endregion
	
	// Calc Inits
	var cmp_h = cmp.xy[3] - cmp.xy[1]
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Draw Arrows & Color Display
		
	    // Inits
	    var asz = round(cmp_h*.25) // Arrow Size
	    // Color Demo
	    var xyc
	    xyc[0] = cmp.xy[0]
	    xyc[1] = cmp.xy[1]
	    xyc[2] = cmp.xy[0]+cmp_h
	    xyc[3] = cmp.xy[3]
	    var cx = xyc[0]+((xyc[2]-xyc[0])/2)
	    var cy = xyc[1]+((xyc[3]-xyc[1])/2)
	    // Left
	    var xyl
	    xyl[0] = xyc[2]
	    xyl[1] = cmp.xy[1]
	    xyl[2] = xyc[2]+cmp_h
	    xyl[3] = cmp.xy[3]
	    var lx = xyl[0]+((xyl[2]-xyl[0])/2)
	    var ly = xyl[1]+((xyl[3]-xyl[1])/2)
	    // Right
	    var xyr
	    xyr[0] = cmp.xy[2]-cmp_h
	    xyr[1] = cmp.xy[1]
	    xyr[2] = cmp.xy[2]
	    xyr[3] = cmp.xy[3]
	    var rx = xyr[0]+((xyr[2]-xyr[0])/2)
	    var ry = xyr[1]+((xyr[3]-xyr[1])/2)
		
	    // Color Demo
	    // BG
	    draw_set_alpha(is_real(_actual) ? 1 : cmp[$"bga"])
	    FF_theme_rect(xyc[0],xyc[1],xyc[2],xyc[3],col,col,col,col,false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyc[0],xyc[1],xyc[2],xyc[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Left (Depress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Left
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyl[0],xyl[1],xyl[2],xyl[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Undepress..
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_color(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,true)
		
	    // Right (Depress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Right
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyr[0],xyr[1],xyr[2],xyr[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Undepress..
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_colour(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
		
	    // Left
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,false)
			
	        if(FF_pointer_input("MBLR")) {
				
	            if(opt[$"val"] > 0) opt[$"val"] -= 1
	            else opt[$"val"] = array_length_1d(opt[$"arr"])-1
				
	        }
			
	    }
		
	    // Right
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,false)
			
	        if(FF_pointer_input("MBLR")) {
				
	            if(opt[$"val"] < array_length_1d(opt[$"arr"])-1)
	                opt[$"val"] += 1
	            else opt[$"val"] = 0
				
	        }
			
	    }
		
	#endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = string_capital_all(opt[$"arr"][opt[$"val"]].str)
	    var txtx = (((xyr[0]-xyl[2])/2)+xyl[2])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = (cmp.xy[2]-cmp_h)-(cmp.xy[0]+cmp_h)
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Do Action
	color_picker_action(cmp)
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function cmp_list_draw(cmp) {
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        if(cmp[$"scroll"]) {
				
	            if(FF_pointer_input("MWU"))
	                if(global.ff.FF.key_shift) cmp[$"scrolly"] += global.ff.FF.margin.STR_H*2
	                else cmp[$"scrolly"] += global.ff.FF.margin.STR_H
	            else if(FF_pointer_input("MWD"))
	                if(global.ff.FF.key_shift) cmp[$"scrolly"] -= global.ff.FF.margin.STR_H*2
	                else cmp[$"scrolly"] -= global.ff.FF.margin.STR_H
	            cmp[$"scrolly"] = clamp(cmp[$"scrolly"],cmp[$"scrolly_mn"],cmp[$"scrolly_mx"])
				
	        }
			
	    }
		
	#endregion
	
	#region Components
		
	    // Surface Init
	    var w = cmp.xy[2] - cmp.xy[0]
	    var h = cmp.xy[3] - cmp.xy[1]
	    cmp[$"surf_wh"] = [w-1,h-1]
	    cmp[$"surf_id"] = variable_struct_names_count(global.ff.FF.surface_map)
	    global.ff.FF.surface_map[$string(cmp[$"surf_id"])] = surface_create(cmp[$"surf_wh"][0],cmp[$"surf_wh"][1])
	    surface_set_target(global.ff.FF.surface_map[$string(cmp[$"surf_id"])])
	    cmp[$"surf_xy"] = [cmp.xy[0]+1,cmp.xy[1]+1]
	    global.ff.FF.surface_xy = cmp[$"surf_xy"]
		
	    var cfg = cmp[$"cmpnt_cfg"]
	    var l_sz = ds_list_size(cmp[$"cmp_list"])
	    var v_sz = 0
	    if(cfg[$"varr"] != noone) v_sz = array_height_2d(cfg[$"varr"])
		
		show_debug_message(string(cfg[$"varr"]))
	    if(l_sz > v_sz) {
			
	        cmp[$"cmpnt_cfg"][$"varr"] = [[]]
	        if(l_sz > 1) {
				
	            var do_last = false
	            for(var i = 1; i < ds_list_size(cmp[$"cmp_list"]); i++) {
					
	                if(do_last) cfg[$"varr"][array_height_2d(cfg[$"varr"])] = []
					
	                if(!do_last) cfg[$"varr"][i-1][0] = cmp[$"cmp_list"][|i]
	                else cfg[$"varr"][array_height_2d(cfg[$"varr"])-1][0] = cmp[$"cmp_list"][|i]
					
	                if(!do_last and i == l_sz-1) {
						
	                    do_last = true
	                    i = -1
						
	                } else if(do_last) break
					
	            }
				
	        } else {
				
				cfg[$"varr"][0][0] = cmp[$"cmp_list"][|0]
				
	        }
			
	    }
		
	    // Draw
	    var ret_arr = draw_components(cmp,[0,noone,in_cmp])
		
	    cmp[$"scrolly_mn"] = -(ret_arr[0]-cmp[$"cmp_list"][|0][$"h"]-(cmp[$"cmpnt_cfg"][$"marginy"]*2))
		
	    // Draw surface
	    surface_reset_target()
	    draw_set_alpha(1)
	    draw_surface(global.ff.FF.surface_map[$string(cmp[$"surf_id"])],global.ff.FF.surface_xy[0],global.ff.FF.surface_xy[1]+1)
	    global.ff.FF.surface_xy = [0,0]
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function container_draw(cmp) {
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
			// UNUSED
			
	    }
		
	#endregion
	
	#region Components
		
	    if(cmp[$"cmpnt_cfg"][$"varr"] != noone) {
			
	        var tot_h = 0
	        draw_components(cmp,[tot_h,noone,in_cmp])
			
	    }
		
	#endregion
	
	// Do Action
	container_action(cmp)
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function dropdown_draw(cmp) {
	
	#region Params&CFG
		
	    var opt = cmp[$"opt_cfg"]
	    var menu = cmp[$"menu_cfg"]
	    var cell = cmp[$"cell_cfg"]
        var strict_press = cmp[$"require_press"] == true
        if(strict_press and (global.ff.FF.MBLP or !global.ff.FF.MBL and !global.ff.FF.MBLR)) cmp.press_owned=false
	
	#endregion
	
	// Calc Inits
	menu[$"offx"] = cmp.xy[3] - cmp.xy[1]
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	    FF_theme_rect_part(cmp.xy[0],cmp.xy[1],cmp.xy[2]-menu[$"offx"],cmp.xy[3],cmp[$"bgc_o"][0],cmp[$"bgc_o"][1],cmp[$"bgc_o"][2],cmp[$"bgc_o"][3],false,cmp.xy)
	    else FF_theme_rect_part(cmp.xy[0],cmp.xy[1],cmp.xy[2]-menu[$"offx"],cmp.xy[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2]-menu[$"offx"],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Draw Arrow
		
	    // Inits
	    var asz = round(menu[$"offx"]*.25) // Arrow Size
	    // Right
	    var xyr
	    xyr[0] = cmp.xy[2]-menu[$"offx"]
	    xyr[1] = cmp.xy[1]
	    xyr[2] = cmp.xy[2]
	    xyr[3] = cmp.xy[3]
	    var rx = xyr[0]+((xyr[2]-xyr[0])/2)
	    var ry = xyr[1]+((xyr[3]-xyr[1])/2)
		
	    // Right
	    // BG
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and (!global.ff.FF.frame.menu_override or cmp[$"state"])
	        and !cmp[$"override"]) {
			
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
	        else if(!FF_pointer_input("MBL") and !array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
			
	    } else if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyr[0],xyr[1],xyr[2],xyr[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_colour(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(rx,ry+asz,rx-asz,ry-asz,rx+asz,ry-asz,true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
		
	    // Drop arrow
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and (!global.ff.FF.frame.menu_override or cmp[$"state"])
	         and !cmp[$"override"]) {
			
	        in_cmp = true
			
	        // Draw Button Highlight
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow Filling
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(rx,ry+asz,rx-asz,ry-asz,rx+asz,ry-asz,false)
			
	        if(strict_press and FF_pointer_input("MBLP")) cmp.press_owned=true
        if(FF_pointer_input("MBLR") and (!strict_press or cmp.press_owned)) {
            cmp[$"state"] = !cmp[$"state"]
            if(strict_press) cmp.option_press=noone
            if(cmp[$"state"]) {
                global.ff.FF.frame.pointer_component = cmp
                global.ff.FF.frame.menu_override = true
            }
        }
			
	    } else if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > menu[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < menu[$"xy"][2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > menu[$"xy"][1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < menu[$"xy"][3]+global.ff.FF.margin.SM
	        and cmp[$"state"]) in_cmp = true // In Menu?
	    else if(cmp[$"state"] and FF_pointer_input("MBLR")) cmp[$"state"] = false // Click off menu
		
	    if(strict_press and global.ff.FF.MBLR) cmp.press_owned=false
        // Update Drowdown menu vars if needed
	    dropdown_update(cmp)
		
	#endregion
	
	#region Text
		
	    // Draw the selected option's text inside the dropdown field
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = opt[$"arr"][opt[$"val"]].str
	    var txtx = ((((cmp.xy[2]-menu[$"offx"])-cmp.xy[0])/2)+cmp.xy[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = max(1,cmp.xy[2]-menu[$"offx"]-cmp.xy[0]-2*global.ff.FF.margin.SM)
	    if(cmp[$"fit_text"] == true) {
            var scl=min(1,txtw/max(1,string_width(txt)),max(1,cmp.xy[3]-cmp.xy[1]-2*global.ff.FF.margin.SM)/max(1,string_height(txt)))
            FF_theme_text_transformed(txtx,txty,txt,scl,scl,0,cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
        } else if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function entry_button_draw(cmp) {

	#region Params
    
    
	#endregion

	#region Ref Action
        if(FF_has_callback(cmp[$"on_update"])) cmp.on_update(cmp)
    #endregion

	#region Draw Body
    
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
    
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)

	#endregion

	#region Interaction/Hilight Logic
    
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
            
	        // Draw X
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.4)
	        else draw_set_alpha(cmp.fga*.8)
	        var h = cmp[$"h"]
	        var m = cmp[$"h"]*.2
	        var xy1 = [cmp.xy[2]-(h-m),cmp.xy[1]+m,cmp.xy[2]-m,cmp.xy[3]-m]
	        var xy2 = [cmp.xy[2]-(h-m),cmp.xy[3]-m,cmp.xy[2]-m,cmp.xy[1]+m]
	        var w = global.ff.FF.margin.SM
            
	        if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xy1[0] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xy1[2]
	            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xy1[1] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xy1[3]
	            and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]
	            and cmp[$"del_btn"]) {
                
	            if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.34)
	            else draw_set_alpha(cmp.fga*.5)
	            FF_theme_rect(xy1[0]-global.ff.FF.margin.SM,xy1[1]-global.ff.FF.margin.SM,xy1[2]+global.ff.FF.margin.SM,xy1[3]+global.ff.FF.margin.SM,
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
            
	            if(FF_pointer_input("MBLR")) {
                
	                if(FF_has_callback(cmp[$"on_delete"])) cmp.on_delete(cmp)
                else FF_entry_delete(cmp)
	                return noone
                
	            }
            
	            // Set Alpha for X
	            draw_set_alpha(1)
            
	        } else {
            
	            // Draw Hilight
	            if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	            else draw_set_alpha(cmp.fga*.125)
	            FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
            
	            // Do Action if Clicked on
	            if(FF_pointer_input("MBLR")) {
                
	                // Undepress look
	                cmp[$"bgc"] = []
	                array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
                
	                // Button Action
	                entry_button_action(cmp)
                
	            } else if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])  // Depress look
            
	            // Set Alpha for X
	            if(cmp[$"del_btn"]) draw_set_alpha(.5)
            
	        }
        
	        // Draw X if del_btn true
	        if(cmp[$"del_btn"]) {
            
	            draw_line_width_color(xy1[0],xy1[1],xy1[2],xy1[3],w,cmp.fgc[0],cmp.fgc[2])
	            draw_line_width_color(xy2[0],xy2[1],xy2[2],xy2[3],w,cmp.fgc[3],cmp.fgc[1])
            
	        }
    
	    } else {
        
	        in_cmp = false
        
	        // Undo depress look if outside button but orginally depressed button
	        if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"])) {
            
	            cmp[$"bgc"] = []
	            array_copy(cmp[$"bgc"],0,cmp[$"bgc_o"],0,array_length_1d(cmp[$"bgc_o"]))
            
	        }
        
	    }

	#endregion

	#region Text
    
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(cmp[$"hvalign"][0])
	    draw_set_valign(cmp[$"hvalign"][1])
	    var txt = cmp[$"str"]
    
	    // X/Y Init as Middle/Center
	    var txtx = (((cmp.xy[2]-cmp.xy[0])/2)+cmp.xy[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
    
	    // Otherwise Init XY according to alignment
	    if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0]+global.ff.FF.margin.MD
	    else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]-global.ff.FF.margin.MD
	    if(cmp[$"hvalign"][1] == fa_top) txty = cmp.xy[1]+global.ff.FF.margin.MD
	    else if(cmp[$"hvalign"][1] == fa_bottom) txty = cmp.xy[3]-global.ff.FF.margin.MD
    
    
	    if(surface_get_target() != application_surface) gpu_set_blendmode(bm_dest_alpha)
    
	    var txtw = cmp.xy[2]-cmp.xy[0]
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
    
	    if(surface_get_target() != application_surface) gpu_set_blendmode(bm_normal)

	#endregion

	// Return whether or not mouse inside btn
	return in_cmp

}

function horiz_space_draw(cmp) {
	
	#region Params%CFG
		
		
	#endregion
	
	switch(cmp[$"type"]) {
		
	    case FF_spacer.bar_fill:
	    case FF_spacer.bar_line: {
			
	        var fill = false
	        if(cmp[$"type"] == FF_spacer.bar_fill) fill = true
			
	        #region Draw Body
				
	            // BG
	            if(fill) {
					
	                draw_set_alpha(cmp[$"bga"])
	                FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	                    cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
					
	            }
				
	            // Outline
	            draw_set_alpha(cmp.fga)
	            FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
				
	            // Init Text
	            var txt = cmp[$"str"]
	            // Init Text X/Y w/ Middle&Center
	            var txtx = lerp(cmp.xy[0],cmp.xy[2],0.5)
	            var txty = lerp(cmp.xy[1],cmp.xy[3],0.5)
	            var txtw = cmp.xy[2]-cmp.xy[0]
	            var txtwe = 0
				
	            if(cmp[$"str"] != "") {
					
	                draw_set_halign(cmp[$"hvalign"][0])
	                draw_set_valign(cmp[$"hvalign"][1])
					
	                // Text X Left/Right Align
	                if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0] + global.ff.FF.margin.SM
	                else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2] - global.ff.FF.margin.SM
					
	                // Text Y Top/Bottom Align
	                if(cmp[$"hvalign"][1] == fa_top) txty = cmp.xy[1] + global.ff.FF.margin.SM
	                else if(cmp[$"hvalign"][1] == fa_bottom) txty = cmp.xy[3] - global.ff.FF.margin.SM
					
	                // Draw text
	                if(!fill) {
						
	                    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	                        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	                            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
						
	                } else {
						
	                    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	                        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp[$"bgc"][0],
	                            cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],cmp.fga)
						  
	                }
					
	                // Get text drawn width
	                txtwe = string_width_ext(txt,global.ff.FF.margin.STR_H,txtw)
	                if(cmp[$"hvalign"][0] == fa_middle) txtwe = txtwe/2
					
	            }
				
	        #endregion
			
	        break
			
	    }
		
	    case FF_spacer.line: {
			
	        // Init Line
	        var line_y = lerp(cmp.xy[1],cmp.xy[3],0.5)
			
	        // Init Text
	        var txt = cmp[$"str"]
	        // Init Text X/Y w/ Middle&Center
	        var txtx = lerp(cmp.xy[0],cmp.xy[2],0.5)
	        var txty = line_y-2 // Slight Adjustment to make text look more aligned
	        var txtw = cmp.xy[2]-cmp.xy[0]
	        var txtwe = 0
			
	        if(cmp[$"str"] != "") {
				
	            draw_set_halign(cmp[$"hvalign"][0])
	            draw_set_valign(cmp[$"hvalign"][1])
				
	            // Text X Left/Right Align
	            if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0]
	            else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]
				
	            // Text Y Top/Bottom Align
	            // valign is inversed here because we want to put text
	            // on TOP of the line or on BOTTOM of the line
	            if(cmp[$"hvalign"][1] == fa_top) {
					
	                draw_set_valign(fa_bottom)
	                txty += round(global.ff.FF.margin.STR_H*.25)
	                line_y += round(global.ff.FF.margin.STR_H*.5)
					
	            } else if(cmp[$"hvalign"][1] == fa_bottom) {
					
	                draw_set_valign(fa_top)
	                txty -= round(global.ff.FF.margin.STR_H*.25)
	                line_y -= round(global.ff.FF.margin.STR_H*.5)
					
	            }
				
	            // Draw text
	            if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	                FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	                    cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
				
	            // Get text drawn width
	            txtwe = string_width_ext(txt,global.ff.FF.margin.STR_H,txtw)
	            if(cmp[$"hvalign"][0] == fa_middle) txtwe = txtwe/2
				
	        }
			
	        var break_line = (cmp[$"hvalign"][1] == fa_center and cmp[$"str"] != "")
	        if(break_line) { // Break Line for Text
				
	            // Before
	            if(cmp[$"hvalign"][0] != fa_left) {
					
	                draw_set_alpha(cmp.fga)
	                draw_line_width_color(cmp.xy[0],line_y,txtx-txtwe-global.ff.FF.margin.MD,line_y,
	                    cmp[$"line_w"],merge_color(cmp.fgc[0],cmp.fgc[3],0.5),merge_color(cmp.fgc[1],cmp.fgc[2],0.5))
					
	            }
				
	            // After
	            if(cmp[$"hvalign"][0] != fa_right) {
					
	                draw_set_alpha(cmp.fga)
	                draw_line_width_color(txtx+txtwe+global.ff.FF.margin.MD,line_y,cmp.xy[2],line_y,
	                    cmp[$"line_w"],merge_color(cmp.fgc[0],cmp.fgc[3],0.5),merge_color(cmp.fgc[1],cmp.fgc[2],0.5))
					
	            }
				
	        } else { // Draw Full Line
				
	            draw_set_alpha(cmp.fga)
	            draw_line_width_color(cmp.xy[0],line_y,cmp.xy[2],line_y,
	                cmp[$"line_w"],merge_color(cmp.fgc[0],cmp.fgc[3],0.5),merge_color(cmp.fgc[1],cmp.fgc[2],0.5))
				
	        }
			
	        break
			
	    }
		
	    case FF_spacer.str: {
			
	        // Init Text
	        var txt = cmp[$"str"]
	        // Init Text X/Y w/ Middle&Center
	        var txtx = lerp(cmp.xy[0],cmp.xy[2],0.5)
	        var txty = lerp(cmp.xy[1],cmp.xy[3],0.5) - global.ff.FF.margin.SM
	        var txtw = cmp.xy[2]-cmp.xy[0]
	        var txtwe = 0
			
	        if(cmp[$"str"] != "") {
				
	            draw_set_halign(cmp[$"hvalign"][0])
	            draw_set_valign(cmp[$"hvalign"][1])
				
	            // Text X Left/Right Align
	            if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0]
	            else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]
				
	            // Text Y Top/Bottom Align
	            if(cmp[$"hvalign"][1] == fa_top) txty += global.ff.FF.margin.SM
	            else if(cmp[$"hvalign"][1] == fa_bottom) txty -= global.ff.FF.margin.SM
				
	            while(cmp[$"fill"] and string_width(txt)+string_width(cmp[$"str"]) < cmp[$"w"])
	                txt += cmp[$"str"]
				
	            // Draw text
	            if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	                FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	                    cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
				
	            // Get text drawn width
	            txtwe = string_width_ext(txt,global.ff.FF.margin.STR_H,txtw)
	            if(cmp[$"hvalign"][0] == fa_middle) txtwe = txtwe/2
				
	        }
			
	        break
			
	    }
		
	    case FF_spacer.str_cmplx: {
			
	        // Init Text
	        var txt = string_complex_inline(cmp[$"str_arr"])
	        // Init Text X/Y w/ Middle&Center
	        var txtx = lerp(cmp.xy[0],cmp.xy[2],0.5)
	        var txty = lerp(cmp.xy[1],cmp.xy[3],0.5) - global.ff.FF.margin.SM
	        var txtw = cmp.xy[2]-cmp.xy[0]
	        var txtwe = 0
			
	        if(txt != "") {
				
	            draw_set_halign(cmp[$"hvalign"][0])
	            draw_set_valign(cmp[$"hvalign"][1])
				
	            // Text X Left/Right Align
	            if(cmp[$"hvalign"][0] == fa_left) txtx = cmp.xy[0]
	            else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]
				
	            // Text Y Top/Bottom Align
	            if(cmp[$"hvalign"][1] == fa_top) txty += global.ff.FF.margin.SM
	            else if(cmp[$"hvalign"][1] == fa_bottom) txty -= global.ff.FF.margin.SM
				
	            // Draw text
	            if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw) {
	                FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	                    cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
	            }
				
	            // Get text drawn width
	            txtwe = string_width_ext(txt,global.ff.FF.margin.STR_H,txtw)
	            if(cmp[$"hvalign"][0] == fa_middle) txtwe = txtwe/2
				
	        }
			
	        break
			
	    }
		
	    case FF_spacer.none: {
			
	        // Nothing duh; sweet sweet simplicity
	        break
			
	    }
		
	}
	
	// Return false since this isn'true really an interactable component
	return false
	
}

function input_field_draw(cmp) {
	
	#region Params
		
	    var npt = cmp[$"inp_cfg"]
	    var crt = npt[$"carot_cfg"]
		
	#endregion
	
	// Init
	input_field_update(cmp)

	// Consume the full native buffer before a release can commit or blur.
	if(cmp.state and global.ff.FF.frame.component_focus == cmp)
	    FF_input_field_sync(cmp)
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and (!global.ff.FF.frame.menu_override or global.ff.FF.frame.component_focus == cmp) and !cmp[$"override"]) {
			
	        // Draw Hilight (If not active)
	        if(!cmp[$"state"]) {
				
	            if(FF_pointer_input("MBL")) {
					
	                // Clicking..
	                draw_set_alpha(cmp.fga*.05)
					
	                // Depress..
	                if(array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                    cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
					
	            } else {
					
	                // Not Clicking..
	                draw_set_alpha(cmp.fga*.125)
					
	                // Undepress..
	                if(!cmp[$"state"] and !array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                    cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
					
	            }
				
	            FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
				
	        }
			
	        // Do Action if Clicked on
	        if(FF_pointer_input("MBLR") and global.ff.FF.runtime_frame_delay = 0) {
				
	            // Only seed the engine buffer when acquiring focus, not on
	            // subsequent clicks in the already-focused field.
	            if(!cmp.state or global.ff.FF.frame.component_focus != cmp) {
	                keyboard_string = npt.str
	                cmp.state = true
	            }
				
	            // Depress..
	            if(array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
				
	        }
			
	    } else if(cmp[$"state"] and FF_pointer_input("MBLR")) {
			
	        cmp[$"state"] = false
	        keyboard_string = ""
	        input_field_action(cmp)
	        global.ff.FF.frame.menu_override = false
	        global.ff.FF.frame.component_focus = noone
	        global.ff.FF.runtime_frame_delay = 2
			
	        // Undepress..
	        if(!cmp[$"state"] and !array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
			
	    } else {
			
	        in_cmp = false
			
	        // Depress..
	        if(cmp[$"state"] and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
	        // Undepress..
	        else if(!cmp[$"state"] and !array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
			
	    }
		
	    if(cmp[$"state"]) {
			
	        global.ff.FF.frame.menu_override = true
	        global.ff.FF.frame.component_focus = cmp
			

	        #region Logic & Draw Input/Carot
				
	            #region Input Logic
					
	                // Synchronize once from GameMaker's complete printable text buffer.
                FF_input_field_sync(cmp)

	                // Enter Input
	                if(global.ff.FF.key_enter_p) {
						
	                    cmp[$"state"] = false
	                    keyboard_string = ""
	                    input_field_action(cmp)
	                    global.ff.FF.frame.menu_override = false
	                    global.ff.FF.frame.component_focus = noone
	                    global.ff.FF.runtime_frame_delay = 2
						
	                }
					
	            #endregion
				

	        #endregion
			
	    }
		
        // Resolve one shared text/caret layout from the current field rectangle.
        // Uniform scaling preserves glyph proportions; resizing never edits text.
        var _w=max(0,cmp.xy[2]-cmp.xy[0]);
        var _h=max(0,cmp.xy[3]-cmp.xy[1]);
        if(_w>=1 and _h>=1) {
            var _margin=global.ff.FF.margin;
            var _pad_x=min(max(1,_margin.SM),_w*0.12);
            var _pad_y=min(max(1,_margin.SM*0.5),_h*0.12);
            var _caret_gap=min(2,_w*0.025);
            var _caret_w=min(max(1,_margin.STR_H*0.10),_w*0.08);
            var _available_w=max(0.01,_w-2*_pad_x-_caret_gap-_caret_w);
            var _available_h=max(0.01,_h-2*_pad_y);
            var _text=npt.str;
            var _text_w=string_width(_text);
            var _text_h=max(1,string_height("Mg"),string_height(_text));
            var _scale=min(1,_available_w/max(1,_text_w),_available_h/_text_h);
            var _tx=cmp.xy[0]+_pad_x;
            var _ty=(cmp.xy[1]+cmp.xy[3])*0.5;
            var _alpha=cmp.active ? cmp.fga : cmp.fga*0.5;
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            FF_theme_text_transformed(_tx,_ty,_text,_scale,_scale,0,
                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],_alpha);

            // End-of-text caret follows the very same scaled text, even when
            // the window changes size during editing. Never draw it after blur.
            var _cx=min(cmp.xy[2]-_pad_x-_caret_w,_tx+_text_w*_scale+_caret_gap);
            var _ch=min(_available_h,max(0.01,_text_h*_scale));
            crt.xy=[_cx,_ty-_ch*0.5,_cx+_caret_w,_ty+_ch*0.5];
            if(cmp.state and global.ff.FF.frame.component_focus==cmp
                and global.ff.FF.runtime_frame<=room_speed/2) {
                draw_set_alpha(_alpha);
                FF_theme_rect(crt.xy[0],crt.xy[1],crt.xy[2],crt.xy[3],
                    cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false);
            }
        }

	#endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_left)
	    draw_set_valign(fa_bottom)
	    var txt = cmp[$"str"]
	    var txtx = cmp.xy[0]
	    var txty = cmp.xy[1]-global.ff.FF.margin.SM
	    var txtw = npt[$"w"]
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) <= txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function iterator_draw(cmp) {
	
	#region Params&CFG
		
	    var opt = cmp[$"opt_cfg"]
		
	#endregion
	
	// Calc Inits
	var cmp_h = cmp.xy[3] - cmp.xy[1]
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Draw Arrows & Value Display
		
	    // Inits
	    var asz = round(cmp_h*.25) // Arrow Size
	    // Left
	    var xyl
	    xyl[0] = cmp.xy[0]
	    xyl[1] = cmp.xy[1]
	    xyl[2] = cmp.xy[0]+cmp_h
	    xyl[3] = cmp.xy[3]
	    var lx = xyl[0]+((xyl[2]-xyl[0])/2)
	    var ly = xyl[1]+((xyl[3]-xyl[1])/2)
	    // Value Demo
	    var xyv
	    xyv[0] = cmp.xy[2]-cmp_h
	    xyv[1] = cmp.xy[1]
	    xyv[2] = cmp.xy[2]
	    xyv[3] = cmp.xy[3]
	    var vx = xyv[0]+((xyv[2]-xyv[0])/2)
	    var vy = xyv[1]+((xyv[3]-xyv[1])/2)
	    // Right
	    var xyr
	    xyr[0] = xyv[0]-cmp_h
	    xyr[1] = cmp.xy[1]
	    xyr[2] = xyv[0]
	    xyr[3] = cmp.xy[3]
	    var rx = xyr[0]+((xyr[2]-xyr[0])/2)
	    var ry = xyr[1]+((xyr[3]-xyr[1])/2)
		
	    // Left (Depress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Left
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyl[0],xyl[1],xyl[2],xyl[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Undepress..
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_color(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,true)
		
	    // Color Demo
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyv[0],xyv[1],xyv[2],xyv[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyv[0],xyv[1],xyv[2],xyv[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Value
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = string_capital_all(opt[$"val"])
	    var txtx = (((xyv[2]-xyv[0])/2)+xyv[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = (xyv[2]-xyv[0])
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	    // Right (Depress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Right
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyr[0],xyr[1],xyr[2],xyr[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Undepress..
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_colour(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
		
	    // Left
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
	        // Draw Hilight 
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,false)
			
	        if(FF_pointer_input("MBLR") and opt[$"val"] > opt[$"val_mn"])
	            iterator_action(cmp,-1)
			
	    }
		
	    // Right
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
	        // Draw Hilight
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,false)
			
	        if(FF_pointer_input("MBLR") and opt[$"val"] < opt[$"val_mx"])
	            iterator_action(cmp,1)
			
	    }
		
	#endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = string_capital_all(opt[$"str"])
	    var txtx = (((xyr[0]-xyl[2])/2)+xyl[2])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = (cmp.xy[2]-cmp_h)-(cmp.xy[0]+cmp_h)
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

// Fit by measured font dimensions. Ordinary labels only shrink; opt-in
// headings may grow to occupy a chosen fraction of their available height.
function FF_label_fit_scale(_width,_height,_text_width,_text_height,_fill=false,_height_fraction=1) {
    var _scale=min(max(1,_width)/max(1,_text_width),
        max(1,_height*clamp(_height_fraction,0.01,1))/max(1,_text_height));
    return _fill ? _scale : min(1,_scale);
}

function label_draw(cmp) {
    var _old_font=draw_get_font();
    if(!is_undefined(cmp[$"font"])) draw_set_font(cmp.font);
	
	#region Params
		
		
	#endregion
	
	#region Text
		
	    // Init
	    draw_set_halign(cmp[$"hvalign"][0])
	    draw_set_valign(cmp[$"hvalign"][1])
	    var txt = cmp[$"str"]
	    var txtx = cmp.xy[0]                            // Init as fa_left
	    var txty = lerp(cmp.xy[1],cmp.xy[3],0.5)    // Init as fa_center
		
	    // Adjust middle/right align
	    if(cmp[$"hvalign"][0] == fa_middle or cmp[$"hvalign"][0] == fa_center)
	        txtx = lerp(cmp.xy[0],cmp.xy[2],0.5)
	    else if(cmp[$"hvalign"][0] == fa_right) txtx = cmp.xy[2]
		
	    // Adjust top/bottom align
	    if(cmp[$"hvalign"][1] == fa_top) txty = cmp.xy[1]
	    else if(cmp[$"hvalign"][1] == fa_bottom) txty = cmp.xy[3]
		
	    if(cmp[$"fit_text"] == true) {
            var _fraction=is_real(cmp[$"fit_text_height_fraction"]) ? cmp.fit_text_height_fraction : 1;
            var scl=FF_label_fit_scale(cmp.w_mx,cmp.xy[3]-cmp.xy[1],string_width(txt),string_height(txt),cmp[$"fit_text_fill"]==true,_fraction);
            FF_theme_text_fitted(txtx,txty,txt,scl,cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
        } else if(string_width_ext(txt,global.ff.FF.margin.STR_H,cmp[$"w_mx"]) < cmp[$"w_mx"])
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,cmp[$"w_mx"],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
		
	    /*
	    // Set Bounds if Able
	    cmp[$"bound"] = [noone,noone,noone,noone]
	    if(cmp[$"hvalign"][0] == fa_left) {
        
	        cmp[$"bound"][2] = cmp.xy[0] + string_width_ext(txt,global.ff.FF.margin.STR_H,cmp[$"w_mx"]) + global.ff.FF.margin.STR_H
        
	    }
	    */
		
	#endregion
	
	// in_btn does not apply to labels
	draw_set_font(_old_font);
	return false
	
}

function multi_field_draw(cmp) {
	
	#region Params & CFGs
		
	    var cStr = cmp[$"str_cfg"]
	    var crt = cmp[$"carot_cfg"]
		
	#endregion
	
	#region Text
		
	    #region Keyboard Input to String Config
			
	        // Init
	        var listy = ds_list_size(cStr[$"list_2d"])-1
	        var listx = ds_list_size(cStr[$"list_2d"][|listy])
			
	        if(cmp[$"selected"]) {
				
	            if(cStr[$"type"] == FF_input.num and keyboard_string != "-") {
	                cStr[$"str"] = string_num(keyboard_string)
	            } else if(cStr[$"type"] == FF_input.posnum) {
	                cStr[$"str"] = string_posnum(keyboard_string)
	            } else if(cStr[$"type"] == FF_input.negnum and keyboard_string != "-") {
	                cStr[$"str"] = string_negnum(keyboard_string)
	            } else if(cStr[$"type"] == FF_input.alpha) {
	                cStr[$"str"] = string_alpha(keyboard_string)
	            } else if(cStr[$"type"] == FF_input.alphanum) {
	                cStr[$"str"] = string_alphanum(keyboard_string)
	            } else cStr[$"str"] = keyboard_string
				
	            if(global.ff.FF.caps_lock) cStr[$"str"] = string_upper(cStr[$"str"])
	            keyboard_string = string_char_at(cStr[$"str"],0)
				
	            // Add to list
	            if(keyboard_string != "") {
					
	                if(crt[$"carot_end"]) cStr[$"list_2d"][|listy][|listx] = keyboard_string
	                else {
						
	                    if(cmp[$"overwrite"]) {
							
	                        cStr[$"list_2d"][|crt[$"yy"]][|crt[$"xx"]+1] = keyboard_string
	                        crt[$"xx"] += 1
							
	                    } else {
							
	                        ds_list_insert(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"]+1,keyboard_string)
	                        crt[$"xx"] += 1
							
	                    }
						
	                }
					
	                keyboard_string = ""
					
	            }
				
	            if(global.ff.FF.key_enter_p) {
					
	                if(crt[$"carot_end"]) {
						
	                    ds_list_add(cStr[$"list_2d"],FF_list_create())
	                    keyboard_string = ""
	                    cStr[$"str"] = ""
	                    crt[$"yy"] += 1
	                    crt[$"xx"] = -1
						
	                } else {
						
	                    ds_list_insert(cStr[$"list_2d"],crt[$"yy"]+1,list_split(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"]+1,true))
	                    keyboard_string = ""
	                    cStr[$"str"] = ""
	                    crt[$"yy"] += 1
	                    crt[$"xx"] = -1
						
	                }
					
	            } else if(global.ff.FF.key_back_p) {
					
	                if(crt[$"carot_end"]) { // End of Text
						
	                    if(!ds_list_empty(cStr[$"list_2d"][|listy]))
	                        ds_list_delete(cStr[$"list_2d"][|listy],listx-1) // Delete prv char
	                    else if(ds_list_empty(cStr[$"list_2d"][|listy]) and listy > 0) {
							
	                        // Get end xx of last line
	                        var listx2 = ds_list_size(cStr[$"list_2d"][|listy-1])
							
	                        // Destroy line/list
	                        FF_list_destroy(cStr[$"list_2d"][|listy])
	                        ds_list_delete(cStr[$"list_2d"],listy)
							
	                    }
						
	                } else { // Not end of Text
						
	                    if(crt[$"xx"] > -1) {
							
	                        // Delete Prv Char
	                        ds_list_delete(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"])
	                        crt[$"xx"] -= 1
							
	                     } else if(crt[$"yy"] > 0) {
							
	                        // Get end xx of last line before joining
	                        var listx2 = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]-1])-1
							
	                        // Join line to previous
	                        list_join(cStr[$"list_2d"][|crt[$"yy"]],cStr[$"list_2d"][|crt[$"yy"]-1],noone,true)
	                        ds_list_delete(cStr[$"list_2d"],crt[$"yy"])
	                        crt[$"yy"] -= 1
	                        crt[$"xx"] = listx2
	                        listy -= 1
							
	                    }
						
	                }
					
	            } else if(global.ff.FF.key_heldi > room_speed/2) {
					
	                #region Repeat Input Logic
						
	                    if(global.ff.FF.key_heldi < room_speed*2.5) {
							
	                        if(global.ff.FF.key_back and global.ff.FF.runtime_frame%5 == 0) {
								
	                            if(crt[$"carot_end"]) { // End of Text
									
	                                if(!ds_list_empty(cStr[$"list_2d"][|listy]))
	                                    ds_list_delete(cStr[$"list_2d"][|listy],listx-1) // Delete prv char
	                                else if(ds_list_empty(cStr[$"list_2d"][|listy]) and listy > 0) {
										
	                                    // Get end xx of last line
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|listy-1])
										
	                                    // Destroy line/list
	                                    FF_list_destroy(cStr[$"list_2d"][|listy])
	                                    ds_list_delete(cStr[$"list_2d"],listy)
										
	                                }
									
	                            } else { // Not end of Text
									
	                                if(crt[$"xx"] > -1) {
										
	                                    // Delete Prv Char
	                                    ds_list_delete(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"])
	                                    crt[$"xx"] -= 1
										
	                                 } else if(crt[$"yy"] > 0) {
										
	                                    // Get end xx of last line before joining
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]-1])-1
										
	                                    // Join line to previous
	                                    list_join(cStr[$"list_2d"][|crt[$"yy"]],cStr[$"list_2d"][|crt[$"yy"]-1],noone,true)
	                                    ds_list_delete(cStr[$"list_2d"],crt[$"yy"])
	                                    crt[$"yy"] -= 1
	                                    crt[$"xx"] = listx2
	                                    listy -= 1
										
	                                }
									
	                            }
								
	                        }
							
	                        if(global.ff.FF.key_enter and global.ff.FF.runtime_frame%5 == 0) {
								
	                            if(crt[$"carot_end"]) {
									
	                                ds_list_add(cStr[$"list_2d"],FF_list_create())
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            } else {
									
	                                ds_list_insert(cStr[$"list_2d"],crt[$"yy"]+1,list_split(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"]+1,true))
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            }
								
	                        }
							
	                    } else if (global.ff.FF.key_heldi < room_speed*5) {
							
	                        if(global.ff.FF.key_back and global.ff.FF.runtime_frame%2 == 0) {
								
	                            if(crt[$"carot_end"]) { // End of Text
									
	                                if(!ds_list_empty(cStr[$"list_2d"][|listy]))
	                                    ds_list_delete(cStr[$"list_2d"][|listy],listx-1) // Delete prv char
	                                else if(ds_list_empty(cStr[$"list_2d"][|listy]) and listy > 0) {
										
	                                    // Get end xx of last line
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|listy-1])
										
	                                    // Destroy line/list
	                                    FF_list_destroy(cStr[$"list_2d"][|listy])
	                                    ds_list_delete(cStr[$"list_2d"],listy)
										
	                                }
									
	                            } else { // Not end of Text
									
	                                if(crt[$"xx"] > -1) {
										
	                                    // Delete Prv Char
	                                    ds_list_delete(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"])
	                                    crt[$"xx"] -= 1
										
	                                 } else if(crt[$"yy"] > 0) {
										
	                                    // Get end xx of last line before joining
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]-1])-1
										
	                                    // Join line to previous
	                                    list_join(cStr[$"list_2d"][|crt[$"yy"]],cStr[$"list_2d"][|crt[$"yy"]-1],noone,true)
	                                    ds_list_delete(cStr[$"list_2d"],crt[$"yy"])
	                                    crt[$"yy"] -= 1
	                                    crt[$"xx"] = listx2
	                                    listy -= 1
										
	                                }
									
	                            }
								
	                        }
							
	                        if(global.ff.FF.key_enter and global.ff.FF.runtime_frame%2 == 0) {
								
	                            if(crt[$"carot_end"]) {
									
	                                ds_list_add(cStr[$"list_2d"],FF_list_create())
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            } else {
									
	                                ds_list_insert(cStr[$"list_2d"],crt[$"yy"]+1,list_split(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"]+1,true))
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            }
								
	                        }
							
	                    } else {
							
	                        if(global.ff.FF.key_back) {
								
	                            if(crt[$"carot_end"]) { // End of Text
									
	                                if(!ds_list_empty(cStr[$"list_2d"][|listy]))
	                                    ds_list_delete(cStr[$"list_2d"][|listy],listx-1) // Delete prv char
	                                else if(ds_list_empty(cStr[$"list_2d"][|listy]) and listy > 0) {
										
	                                    // Get end xx of last line
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|listy-1])
										
	                                    // Destroy line/list
	                                    FF_list_destroy(cStr[$"list_2d"][|listy])
	                                    ds_list_delete(cStr[$"list_2d"],listy)
										
	                                }
									
	                            } else { // Not end of Text
									
	                                if(crt[$"xx"] > -1) {
										
	                                    // Delete Prv Char
	                                    ds_list_delete(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"])
	                                    crt[$"xx"] -= 1
										
	                                 } else if(crt[$"yy"] > 0) {
										
	                                    // Get end xx of last line before joining
	                                    var listx2 = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]-1])-1
										
	                                    // Join line to previous
	                                    list_join(cStr[$"list_2d"][|crt[$"yy"]],cStr[$"list_2d"][|crt[$"yy"]-1],noone,true)
	                                    ds_list_delete(cStr[$"list_2d"],crt[$"yy"])
	                                    crt[$"yy"] -= 1
	                                    crt[$"xx"] = listx2
	                                    listy -= 1
										
	                                }
									
	                            }
								
	                        }
							
	                        if(global.ff.FF.key_enter) {
								
	                            if(crt[$"carot_end"]) {
									
	                                ds_list_add(cStr[$"list_2d"],FF_list_create())
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            } else {
									
	                                ds_list_insert(cStr[$"list_2d"],crt[$"yy"]+1,list_split(cStr[$"list_2d"][|crt[$"yy"]],crt[$"xx"]+1,true))
	                                keyboard_string = ""
	                                cStr[$"str"] = ""
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = -1
									
	                            }
								
	                        }
							
	                    }
						
	                #endregion
					
	            }
				
	        }
			
	    #endregion
		
	    #region Init Draw
			
	        var a
	        if(!cmp[$"active"]) a = cmp.fga/2
	        else a = cmp.fga
	        draw_set_halign(cStr[$"hvalign"][0])
	        draw_set_valign(cStr[$"hvalign"][1])
			
	    #endregion
		
	    #region Init Txt vars
			
	        // X/Y Init as Middle/Center
	        var txtx = ((cmp.xy[2]-cmp.xy[0])/2)
	        var txty = ((cmp.xy[3]-cmp.xy[1])/2)
			
	        // Otherwise Init XY according to alignment
	        if(cStr[$"hvalign"][0] == fa_left) txtx = cStr[$"marginx"]
	        else if(cStr[$"hvalign"][0] == fa_right) txtx = cmp[$"w"]-cStr[$"marginx"]
	        if(cStr[$"hvalign"][1] == fa_top) txty = cStr[$"marginy"]
	        else if(cStr[$"hvalign"][1] == fa_bottom) txty = cmp[$"h"]-cStr[$"marginy"]
			
	    #endregion
		
	    #region Setup Surface
			
	        // Doing this here so we can also draw carot to surface.
	        var w = cmp.xy[2] - cmp.xy[0]
	        var h = cmp.xy[3] - cmp.xy[1]
	        cmp[$"surf_wh"] = [w-1,h-1]
	        cmp[$"surf_id"] = variable_struct_names_count(global.ff.FF.surface_map)
	        global.ff.FF.surface_map[$string(cmp[$"surf_id"])] = surface_create(cmp[$"surf_wh"][0],cmp[$"surf_wh"][1])
	        surface_set_target(global.ff.FF.surface_map[$string(cmp[$"surf_id"])])
	        cmp[$"surf_xy"] = [cmp.xy[0]+1,cmp.xy[1]+1]
	        global.ff.FF.surface_xy = cmp[$"surf_xy"]
			
	    #endregion
		
	    #region Draw Body
			
	        // BG
	        draw_set_alpha(cmp[$"bga"])
	        FF_theme_rect(-1,-1,cmp[$"surf_wh"][0],cmp[$"surf_wh"][1],
	            cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
			
	        // Outline
	        if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	        else draw_set_alpha(cmp.fga)
	        FF_theme_rect(0,0,cmp[$"surf_wh"][0]-1,cmp[$"surf_wh"][1]-1,
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
			
	    #endregion
		
	    #region Parse String Config
			
	        // Init Y Loop
	        var txtw = (cmp.xy[2]-cmp.xy[0])-(cStr[$"marginx"]*2)
	        var txth = (cmp.xy[3]-cmp.xy[1])-(cStr[$"marginy"]*2)
	        var lh = ds_list_size(cStr[$"list_2d"])
	        crt[$"yy"] = clamp(crt[$"yy"],0,lh-1)   // clamp carot yy
	        var yy = txty
	        var line_all = ""
	        var line = ""
	        var word = ""
	        var ls = 0
	        for(var iy = 0; iy < lh; iy++) {
				
	            // Init X Loop
	            if(iy > 0) line += global.ff.FF.line_break
	            var lw = ds_list_size(cStr[$"list_2d"][|iy])
	            if(iy == crt[$"yy"]) crt[$"xx"] = clamp(crt[$"xx"],-1,lw-1)
	            var xx = txtx
	            for(var ix = -1; ix < lw; ix++) {
					
	                if(ix > -1) {
						
	                    // Init
	                    var c = cStr[$"list_2d"][|iy][|ix]
						
	                    if(string_width(word)+string_width(c) >= txtw) {
							
	                        // Wrap/Next Line
	                        ls += 1
	                        line_all += word
	                        if(iy < lh-1) ds_list_insert(cStr[$"list_2d"][|iy+1],0,c)
	                        else ds_list_add(cStr[$"list_2d"],list_split(cStr[$"list_2d"][|iy],ix,true))
	                        word = c
	                        if(crt[$"xx"] >= lw-1) {
	                            crt[$"yy"] += 1
	                            crt[$"xx"] = 0
	                        }
	                        yy += global.ff.FF.margin.STR_H
	                        xx = txtx
							
	                    } else if(c = " ") {
							
	                        line += word + c
	                        word = ""
							
	                    } else word += c
						
	                    if(string_width(line)+string_width(word) >= txtw and ix == lw-1) {
							
	                        // Wrap/Next Line
	                        // Init
	                        var totx_len = string_length(line) + string_length(word)
	                        var linex_len = string_length(line)
	                        var wordx_len = string_length(word)
							
	                        if(crt[$"carot_end"] and crt[$"yy"] == iy) {
								
	                            ls += 1
	                            line_all += line
	                            var nl = list_split(cStr[$"list_2d"][|iy],ix-(wordx_len-1),true)
	                            ds_list_add(cStr[$"list_2d"],nl)
	                            iy += 1
	                            line = ""
	                            crt[$"yy"] += 1
	                            crt[$"xx"] = string_length(word)-1
	                            yy += global.ff.FF.margin.STR_H
	                            xx = txtx+string_width(word)
								
	                        } else {
								
	                            var lineSelf = list_extract_string(cStr[$"list_2d"][|iy])
	                            var word_cnt = string_word_count(lineSelf)
	                            var extract = string_extract_word(lineSelf,word_cnt-1,false)
	                            var lastWord = extract[0]
	                            var ws = extract[1]
	                            wordx_len = string_length(lastWord)-1
	                            var lead_len = string_length(ws[0])
	                            var trail_len = string_length(ws[1])
								
	                            if(iy < lh-1) {
									
	                                var nl = list_split(cStr[$"list_2d"][|iy],ix-(wordx_len+trail_len),true)
	                                list_join(nl,cStr[$"list_2d"][|iy+1],0,true)
									
	                            } else {
									
	                                ls += 1
	                                ds_list_add(cStr[$"list_2d"],list_split(cStr[$"list_2d"][|iy],ix-(wordx_len+trail_len),true))
									
	                            }
								
	                            if(crt[$"xx"]+1 >= lw-1) {
									
	                                line_all += line
	                                iy += 1
	                                crt[$"yy"] += 1
	                                crt[$"xx"] = wordx_len
	                                yy += global.ff.FF.margin.STR_H
	                                xx = txtx+string_width(lastWord)
									
	                            }
								
	                            line = list_extract_string(cStr[$"list_2d"][|iy])
								
	                        }
							
	                    } else xx += string_width(cStr[$"list_2d"][|iy][|ix])
						
	                }
					
	                #region Carot
						
	                    if(!crt[$"carot_end"]) {
							
	                        // Normal Text (TOP LEFT TO BOTTOM RIGHT)
	                        if((cStr[$"hvalign"][0] == fa_top)
	                            and (cStr[$"hvalign"][1] = fa_left)
	                            and cmp[$"selected"] and cmp[$"active"]
	                            and iy == crt[$"yy"] and ix == crt[$"xx"]) {
								
	                            crt[$"xy"] = []
	                            crt[$"xy"][0] = xx+1
	                            crt[$"xy"][1] = yy+cmp[$"scrolly"]+3
	                            crt[$"xy"][2] = crt[$"xy"][0]+(global.ff.FF.margin.STR_W*1.2)
	                            crt[$"xy"][3] = crt[$"xy"][1]+(global.ff.FF.margin.STR_H*.8)
	                            var cxy = crt[$"xy"]
								
	                            #region Scroll to Carot on key press
									
	                                var bot_dlt =  abs(cmp[$"h"]-crt[$"xy"][3])
	                                var top_dlt = abs(crt[$"xy"][1])
	                                if(cmp[$"selected"])
	                                    if(crt[$"xy"][3] >= cmp[$"h"])
	                                        cmp[$"scrolly"] -= bot_dlt+(global.ff.FF.margin.STR_H*.5)
	                                    else if(crt[$"xy"][1] <= 0)
	                                        cmp[$"scrolly"] += top_dlt+(global.ff.FF.margin.STR_H*.5)
									
	                            #endregion
								
	                            if(global.ff.FF.runtime_frame > room_speed*.34 or keyboard_check(vk_anykey)) {
									
	                                FF_theme_rect(cxy[0],cxy[1],cxy[2],cxy[3],cmp.fgc[0],
	                                    cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp[$"overwrite"])
									
	                            }
								
	                        }
							
	                    } else if(iy == lh-1 and ix == lw-1) {
							
	                        // Update carot xx yy to end..
	                        crt[$"yy"] = iy
	                        crt[$"xx"] = ix
							
	                    }
						
	                #endregion
					
	                if(global.ff.FF.debug_text_input and iy == crt[$"yy"] and ix == crt[$"xx"]) {
						
	                    trace("Line : " + line)
	                    trace("Word : " + word)
	                    trace("Char : " + c)
	                    trace(list_to_array(cStr[$"list_2d"][|iy]))
	                    trace("")
	                    trace("h: " + lh)
	                    trace("w: " + lw)
	                    trace("yy:" + crt[$"yy"])
	                    trace("xx: " + crt[$"xx"])
	                    trace("nxt: " + cStr[$"list_2d"][|crt[$"yy"]][|crt[$"xx"]+1])
	                    trace("prv: " + cStr[$"list_2d"][|crt[$"yy"]][|crt[$"xx"]])
	                    trace("")
						
	                }
					
	            }
				
	            #region Carot
					
	                if(crt[$"carot_end"]) {
						
	                    // Normal Text (TOP LEFT TO BOTTOM RIGHT)
	                    if((cStr[$"hvalign"][0] == fa_top)
	                        and (cStr[$"hvalign"][1] = fa_left)
	                        and cmp[$"selected"] and cmp[$"active"]
	                        and iy == lh-1) {
							
	                        if(global.ff.FF.debug_text_input and iy == crt[$"yy"]) trace("CAROT END")
							
	                        crt[$"xy"] = []
	                        crt[$"xy"][0] = xx+1
	                        crt[$"xy"][1] = yy+cmp[$"scrolly"]+3
	                        crt[$"xy"][2] = crt[$"xy"][0]+(global.ff.FF.margin.STR_W*1.2)
	                        crt[$"xy"][3] = crt[$"xy"][1]+(global.ff.FF.margin.STR_H*.8)
	                        var cxy = crt[$"xy"]
							
	                        #region Scroll to Carot on key press
								
	                            var bot_dlt =  abs(cmp[$"h"]-crt[$"xy"][3])
	                            var top_dlt = abs(crt[$"xy"][1])
	                            if(cmp[$"selected"])
	                                if(crt[$"xy"][3] >= cmp[$"h"])
	                                    cmp[$"scrolly"] -= bot_dlt+(global.ff.FF.margin.STR_H*.5)
	                                else if(crt[$"xy"][1] <= 0)
	                                    cmp[$"scrolly"] += top_dlt+(global.ff.FF.margin.STR_H*.5)
								
	                        #endregion
							
	                        if(global.ff.FF.runtime_frame > room_speed*.34 or keyboard_check(vk_anykey)) {
								
	                            FF_theme_rect(cxy[0],cxy[1],cxy[2],cxy[3],cmp.fgc[0],
	                                cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp[$"overwrite"])
								
	                        }
							
	                    }
						
	                }
					
	            #endregion
				
	            // Next line
	            if(iy < lh) {
					
	                // Wrap/Next Line
	                ls += 1
	                line_all += line + word
	                line = ""
	                word = ""
	                yy += global.ff.FF.margin.STR_H
	                xx = txtx
					
	            }
				
	        }
			
	        if(global.ff.FF.debug_text_input_all) {
				
	            trace("All:")
	            for(var i = 0; i < ds_list_size(cStr[$"list_2d"]); i++)
	                trace(list_to_array(cStr[$"list_2d"][|i]))
	            trace("")
				
	        }
			
	    #endregion
		
	    #region Draw Text to Surface
			
	        // Draw text to surface
	        gpu_set_colorwriteenable(true,true,true,false)
	        //draw_text_ext_transformed_color(txtx,txty+cmp[$"scrolly"],line_all+word,global.ff.FF.margin.STR_H,cmp[$"w"],1,1,0,
	        //    cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],1)
	        FF_theme_text_transformed(txtx,txty+cmp[$"scrolly"],line_all+word,1,1,0,
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],1)
	        gpu_set_colorwriteenable(true,true,true,true)
			
	    #endregion
		
	    #region Draw/Reset Surface
			
	        // Draw Surface and Reset
	        surface_reset_target()
	        draw_set_alpha(1)
	        draw_surface(global.ff.FF.surface_map[$string(cmp[$"surf_id"])],global.ff.FF.surface_xy[0],global.ff.FF.surface_xy[1]+1)
	        global.ff.FF.surface_xy = [0,0]
			
	    #endregion
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and (!global.ff.FF.frame.menu_override or global.ff.FF.frame.component_focus == cmp) and !cmp[$"override"]) {
			
	        // Set Beam Cursor
	        window_set_cursor(cr_beam)
			
	        // Draw Hilight
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.0625)
	        else draw_set_alpha(cmp.fga*.125)
	        if(!cmp[$"selected"]) FF_theme_rect(cmp.xy[0],cmp.xy[1],
	            cmp.xy[2],cmp.xy[3],cmp.fgc[0],cmp.fgc[1],
	            cmp.fgc[2],cmp.fgc[3],false)
			
	        if(cmp[$"scroll"]) {
				
	            if(FF_pointer_input("MWU"))
	                if(global.ff.FF.key_shift) cmp[$"scrolly"] += global.ff.FF.margin.STR_H*2
	                else cmp[$"scrolly"] += global.ff.FF.margin.STR_H
	            else if(FF_pointer_input("MWD"))
	                if(global.ff.FF.key_shift) cmp[$"scrolly"] -= global.ff.FF.margin.STR_H*2
	                else cmp[$"scrolly"] -= global.ff.FF.margin.STR_H
	            cmp[$"scrolly_mn"] = -(string_height(line_all))
	            cmp[$"scrolly"] = clamp(cmp[$"scrolly"],cmp[$"scrolly_mn"],cmp[$"scrolly_mx"])
				
	        }
			
	        if(FF_pointer_input("MBLR") and global.ff.FF.runtime_frame_delay == 0) {
				
	            cmp[$"selected"] = true
	            keyboard_string = ""
	            keyboard_string = cStr[$"str"]
	            crt[$"yy"] = ds_list_size(cStr[$"list_2d"])-1
	            crt[$"xx"] = ds_list_size((cStr[$"list_2d"][|crt[$"yy"]]))-1
	            global.ff.FF.frame.component_focus = cmp
	            global.ff.FF.frame.menu_override = true
				
	        }
			
	    } else {
			
	        // Set Default Cursor
	        window_set_cursor(cr_default)
			
	        in_cmp = false
			
	        if(FF_pointer_input("MBLR") and cmp[$"selected"]) {
				
	            cmp[$"selected"] = false
	            keyboard_string = ""
	            global.ff.FF.frame.menu_override = false
	            global.ff.FF.frame.component_focus = noone
	            global.ff.FF.runtime_frame_delay = 2
				
	        }
			
	    }
		
	#endregion
	
	#region Other Controls
		
	    if(cmp[$"selected"]) {
			
	        var l_cnt = [string_wrap_count(cStr[$"list_2d"][|crt[$"yy"]-1],txtw),
	            string_wrap_count(cStr[$"list_2d"][|crt[$"yy"]],txtw),
	            string_wrap_count(cStr[$"list_2d"][|crt[$"yy"]+1],txtw)]
	        var lw2 = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]])
	        var lh2 = ds_list_size(cStr[$"list_2d"])
			
	        if(global.ff.FF.key_arrow_p) {
				
	            if(global.ff.FF.key_up and crt[$"yy"] > 0) crt[$"yy"] -= 1
				
	            if(global.ff.FF.key_down and crt[$"yy"] < lh2-1) crt[$"yy"] += 1
				
	            if(global.ff.FF.key_left) {
					
	                if(crt[$"xx"] == -1 and crt[$"yy"] > 0) {
						
	                    crt[$"yy"] -= 1
	                    crt[$"xx"] = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]])-1
						
	                } else crt[$"xx"] -= 1
					
	            }
				
	            if(global.ff.FF.key_right) {
					
	                if(crt[$"xx"] == lw2-1 and crt[$"yy"] < lh2-1) {
						
	                    crt[$"yy"] += 1
	                    crt[$"xx"] = -1
						
	                } else if(crt[$"xx"] < lw2-1) crt[$"xx"] += 1
					
	            }
				
	        } else if(global.ff.FF.key_heldi > room_speed/2) {
				
	            #region Repeat Input Logic
					
	                if(global.ff.FF.key_heldi < room_speed*2.5) {
						
	                    if(global.ff.FF.key_up and global.ff.FF.runtime_frame%5 == 0 and crt[$"yy"] > 0) crt[$"yy"] -= 1
						
	                    if(global.ff.FF.key_down and global.ff.FF.runtime_frame%5 == 0 and crt[$"yy"] < lh2-1) crt[$"yy"] += 1
						
	                    if(global.ff.FF.key_left and global.ff.FF.runtime_frame%5 == 0) {
							
	                        if(crt[$"xx"] == -1 and crt[$"yy"] > 0) {
								
	                            crt[$"yy"] -= 1
	                            crt[$"xx"] = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]])-1
								
	                        } else crt[$"xx"] -= 1
							
	                    }
						
	                    if(global.ff.FF.key_right and global.ff.FF.runtime_frame%5 == 0) {
							
	                        if(crt[$"xx"] == lw2-1 and crt[$"yy"] < lh2-1) {
								
	                            crt[$"yy"] += 1
	                            crt[$"xx"] = -1
								
	                        } else if(crt[$"xx"] < lw2-1) crt[$"xx"] += 1
							
	                    }
						
	                } else if (global.ff.FF.key_heldi < room_speed*5) {
						
	                    if(global.ff.FF.key_up and global.ff.FF.runtime_frame%2 == 0 and crt[$"yy"] > 0) crt[$"yy"] -= 1
						
	                    if(global.ff.FF.key_down and global.ff.FF.runtime_frame%2 == 0 and crt[$"yy"] < lh2-1) crt[$"yy"] += 1
						
	                    if(global.ff.FF.key_left and global.ff.FF.runtime_frame%2 == 0) {
							
	                        if(crt[$"xx"] == -1 and crt[$"yy"] > 0) {
								
	                            crt[$"yy"] -= 1
	                            crt[$"xx"] = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]])-1
								
	                        } else crt[$"xx"] -= 1
							
	                    }
						
	                    if(global.ff.FF.key_right and global.ff.FF.runtime_frame%2 == 0) {
							
	                        if(crt[$"xx"] == lw2-1 and crt[$"yy"] < lh2-1) {
								
	                            crt[$"yy"] += 1
	                            crt[$"xx"] = -1
								
	                        } else if(crt[$"xx"] < lw2-1) crt[$"xx"] += 1
							
	                    }
						
	                } else {
						
	                    if(global.ff.FF.key_up and crt[$"yy"] > 0) crt[$"yy"] -= 1
						
	                    if(global.ff.FF.key_down and crt[$"yy"] < lh2-1) crt[$"yy"] += 1
						
	                    if(global.ff.FF.key_left) {
                        
	                        if(crt[$"xx"] == -1 and crt[$"yy"] > 0) {
								
	                            crt[$"yy"] -= 1
	                            crt[$"xx"] = ds_list_size(cStr[$"list_2d"][|crt[$"yy"]])-1
								
	                        } else crt[$"xx"] -= 1
							
	                    }
						
	                    if(global.ff.FF.key_right) {
							
	                        if(crt[$"xx"] == lw2-1 and crt[$"yy"] < lh2-1) {
								
	                            crt[$"yy"] += 1
	                            crt[$"xx"] = -1
								
	                        } else if(crt[$"xx"] < lw2-1) crt[$"xx"] += 1
							
	                    }
						
	                }
					
	            #endregion
				
	        }
			
	        // Toggle Carot End
	        if(crt[$"yy"] == lh-1 and crt[$"xx"] == lw-1) crt[$"carot_end"] = true
	        else crt[$"carot_end"] = false
			
	        // Toggle Overwrite (Insert)
	        if(global.ff.FF.key_insert_p) cmp[$"overwrite"] = !cmp[$"overwrite"]
			
	    }
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function picker_draw(cmp) {
	
	#region Params&CFG
		
	    var opt = cmp[$"opt_cfg"]
		
	#endregion
	
	// Calc Inits
	var cmp_h = cmp.xy[3] - cmp.xy[1]
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0]+cmp_h,cmp.xy[1],cmp.xy[2]-cmp_h,cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Draw Arrows
		
	    // Inits
	    var asz = round(cmp_h*.25) // Arrow Size
	    // Left
	    var xyl
	    xyl[0] = cmp.xy[0]
	    xyl[1] = cmp.xy[1]
	    xyl[2] = cmp.xy[0]+cmp_h
	    xyl[3] = cmp.xy[3]
	    var lx = xyl[0]+((xyl[2]-xyl[0])/2)
	    var ly = xyl[1]+((xyl[3]-xyl[1])/2)
	    // Right
	    var xyr
	    xyr[0] = cmp.xy[2]-cmp_h
	    xyr[1] = cmp.xy[1]
	    xyr[2] = cmp.xy[2]
	    xyr[3] = cmp.xy[3]
	    var rx = xyr[0]+((xyr[2]-xyr[0])/2)
	    var ry = xyr[1]+((xyr[3]-xyr[1])/2)
		
	    // Left (Depress/Unpress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Left
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyl[0],xyl[1],xyl[2],xyl[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_color(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,true)
		
	    // Right (Depress/Unpress Check)
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"])
	        if(FF_pointer_input("MBL") and array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
		
	    // Right
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect_part(xyr[0],xyr[1],xyr[2],xyr[3],cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false,cmp.xy)
		
	    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	    // Arrow
	    draw_set_colour(cmp.fgc[0])
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
		
	    // Left
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyl[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyl[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyl[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyl[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
			
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyl[0],xyl[1],xyl[2],xyl[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(lx-asz,ly,lx+asz,ly+asz,lx+asz,ly-asz,false)
			
	        if(FF_pointer_input("MBLR")) {
				
	            if(opt[$"val"] > 0) opt[$"val"] -= 1
	            else opt[$"val"] = array_length_1d(opt[$"arr"])-1
				
	        }
			
	    }
		
	    // Right
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xyr[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xyr[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xyr[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xyr[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
			
	        // Draw
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.05)
	        else draw_set_alpha(cmp.fga*.125)
	        FF_theme_rect(xyr[0],xyr[1],xyr[2],xyr[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Arrow
	        draw_set_colour(cmp.fgc[0])
	        if(FF_pointer_input("MBL")) draw_set_alpha(cmp.fga*.5)
	        else draw_set_alpha(cmp.fga)
	        draw_triangle(rx+asz,ry,rx-asz,ry+asz,rx-asz,ry-asz,false)
			
	        if(FF_pointer_input("MBLR")) {
				
	            if(opt[$"val"] < array_length_1d(opt[$"arr"])-1)
	                opt[$"val"] += 1
	            else opt[$"val"] = 0
				
	        }
			
	    }
		
	#endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_center)
	    var txt = string_capital_all(opt[$"arr"][opt[$"val"]].str)
	    var txtx = (((cmp.xy[2]-cmp.xy[0])/2)+cmp.xy[0])
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = (cmp.xy[2]-cmp_h)-(cmp.xy[0]+cmp_h)
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function preview_draw(cmp) {
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
			// UNUSED
			
	    } else in_cmp = false
		
	#endregion
	
	#region Reference
        var ref = cmp[$"ref"]
        if(ref != noone and FF_has_callback(cmp[$"on_draw"])) {
            var xx = lerp(cmp.xy[0],cmp.xy[2],0.5)
            var yy = lerp(cmp.xy[1],cmp.xy[3],0.5)
            cmp.on_draw(cmp,ref,xx,yy)
        }
    #endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_left)
	    draw_set_valign(fa_bottom)
	    var txt = cmp[$"str"]
	    var txtx = cmp.xy[0]
	    var txty = cmp.xy[1]-global.ff.FF.margin.SM
	    var txtw = cmp.xy[2]-cmp.xy[0]
	    if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	        FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function slider_draw(cmp) {
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // Track background uses BGC; the value fill uses FGC.
        draw_set_alpha(cmp.active ? cmp.bga : cmp.bga*0.5)
        FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
            cmp.bgc[0],cmp.bgc[1],cmp.bgc[2],cmp.bgc[3],false)
        // Outline (FG)
	    if(!cmp.active) draw_set_alpha(cmp.fga/2)
        else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	// Map the raw normalized position to the value range BEFORE rounding.
	// Rounding a 0..1 fraction to zero decimals made integer sliders binary.
	var runtime = global.ff.FF
	var span = cmp.val_mx-cmp.val_mn
	var width = max(1,cmp.xy[2]-cmp.xy[0])
	var mx = runtime.mouse_gui_x-runtime.surface_xy[0]
	var my = runtime.mouse_gui_y-runtime.surface_xy[1]
	var strict_press = (cmp[$"require_press"] == true)
	if(strict_press and (runtime.MBLP or !runtime.MBL and !runtime.MBLR)) cmp.press_owned = false
	var allowed = FF_component_pointer_here(cmp) and cmp.active and !runtime.frame.menu_override and !cmp.override
	var in_cmp = allowed and mx > cmp.xy[0]-runtime.margin.MD and mx < cmp.xy[2]+runtime.margin.MD
	    and my > cmp.xy[1]-runtime.margin.SM and my < cmp.xy[3]+runtime.margin.SM
	if(strict_press and in_cmp and FF_pointer_input("MBLP")) cmp.press_owned = true
	var editing = strict_press
	    ? (allowed and cmp.press_owned and (FF_pointer_input("MBL") or FF_pointer_input("MBLR")))
	    : (in_cmp and FF_pointer_input("MBL"))
	if(editing and span > 0) {
	    var ratio = clamp((mx-cmp.xy[0])/width,0,1)
	    var next_val = round2(cmp.val_mn+span*ratio,cmp.num_dec)
	    var snap = cmp[$"endpoint_snap"]
	    if(is_numeric(snap) and snap > 0) {
	        if(ratio <= snap) next_val = cmp.val_mn
	        else if(ratio >= 1-snap) next_val = cmp.val_mx
	    } else if(abs(next_val-round(next_val)) <= 0.05) next_val = round(next_val)
	    cmp.val = clamp(next_val,cmp.val_mn,cmp.val_mx)
	}
	var pct = span > 0 ? clamp((cmp.val-cmp.val_mn)/span,0,1) : 0
	var x2 = cmp.xy[0]+(cmp.xy[2]-cmp.xy[0])*pct
	draw_set_alpha(cmp.fga*(editing ? 0.34 : (in_cmp ? 0.5 : 0.75)))
	if(pct>0) FF_theme_rect_part(cmp.xy[0],cmp.xy[1],x2,cmp.xy[3],cmp.fgc[0],
        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false,cmp.xy)
	if((in_cmp or editing) and cmp[$"show_hover_value"]!=false) {
	    draw_set_halign(fa_middle)
	    draw_set_valign(fa_top)
	    FF_theme_text(x2,cmp.xy[3],string("{0}{1}",cmp.val,cmp.sym),
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],cmp.fga)
	}
	if(strict_press and runtime.MBLR) cmp.press_owned = false
	slider_action(cmp)

	#region Ticks
		
	    // 1/5s
	    if(!cmp[$"active"]) draw_set_alpha(cmp[$"bga"]/2)
	    else draw_set_alpha(cmp[$"bga"])
	    for(var i = 1; i < 20; i++) {
			
	        var tx = cmp.xy[0]+((cmp.xy[2]-cmp.xy[0])*(i*.05))
			
	        var ty = cmp.xy[3]
	        if(i == 10) ty -= global.ff.FF.margin.BG
	        else if(i%2 == 0) ty -= global.ff.FF.margin.MD
	        else ty -= global.ff.FF.margin.SM
			
	        var tw = 1
	        if(i%10 == 0) tw = 2
			
	        if(ceil(x2) >= floor(tx)) draw_line_width_color(tx,cmp.xy[3],tx,ty,tw,cmp[$"bgc"][0],cmp[$"bgc"][2])
	        else draw_line_width_color(tx,cmp.xy[3],tx,ty,tw,cmp.fgc[0],cmp.fgc[2])
			
	    }
		
	#endregion
	
	#region Text
		
	    // Label
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_left)
	    draw_set_valign(fa_bottom)
	    var l_str = string("{0} : {1}{2}", cmp[$"str"],cmp[$"val"],cmp[$"sym"])
	    FF_theme_text(cmp.xy[0],cmp.xy[1],l_str,cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	    // Min Value
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_right)
	    draw_set_valign(fa_center)
	    FF_theme_text(cmp.xy[0]-global.ff.FF.margin.STR_H,cmp.xy[1]+((cmp.xy[3]-cmp.xy[1])/2),
	        string("{0}{1}",cmp[$"val_mn"],cmp[$"sym"]),cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	    // Max Value
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_left)
	    draw_set_valign(fa_center)
	    FF_theme_text(cmp.xy[2]+global.ff.FF.margin.STR_H,cmp.xy[1]+((cmp.xy[3]-cmp.xy[1])/2),
	        string("{0}{1}",cmp[$"val_mx"],cmp[$"sym"]),cmp.fgc[0],
	        cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function slot_grid_draw(cmp) {
    var _slot_palette=FF_theme_surface_palette(global.ff.FF.frame.drawing_frame,cmp.bga,cmp.fga);
    var _normal_ink=FF_theme_surface_text(_slot_palette.bgc,_slot_palette.fgc);
    var _pressed_ink=FF_theme_surface_text(FF_theme_pressed_colors(_slot_palette.bgc),_slot_palette.fgc);
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    if(cmp[$"bg"]) {
			
	        draw_set_alpha(cmp[$"bga"])
	        FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	            cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
			
	    }
		
	    // Outline
	    if(cmp[$"fg"]) {
			
	        if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	        else draw_set_alpha(cmp.fga)
	        FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
			
	    }
		
	#endregion
	
	#region Init Grid Iteration
		
	    var mar = 4
	    var cols = ds_grid_width(cmp[$"grid"])
	    var rows = ds_grid_height(cmp[$"grid"])
	    var sw = cmp[$"w"]/cols
	    var sh = cmp[$"h"]/rows
	    if(cmp[$"scl_w"]) sh = sw
	    if(cmp[$"scl_h"]) sw = sh
	    var h_cnt = round(cmp[$"h"]/sh)
		
	#endregion
	
	#region Draw Slots
		
	    draw_set_alpha(1)
	    var scry = abs(cmp[$"scrolly"])
	    var ri = 0
	    for(var ir = scry; ir < rows; ir++) {
			
	        var traced = false
	        var row_iter = false
	        for(var ic = 0; ic < cols; ic++) {
				
	            #region Init
					
	                var ge = cmp[$"grid"][#ic,ir]
					
	                // Init Coordinates
	                var xy = []
	                xy[0] = (cmp.xy[0]+(sw*ic)) + mar
	                xy[1] = ((cmp.xy[1]+(sh*ir)) + mar) - (scry*sh)
	                xy[2] = (xy[0]+sw) - mar
	                xy[3] = (xy[1]+sh) - mar
					
	                // Ignore Blocks Outside
	                if(xy[3] > cmp.xy[3]
	                    or xy[1] < cmp.xy[1])
	                    break
					
	                // Row drawn? (Only counted once per row, regardless of columns)
	                if(!row_iter) {
						
	                    row_iter = true
	                    ri += 1
						
	                }
					
	            #endregion
				
	            #region Slot Size Adjustments
					
	                // Sometimes Edge slot margins might be a little off..
	                // Adjust Height
	                if(ir == scry)
	                    if(abs(cmp.xy[1]-xy[1]) < sh)
	                        xy[1] = cmp.xy[1]+mar
	                if(ri == h_cnt)
	                    if(abs(cmp.xy[3]-xy[3]) < sh)
	                        xy[3] = cmp.xy[3]-mar
					
	                // Adjust Width
	                if(ic == 0)
	                    if(abs(cmp.xy[0]-xy[0]) < sw)
	                        xy[0] = cmp.xy[0]+mar
	                if(ic == cols-1)
	                    if(abs(cmp.xy[2]-xy[2]) < sw)
	                        xy[2] = cmp.xy[2]-mar
					
	            #endregion
				
	            #region Draw Slot BG
					
	                var _slot_ink=_normal_ink;
                    if(cmp[$"bg"]) {
                        var _slot_bg=_slot_palette.bgc;
						
	                    if(FF_component_pointer_here(cmp) and cmp[$"active"] and !cmp[$"override"] and !global.ff.FF.frame.menu_override and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] >= xy[0] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] <= xy[2]
	                        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] >= xy[1] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] <= xy[3]) {
							
	                        if(((FF_pointer_input("MBL") and (ge[$"val"] != noone or ge[$"val_arr"] != noone))
	                            or (FF_pointer_input("MBR") and global.ff.FF.mouse_drag_list != noone))
	                            and true)
	                            { _slot_bg = FF_theme_pressed_colors(_slot_bg); _slot_ink=_pressed_ink; }
							
	                    }
						
	                    draw_set_alpha(_slot_palette.bga)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],
	                        _slot_bg[0],_slot_bg[1],_slot_bg[2],_slot_bg[3],false)
						
	                    
						
	                }
					
	            #endregion
				
	            #region Draw Slot Outline
					
	                if(cmp[$"fg"]) {
						
	                    if(!cmp[$"active"]) draw_set_alpha(_slot_palette.fga/2)
	                    else draw_set_alpha(_slot_palette.fga)
						
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],
	                        _slot_palette.fgc[0],_slot_palette.fgc[1],_slot_palette.fgc[2],_slot_palette.fgc[3],true)
						
	                }
					
	            #endregion
				
	            #region Draw Slot number
					
	                if(cmp[$"grid_nums"]) {
						
	                    draw_set_halign(fa_right)
	                    draw_set_valign(fa_bottom)
	                    var txtx = lerp(xy[0],xy[2],0.9)
	                    var txty = lerp(xy[1],xy[3],0.95)
	                    FF_theme_text(txtx,txty,1+(ir*cols)+ic,_slot_ink[0],_slot_ink[1],_slot_ink[2],_slot_ink[3],1)
						
	                }
					
	            #endregion
				
	            #region Draw Slot Content
					
	                if(ge[$"val"] != noone or ge[$"val_arr"] != noone) {
						
	                    // Slot Holds Something
	                    var a = 1
	                    draw_set_halign(fa_middle)
	                    draw_set_valign(fa_center)
	                    var ref = noone
	                    if(ge[$"val"] == noone) ref = ge[$"val_arr"][0][$"ref"]
	                    else ref = ge[$"val"][$"ref"]
	                    var txt = string(ref[$"str"])
	                    var txtx = lerp(xy[0],xy[2],0.5)
	                    var txty = lerp(xy[1],xy[3],0.5)
	                    var txtw = max(1,xy[2]-xy[0]-global.ff.FF.margin.SM*2)
                    // Fit long item names rather than silently hiding occupied slots.
                    var txth = max(1,xy[3]-xy[1]-global.ff.FF.margin.SM*2)
                    if(!FF_draw_item_sprite(ref,txtx,txty,txtw,txth,a)) {
                        var scl = min(1,txtw/max(1,string_width(txt)),txth/max(1,string_height(txt)))
                        FF_theme_text_transformed(txtx,txty,txt,scl,scl,0,_slot_ink[0],
                            _slot_ink[1],_slot_ink[2],_slot_ink[3],a)
                    }
						
	                    if(ge[$"val_arr"] != noone) {
							
	                        var sz = array_length_1d(ge[$"val_arr"])
	                        var lim = ge[$"val_arr"][0][$"ref"].stack_lim
							
	                        var a = 1
	                        draw_set_halign(fa_left)
	                        draw_set_valign(fa_top)
	                        var txt = string("{0}{1}{2}",sz,"/",lim)
	                        var txtx = xy[0]+global.ff.FF.margin.SM
	                        var txty = xy[1]+global.ff.FF.margin.SM
	                        var txtw = xy[2]-xy[0]
	                        var scl = min(1,max(1,txtw-global.ff.FF.margin.SM*2)/max(1,string_width(txt)))
                            FF_theme_text_transformed(txtx,txty,txt,scl,scl,0,_slot_ink[0],
                                _slot_ink[1],_slot_ink[2],_slot_ink[3],a)
							
	                    }
						
	                } else if(ge[$"type"] != noone) {
						
	                    // Slot Empty, but has paramaters
	                    // Slot Label
	                    if(!is_undefined(ge[$"type"].str)) {
							
	                        var a = 1
	                        draw_set_halign(fa_middle)
	                        draw_set_valign(fa_center)
	                        var txt = ge[$"type"].str
	                        var txtx = lerp(xy[0],xy[2],0.5)
	                        var txty = lerp(xy[1],xy[3],0.5)
	                        var txtw = xy[2]-xy[0]
	                        if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	                            FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,_slot_ink[0],
	                                _slot_ink[1],_slot_ink[2],_slot_ink[3],a)
							
	                    }
						
	                }
					
	            #endregion
				
	            // Mouse Inside Slot?
	            if(FF_component_pointer_here(cmp) and cmp[$"active"] and !cmp[$"override"] and !global.ff.FF.frame.menu_override and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] >= xy[0] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] <= xy[2]
	                and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] >= xy[1] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] <= xy[3]) {
					
	                #region Init Bools
						
	                    // Init - What is drag?
	                    var drag_is_empty = (global.ff.FF.mouse_drag_list == noone)
	                    var drag_is_single = (!drag_is_empty and (is_struct(global.ff.FF.mouse_drag_list) or !ds_exists(global.ff.FF.mouse_drag_list,ds_type_list)))
	                    var drag_is_stack = (!drag_is_single and !drag_is_empty)
						
	                    // Init - What is slot?
	                    var slot_is_empty = (ge[$"val"] == noone and ge[$"val_arr"] == noone)
	                    var slot_is_single = (ge[$"val"] != noone and ge[$"val_arr"] == noone)
	                    var slot_is_stack = (ge[$"val"] == noone and ge[$"val_arr"] != noone)
						
	                    // Init - What is ref?
	                    var drag_ref = noone
	                    var slot_ref = noone
	                    if(drag_is_single) drag_ref = global.ff.FF.mouse_drag_list[$"ref"]
	                    else if(drag_is_stack) drag_ref = global.ff.FF.mouse_drag_list[|0][$"ref"]
	                    if(slot_is_single) slot_ref = ge[$"val"][$"ref"]
	                    else if(slot_is_stack) slot_ref = ge[$"val_arr"][0][$"ref"]
						
	                    // Init - Types match?
	                    var slot_type_match = slot_drag_type_check(drag_ref,ge[$"type"])
						
	                    // Init - If slot and drag are not empty, do refs match?
	                    var slot_drag_match = noone
	                    if(drag_ref != noone and slot_ref != noone
	                        and drag_ref.uid == slot_ref.uid)
	                        slot_drag_match = true
	                    else if(drag_is_empty or slot_is_empty)
	                        slot_drag_match = true
	                    else slot_drag_match = false
						
	                    // Init if slot is stack..
	                    var slot_stack_give = noone
	                    var slot_stack_take = noone
	                    if(drag_is_empty or drag_is_stack) {
							
	                        var slot_stack_give = stack_can_take(ge)
	                        var slot_stack_take = stack_can_give(ge)
							
	                    }
						
	                #endregion
					
	                #region Draw Slot Hover Highlight
						
	                    if(FF_pointer_input("MBL") or FF_pointer_input("MBR")) draw_set_alpha(0.05)
	                    else draw_set_alpha(.125)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],_slot_palette.fgc[0],_slot_palette.fgc[1],_slot_palette.fgc[2],_slot_palette.fgc[3],false)
						
	                #endregion
					
	                #region Controls
						
	                    // Left click release, pick up
	                    if(FF_pointer_input("MBLR") and !slot_is_empty and slot_drag_match
	                        and slot_type_match) {
							
	                        #region Left Click (Pick Up/Add to Drag)
								
	                            // Pickup non-stack (val)
	                            if(slot_is_single and drag_is_empty) {
									
	                                global.ff.FF.mouse_drag_list = ge[$"val"]
	                                global.ff.FF.mouse_drag_source = ge
	                                ge[$"val"] = noone
									
	                            // Pickup stack (val_arr)
	                            } else if(slot_is_stack and slot_stack_give > 0) {
									
	                                // Create drag list if not yet
	                                if(drag_is_empty)
	                                    global.ff.FF.mouse_drag_list = FF_list_create()
									
	                                // Control key? Pick up half stack.
	                                if(global.ff.FF.key_control) {
										
	                                    var limit = ge[$"val_arr"][0][$"ref"].stack_lim*global.ff.FF.stack_pickup_multiplier
	                                    var sz = array_length_1d(ge[$"val_arr"])
										
	                                    repeat(max(1,round(slot_stack_give/2))) {
											
	                                        if(is_array(ge[$"val_arr"]) and array_length(ge[$"val_arr"]) > 0 and ds_list_size(global.ff.FF.mouse_drag_list) < limit) {
	                                            var pop_arr = FF_array_pop_front(ge[$"val_arr"])
	                                            ds_list_add(global.ff.FF.mouse_drag_list,pop_arr[0])
	                                            ge[$"val_arr"] = pop_arr[1]
	                                        } else break
											
	                                    }
									
	                                // Shift key, pick up whole stack (as much as possible)
	                                } else if(global.ff.FF.key_shift) {
										
	                                    var limit = ge[$"val_arr"][0][$"ref"].stack_lim*global.ff.FF.stack_pickup_multiplier
	                                    var sz = array_length_1d(ge[$"val_arr"])
										
										repeat(sz) {
											
	                                        if(is_array(ge[$"val_arr"]) and array_length(ge[$"val_arr"]) > 0 and ds_list_size(global.ff.FF.mouse_drag_list) < limit) {
	                                            var pop_arr = FF_array_pop_front(ge[$"val_arr"])
	                                            ds_list_add(global.ff.FF.mouse_drag_list,pop_arr[0])
	                                            ge[$"val_arr"] = pop_arr[1]
	                                        } else break
											
	                                    }
										
	                                // No key, pick up one
	                                } else {
										
	                                    var pop_arr = FF_array_pop_front(ge[$"val_arr"])
	                                    ds_list_add(global.ff.FF.mouse_drag_list, pop_arr[0])
	                                    ge[$"val_arr"] = pop_arr[1]
										
	                                    if(is_array(ge[$"val_arr"]) and array_length(ge[$"val_arr"]) == 0)
	                                        ge[$"val_arr"] = noone
										
	                                }
									
	                                // Destroy Drag List if empty; Set to noone
	                                if(ds_list_empty(global.ff.FF.mouse_drag_list)) {
										
	                                    FF_list_destroy(global.ff.FF.mouse_drag_list)
	                                    global.ff.FF.mouse_drag_list = noone
										
	                                }
									
	                            }
								
	                            global.ff.FF.runtime_frame_delay = 1
								
	                        #endregion
						
	                    // Right click, put down
	                    } else if(FF_pointer_input("MBRR") and !drag_is_empty and slot_drag_match
	                        and slot_type_match) {
							
	                        #region Right Click (Add to slot/Put down)
								
	                            // Put non-stack (val)
	                            if(slot_is_empty and drag_is_single) {
									
	                                ge[$"val"] = global.ff.FF.mouse_drag_list
	                                global.ff.FF.mouse_drag_list = noone
	                                global.ff.FF.mouse_drag_source = noone
	                                global.ff.FF.mouse_drag_destination = noone
									
	                            // Put stack (val_arr)
	                            } else if((!slot_is_single and slot_stack_take > 0)
	                                or slot_is_empty) {
									
	                                if(slot_is_empty) ge[$"val_arr"] = []
									
	                                // Control key? Put half stack.
	                                if(global.ff.FF.key_control) {
										
	                                    var limit = global.ff.FF.mouse_drag_list[|0][$"ref"].stack_lim
	                                    repeat(max(1,round(slot_stack_take/2))) {
											
	                                        var sz = array_length_1d(ge[$"val_arr"])
	                                        if(!ds_list_empty(global.ff.FF.mouse_drag_list) and sz < limit)
	                                            ge[$"val_arr"][array_length_1d(ge[$"val_arr"])] = list_pop(global.ff.FF.mouse_drag_list)
	                                        else break
											
	                                    }
										
	                                // Shift key, Put whole stack (as much as possible)
	                                } else if(global.ff.FF.key_shift) {
										
	                                    var limit = global.ff.FF.mouse_drag_list[|0][$"ref"].stack_lim
	                                    repeat(slot_stack_take) {
											
	                                        var sz = array_length_1d(ge[$"val_arr"])
	                                        if(!ds_list_empty(global.ff.FF.mouse_drag_list) and sz < limit)
	                                            ge[$"val_arr"][array_length_1d(ge[$"val_arr"])] = list_pop(global.ff.FF.mouse_drag_list)
	                                        else break
											
	                                    }
										
	                                // No key, put one
	                                } else ge[$"val_arr"][array_length_1d(ge[$"val_arr"])] = list_pop(global.ff.FF.mouse_drag_list)
									
	                                if(is_array(ge[$"val_arr"]) and array_length(ge[$"val_arr"]) == 0) ge[$"val_arr"] = noone
									
	                                // Destroy Drag List if empty; Set to noone
	                                if(ds_list_empty(global.ff.FF.mouse_drag_list)) {
										
	                                    FF_list_destroy(global.ff.FF.mouse_drag_list)
	                                    global.ff.FF.mouse_drag_list = noone
										
	                                }
									
	                            }
								
	                            global.ff.FF.runtime_frame_delay = 1
								
	                        #endregion
							
	                    // Nothing, Update drag destination
	                    } else if(global.ff.FF.mouse_drag_list != noone) {
							
	                        global.ff.FF.mouse_drag_destination = ge
							
	                    }
						
	                #endregion
					
	            }
				
	        }
			
	    }
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        if(cmp[$"scroll"]) {
				
	            // Do Scroll (Wheel up/down)
	            if(FF_pointer_input("MWU") ) cmp[$"scrolly"] += 1
	            else if(FF_pointer_input("MWD")) cmp[$"scrolly"] -= 1
	            cmp[$"scrolly"] = clamp(cmp[$"scrolly"],-rows+1,0)
				
	        }
			
	    } else in_cmp = false
		
	#endregion
	
	#region Text
		
	    if(cmp[$"str"] != noone and cmp[$"str"] != "") {
			
	        var a
	        if(!cmp[$"active"]) a = _slot_palette.fga/2
	        else a = _slot_palette.fga
	        draw_set_halign(fa_left)
	        draw_set_valign(fa_bottom)
	        var txt = cmp[$"str"]
	        var txtx = cmp.xy[0]
	        var txty = cmp.xy[1]-global.ff.FF.margin.SM
	        var txtw = cmp.xy[2]-cmp.xy[0]
	        if(string_width_ext(txt,global.ff.FF.margin.STR_H,txtw) < txtw)
	            FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,txtw,_slot_palette.fgc[0],
	                _slot_palette.fgc[1],_slot_palette.fgc[2],_slot_palette.fgc[3],a)
			
	    }
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function toggle_draw(cmp) {
	
	#region Params
		
		
	#endregion
	
	#region Draw Body
		
	    // BG
	    draw_set_alpha(cmp[$"bga"])
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic
		
	    var in_cmp = false // Used to return if mouse is inside button
        var runtime = global.ff.FF
        var strict_press = cmp[$"require_press"] == true
        if(strict_press and (runtime.MBLP or !runtime.MBL and !runtime.MBLR)) cmp.press_owned=false
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
			
	        in_cmp = true
            if(strict_press and FF_pointer_input("MBLP")) cmp.press_owned=true
			
	        // Draw
	        if(!cmp[$"state"]) {
				
	            if(FF_pointer_input("MBL")) {
					
	                // If Clicking..
	                draw_set_alpha(cmp.fga*.05)
					
	                // Depress..
	                if(array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                    cmp[$"bgc"] = FF_theme_pressed_colors(cmp[$"bgc"])
					
	            } else {
					
	                // If Unclicked..
	                draw_set_alpha(cmp.fga*.125)
					
	                // Undepress..
	                if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                    cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
					
	            }
				
	            // Draw FG
	            FF_theme_rect(cmp.xy[0],cmp.xy[1],cmp.xy[2],cmp.xy[3],
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
				
	        } else {
				
	            draw_set_alpha(cmp.fga)
	            if(FF_pointer_input("MBL")) {
					
	                // If Clicking..
	                // Depress..
	                if(array_equals(cmp.fgc,cmp[$"fgc_o"]))
	                    cmp.fgc = FF_theme_pressed_colors(cmp.fgc)
					
	            } else {
					
	                // If Unclicked..
	                // Undepress..
	                if(!array_equals(cmp.fgc,cmp[$"fgc_o"]))
	                    cmp.fgc = array_dupe(cmp.fgc,cmp[$"fgc_o"])
					
	            }
				
	            FF_theme_rect(cmp.xy[0]+global.ff.FF.margin.SM,cmp.xy[1]+global.ff.FF.margin.SM,cmp.xy[2]-global.ff.FF.margin.SM,cmp.xy[3]-global.ff.FF.margin.SM,
	                cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
				
	        }
			
	        // Do Action if Clicked on
	        if(FF_pointer_input("MBLR") and (!strict_press or cmp.press_owned)) { 
	            cmp[$"state"] = !cmp[$"state"]
	            toggle_action(cmp)
	        }
			
	    } else if(cmp[$"state"]) {
			
	        draw_set_alpha(cmp.fga)
	        FF_theme_rect(cmp.xy[0]+global.ff.FF.margin.SM,cmp.xy[1]+global.ff.FF.margin.SM,cmp.xy[2]-global.ff.FF.margin.SM,cmp.xy[3]-global.ff.FF.margin.SM,
	            cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],false)
			
	        // Undepress.. (BGC)
	        if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	            cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
			
	    } else if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"])) // Undepress..
	        cmp[$"bgc"] = array_dupe(cmp[$"bgc"],cmp[$"bgc_o"])
		
	    if(strict_press and runtime.MBLR) cmp.press_owned=false
        // Undepress.. (FGC)
	    if(!array_equals(cmp.fgc,cmp[$"fgc_o"]))
	        cmp.fgc = array_dupe(cmp.fgc,cmp[$"fgc_o"])
		
	#endregion
	
	#region Text
		
	    var a
	    if(!cmp[$"active"]) a = cmp.fga/2
	    else a = cmp.fga
	    draw_set_halign(fa_left)
	    draw_set_valign(fa_center)
	    var txt = cmp[$"str"]
	    var txtx = cmp.xy[2] + global.ff.FF.margin.MD
	    var txty = (((cmp.xy[3]-cmp.xy[1])/2)+cmp.xy[1])
	    var txtw = cmp[$"bound"][2]-txtx
	    // Long labels must remain visible within their allocated layout width.
	    if(!is_undefined(txt) and txt != noone and txt != "" and txtw > 0) {
	        var scl = min(1,txtw/max(1,string_width(txt)),max(1,cmp.xy[3]-cmp.xy[1])/max(1,string_height(txt)))
	        FF_theme_text_transformed(txtx,txty,txt,scl,scl,0,cmp.fgc[0],
	            cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],a)
	    }
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function vert_bar_draw(cmp) {
	
	#region Params
		
			
	#endregion
	
	#region Draw Outline
		
	    // Outline
	    if(!cmp[$"active"]) draw_set_alpha(cmp.fga/2)
	    else draw_set_alpha(cmp.fga)
	    FF_theme_rect(cmp.xy[0]-2,cmp.xy[1]-2,cmp.xy[2]+2,cmp.xy[3]+2,
	        cmp.fgc[0],cmp.fgc[1],cmp.fgc[2],cmp.fgc[3],true)
		
	#endregion
	
	#region Interaction/Hilight Logic / Draw Body
		
	    // Init H Calc
	    var h_pct = 1
	    var h = (cmp.xy[3] - cmp.xy[1])*h_pct
	    if(cmp[$"val_arr"] != noone) {
			
	        var val_map = map_val_arr(cmp[$"val_arr"])
			
	        h_pct = pct(val_map[$"val"],val_map[$"val_mn"],val_map[$"val_mx"])
	        h = (cmp.xy[3] - cmp.xy[1])*h_pct
			
			
	    }
		
	    var in_cmp = true // Used to return if mouse is inside button
	    if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp.xy[0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp.xy[2]+global.ff.FF.margin.SM
	        and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp.xy[1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp.xy[3]+global.ff.FF.margin.SM
	        and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
            
	        // BG
	        draw_set_alpha(cmp[$"bga"]*.8)
	        FF_theme_rect(cmp.xy[0],cmp.xy[3]-h,cmp.xy[2],cmp.xy[3],
	            cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
			
	    } else {
			
	        // BG
	        draw_set_alpha(cmp[$"bga"])
	        FF_theme_rect(cmp.xy[0],cmp.xy[3]-h,cmp.xy[2],cmp.xy[3],
	            cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
			
	        in_cmp = false
			
	    }
		
	#endregion
	
	// Return whether or not mouse inside btn
	return in_cmp
	
}

function vert_space_draw(cmp) {
	
	#region Params%CFG
		
		
	#endregion
	
	switch(cmp[$"type"]) {
		
	    case FF_spacer.line: {
			
	        // Draw Full Line
	        draw_set_alpha(cmp.fga)
	        var xx = lerp(cmp.xy[0],cmp.xy[2],.5)+1
	        draw_line_width_color(xx,cmp.xy[1],xx,cmp.xy[3],
	            cmp[$"line_w"],merge_color(cmp.fgc[0],cmp.fgc[1],0.5),merge_color(cmp.fgc[3],cmp.fgc[2],0.5))
			
	        break
			
	    }
		
	    case FF_spacer.none: {
			
	        // Nothing duh; sweet sweet simplicity
	        break
			
	    }
		
	}
	
	// Return false since this isn'true really an interactable component
	return false
	
}
