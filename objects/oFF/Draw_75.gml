/// @description
if(FF.debug) trace("End Draw GUI")
#region End Draw GUI
    
    if(!FF.frame.draw_break) draw_gui_frames2()
    else if(FF.debug) trace("FF.frame.draw_break GUI Frames2")
    
    #region Mouse Drag
        
        if(FF.mouse_drag_list != noone) {
            
            var a = 1
            draw_set_halign(fa_middle)
            draw_set_valign(fa_bottom)
            var txt = "ERR"
            if((!is_struct(FF.mouse_drag_list) and ds_exists(FF.mouse_drag_list,ds_type_list))) {
                txt = FF.mouse_drag_list[|0][$"ref"].str + " x" + ds_list_size(FF.mouse_drag_list)
            } else txt = FF.mouse_drag_list[$"ref"].str
            var txtx = mouse_x
            var txty = mouse_y - FF.margin.SM
            var txtw = 200
            draw_text_ext_color(txtx,txty,txt,FF.margin.STR_H,txtw,c_white,c_white,
                c_white,c_white,a)
            
            
            
            
            
            
            
        }
        
    #endregion
    
    #region Debug Stuff
        
        if FF.debug {
            
            // Init
            var str = ""
            if FF.runtime_hour < 10 then str += "0"
            str += FF.runtime_hour + " : "
            if FF.runtime_minute < 10 then str += "0"
            str += FF.runtime_minute + " : "
            if FF.runtime_second < 10 then str += "0"
            str += FF.runtime_second + " : "
            if FF.runtime_frame < 10 then str += "0"
            str += FF.runtime_frame
            draw_set_halign(fa_left)
            draw_set_valign(fa_top)
            draw_text_ext_color(FF.margin.SM,FF.margin.SM,str,FF.margin.STR_H,FF.margin.RW4,
                FF.runtime_foreground_color,FF.runtime_foreground_color,FF.runtime_foreground_color,FF.runtime_foreground_color,FF.runtime_foreground_alpha)
                
        }
        
    #endregion
    
    #region Break Ends
    
        if(FF.runtime_frame_delay <= 0) FF.frame.draw_break = false
    
    #endregion
    
    // Ensure FF.frame.focus is active
    FF_validate_focus()
    
#endregion