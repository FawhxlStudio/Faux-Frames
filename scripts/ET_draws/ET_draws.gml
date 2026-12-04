function draw_screen() {
	
	// BG
	draw_set_alpha(M.FF.runtime_background_alpha)
	draw_set_color(M.FF.runtime_background_color)
	draw_rectangle(0,0,M.FF.runtime_width,M.FF.runtime_height,false)
	
	// FG
	draw_set_alpha(M.FF.runtime_foreground_alpha)
	draw_set_color(M.FF.runtime_foreground_color)
	draw_rectangle(0,0,M.FF.runtime_width,M.FF.runtime_height,true)
	
	return noone
	
}
