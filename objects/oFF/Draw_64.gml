/// @description Draw UI frames after optional host overlays
if(FF.debug) trace("Draw GUI")
FF_input_route()
if(FF_has_callback(FF.on_draw_gui_before)) FF.on_draw_gui_before()
    if(!FF.frame.draw_break) draw_gui_frames()
    else if(FF.debug) trace("FF.frame.draw_break GUI Frames")
