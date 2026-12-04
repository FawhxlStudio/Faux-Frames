// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function display_mode_arr() {
	
	return [M.ET.option.windowed,M.ET.option.fullscreen,M.ET.option.borderless]
	
}

function resolution_arr() {
	
	return [M.ET.display.a,M.ET.display.b,M.ET.display.c,M.ET.display.d,M.ET.display.e,M.ET.display.f,M.ET.display.g,M.ET.display.h,M.ET.display.i,
		M.ET.display.j,M.ET.display.k,M.ET.display.l,M.ET.display.m,M.ET.display.n,M.ET.display.o,M.ET.display.p,M.ET.display.q]
	
}

function gfx_arr() {
	
	var r = [M.ET.anti_alias.low]
	
	if(display_aa == 2) r = [M.ET.anti_alias.low,M.ET.anti_alias.medium]
	else if(display_aa == 4) r = [M.ET.anti_alias.low,M.ET.anti_alias.high]
	else if(display_aa == 6) r = [M.ET.anti_alias.low,M.ET.anti_alias.medium,M.ET.anti_alias.high]
	else if(display_aa == 8) r = [M.ET.anti_alias.low,M.ET.anti_alias.highest]
	else if(display_aa == 10) r = [M.ET.anti_alias.low,M.ET.anti_alias.medium,M.ET.anti_alias.highest]
	else if(display_aa == 12) r = [M.ET.anti_alias.low,M.ET.anti_alias.high,M.ET.anti_alias.highest]
	else if(display_aa == 14) r = [M.ET.anti_alias.low,M.ET.anti_alias.medium,M.ET.anti_alias.high,M.ET.anti_alias.highest]
	
	return r
	
}

function hair_color_arr() {
	
	return [M.FF.color.brown,M.FF.color.gold,M.FF.color.ginger,M.FF.color.black,M.FF.color.gray.darkest,
		M.FF.color.gray.darker,M.FF.color.gray.dark,M.FF.color.gray,M.FF.color.gray.light,M.FF.color.gray.lighter,
		M.FF.color.gray.lightest,M.FF.color.white]
	
}

function eye_color_arr() {
	
	return [M.FF.color.black,M.FF.color.brown,M.FF.color.bronze,M.FF.color.green,M.FF.color.green.dark,
		M.FF.color.copper_rust,M.FF.color.blue,M.FF.color.blue.dark]
	
}

function skin_color_arr() {
	
	return [M.FF.color.pale_skin,M.FF.color.light_skin,M.FF.color.tan_skin,M.FF.color.dark_skin,
		M.FF.color.darker_skin]
	
}

function cloth_color_arr() {
	
	return [M.FF.color.red,M.FF.color.red.light,M.FF.color.green,M.FF.color.green.light,M.FF.color.blue,
		M.FF.color.blue.light,M.FF.color.black,M.FF.color.gray.darkest,M.FF.color.gray.darker,
		M.FF.color.gray.dark,M.FF.color.gray,M.FF.color.gray.light,M.FF.color.gray.lighter,
		M.FF.color.gray.lightest,M.FF.color.white,M.FF.color.cyan,M.FF.color.cyan.light,M.FF.color.yellow,
		M.FF.color.yellow.light,M.FF.color.purple,M.FF.color.purple.light,M.FF.color.orange,
		M.FF.color.copper_rust,M.FF.color.brown,M.FF.color.bronze,M.FF.color.silver,M.FF.color.gold,
		M.FF.color.ginger,M.FF.color.pink]
	
}
