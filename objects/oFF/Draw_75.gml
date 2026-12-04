/// @description
if(FF.debug) trace("End Draw GUI")
#region End Draw GUI
    
    if(!FF.frame.draw_break) draw_gui_frames2()
    else if(FF.debug) trace("FF.frame.draw_break GUI Frames2")
    
    #region Mouse Drag
        
        if(FF.mouse_drag_list != noone) {
            var drag = FF.mouse_drag_list
            var item = noone
            var count = 0
            var stacked = false

            // DS lists are typed handles in modern GameMaker, not necessarily reals.
            if(is_struct(drag)) {
                item = drag
                count = 1
            } else if(ds_exists(drag,ds_type_list)) {
                count = ds_list_size(drag)
                if(count > 0) {
                    item = drag[|0]
                    stacked = true
                }
            }

            if(is_struct(item)) {
                var ref = item[$"ref"]
                if(is_struct(ref)) {
                    var txtx = mouse_x
                    var txty = mouse_y - FF.margin.SM
                    var icon_size = max(16,FF.margin.STR_H*2)
                    var has_sprite = FF_draw_item_sprite(ref,txtx,txty-icon_size/2,icon_size,icon_size)
                    var txt = string(ref[$"str"])
                    if(has_sprite) txt = ""
                    if(stacked) {
                        if(txt != "") txt += " "
                        txt += "x" + string(count)
                    }

                    draw_set_alpha(1)
                    draw_set_halign(fa_middle)
                    draw_set_valign(fa_bottom)
                    if(txt != "") {
                        // Keep the count above the icon; text-only items retain the original label position.
                        if(has_sprite) txty -= icon_size
                        draw_text_ext_color(txtx,txty,txt,FF.margin.STR_H,200,
                            c_white,c_white,c_white,c_white,1)
                    }
                }
            }
        }

    #endregion
    
    #region Debug Stuff
        
        if FF.debug {
            
            // Init
            var str = ""
            if FF.runtime_hour < 10 then str += "0"
            str += string(FF.runtime_hour) + " : "
            if FF.runtime_minute < 10 then str += "0"
            str += string(FF.runtime_minute) + " : "
            if FF.runtime_second < 10 then str += "0"
            str += string(FF.runtime_second) + " : "
            if FF.runtime_frame < 10 then str += "0"
            str += string(FF.runtime_frame)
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
    FF_input_finish()
    
#endregion