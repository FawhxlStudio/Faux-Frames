/// @description
if(FF.debug) trace("End Draw GUI")
#region End Draw GUI
    
    // Layer overlays are rendered alongside their layer in Draw GUI.
    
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
                    var txtx = FF.mouse_gui_x
                    var txty = FF.mouse_gui_y - FF.margin.SM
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
            var _meta_color=FF_theme_meta_color(),_meta_a=draw_get_alpha(),_meta_c=draw_get_color();
            draw_set_alpha(0.8); draw_set_color(c_black);
            draw_rectangle(0,0,string_width(str)+2*FF.margin.SM,string_height(str)+2*FF.margin.SM,false);
            draw_set_alpha(1); draw_set_color(_meta_color);
            draw_text(FF.margin.SM,FF.margin.SM,str);
            draw_set_alpha(_meta_a); draw_set_color(_meta_c);
                
        }
        
    #endregion
    
    FF_theme_recovery_notice_draw();

    #region Break Ends
    
        if(FF.runtime_frame_delay <= 0) FF.frame.draw_break = false
    
    #endregion
    
    // Ensure FF.frame.focus is active
    FF_validate_focus()
    FF_input_finish()
    
#endregion