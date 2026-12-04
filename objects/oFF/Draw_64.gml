/// @description Draw UI frames after optional host overlays
if(FF.debug) trace("Draw GUI")
// Resolve current frame geometry before hit testing, including resolution changes.
FF_tabs_prepare()
FF_layout_prepare()
FF_input_route()
if(FF_has_callback(FF.on_draw_gui_before)) FF.on_draw_gui_before()
    if(!FF.frame.draw_break) FF_draw_layers()
    else if(FF.debug) trace("FF.frame.draw_break GUI Frames")
