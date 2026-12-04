#macro M global.main
if(!variable_global_exists("ff") or !instance_exists(global.ff)) global.ff = instance_create_layer(0,0,"Instances",oFF)
if(!variable_global_exists("main") or !instance_exists(M)) {
    M = instance_create_layer(0,0,"Instances",oMain)
    global.ff.FF.on_begin_step = ET_begin_step
    global.ff.FF.on_begin_draw = draw_screen
    global.ff.FF.on_draw_gui_before = ET_draw_gui_before
    ET_register_ui_actions()
    FF_init_frames()
}
