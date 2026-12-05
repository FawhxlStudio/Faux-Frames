/// @description

if(FF.debug) trace("Begin Step")
#region Begin Step
    
    // The preceding frame has finished drawing; native resources can now be released.
    FF_frame_flush_disposals()

    // Sample the same coordinate space used by Draw GUI and all UI hit tests.
    FF.mouse_gui_x = device_mouse_x_to_gui(0)
    FF.mouse_gui_y = device_mouse_y_to_gui(0)
    var gui_w = display_get_gui_width()
    var gui_h = display_get_gui_height()
    if(gui_w > 0 and gui_h > 0 and (gui_w != FF.runtime_width or gui_h != FF.runtime_height)) {
        FF.runtime_width = gui_w
        FF.runtime_height = gui_h
        // A GUI scale change must not manufacture a mouse drag delta.
        FF.mouse_x_old = FF.mouse_gui_x
        FF.mouse_y_old = FF.mouse_gui_y
    }
    FF_tab_flush_request()
    FF_theme_ui_apply_pending();
    
    #region Update Input Checks
        
        #region Runtime
            
            // Window
            FF.margin.RW2 = round(FF.runtime_width/2)
            FF.margin.RW4 = round(FF.runtime_width/4)
            FF.margin.RW8 = round(FF.runtime_width/8)
            FF.margin.RW16 = round(FF.runtime_width/16)
            FF.margin.RH2 = round(FF.runtime_height/2)
            FF.margin.RH4 = round(FF.runtime_height/4)
            FF.margin.RH8 = round(FF.runtime_height/8)
            FF.margin.RH16 = round(FF.runtime_height/16)
            
            FF.scroll_spd = FF.margin.STR_H
            
        #endregion
        
        #region Mouse
            
            // Buttons/Wheel Checks
            // MB Left
            FF.MBL = mouse_check_button(mb_left)
            FF.MBLP = mouse_check_button_pressed(mb_left)
            FF.MBLR = mouse_check_button_released(mb_left)
            
            // MB Middle
            FF.MBM = mouse_check_button(mb_middle)
            FF.MBMP = mouse_check_button_pressed(mb_middle)
            FF.MBMR = mouse_check_button_released(mb_middle)
            
            // MB Right
            FF.MBR = mouse_check_button(mb_right)
            FF.MBRP = mouse_check_button_pressed(mb_right)
            FF.MBRR = mouse_check_button_released(mb_right)
            
            // Wheel
            FF.MWU = mouse_wheel_up()
            FF.MWD = mouse_wheel_down()
            
        #endregion
        
        #region Keyboard
            
            // Key Checks
            // General
            FF.key_enter = keyboard_check(vk_enter)
            FF.key_enter_p = keyboard_check_pressed(vk_enter)
            FF.key_back = keyboard_check(vk_backspace)
            FF.key_back_p = keyboard_check_pressed(vk_backspace)
            // Mod
            FF.key_shift = keyboard_check(vk_shift)
            FF.key_control = keyboard_check(vk_control)
            FF.key_insert_p = keyboard_check_pressed(vk_insert)
            // Arrow
            FF.key_up = keyboard_check(vk_up)
            FF.key_down = keyboard_check(vk_down)
            FF.key_left = keyboard_check(vk_left)
            FF.key_right = keyboard_check(vk_right)
            FF.key_arrow_p = (keyboard_check_pressed(vk_up) or keyboard_check_pressed(vk_down) or keyboard_check_pressed(vk_left) or keyboard_check_pressed(vk_right))
            
        #endregion
        
    #endregion
    
    // Ensure FF.frame.focus is active
    FF_validate_focus()
    FF_theme_help_tick();
    
    if(FF_has_callback(FF.on_begin_step)) FF.on_begin_step()

#endregion
