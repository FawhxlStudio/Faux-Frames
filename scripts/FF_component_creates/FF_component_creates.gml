// Shared fields for components with a background, foreground and active state.
// Component-specific fields remain initialized by the existing factory functions.
function FFComponent(_type, _xy, _bgc, _bga, _fgc, _fga, _active) constructor {
    
    #region Geometry & identity
    
    cmpnt_type = _type
    xy = _xy
    
    #endregion
    
    #region Appearance
    
    bgc = _bgc
    bga = _bga
    fgc = _fgc
    fga = _fga
    
    #endregion
    
    #region State
    
    active = _active
    on_action = noone
    
    #endregion
    
}

function button_create(xy, bgc_arr, bga, fgc_arr, fga, str, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.btn, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.action = action
		
	    // Other
	    cmp.hvalign = [fa_middle,fa_center]
	    cmp.i = 0
	    cmp.bgc_o = []
	    array_copy(cmp.bgc_o,0,cmp.bgc,0,array_length_1d(cmp.bgc))
		
	#endregion
	
	return cmp
	
}

function bind_button_create(xy, bgc_arr, bga, fgc_arr, fga, opt, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.bnd_btn, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.opt_cfg = {}
	    cmp.opt_cfg.val = opt
		
	    // Additional Inits
	    cmp.bgc_o = []
	    array_copy(cmp.bgc_o,0,cmp.bgc,0,array_length_1d(cmp.bgc))
		
	#endregion
	
	return cmp
	
}

function color_picker_create(xy, bgc_arr, bga, fgc_arr, fga, opt_arr, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.col_pckr, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.opt_cfg = {}
	    var opt = cmp.opt_cfg
	    opt.arr = opt_arr
	    opt.val = 0
	    cmp.action = action
		
	#endregion
	
	#region Additional
		
	    cmp.bgc_o = []
	    cmp.bgc_o = array_dupe(cmp.bgc_o,cmp.bgc)
	    cmp.fgc_o = []
	    cmp.fgc_o = array_dupe(cmp.fgc_o,cmp.fgc)
		
	#endregion
	
	// Do Action (To Init Targets)
	color_picker_action(cmp)
	
	return cmp
	
}

function cmp_list_create(xy, bgc_arr, bga, fgc_arr, fga, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.cmp_list, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.action = action
		
	    // Other inits
	    cmp.cmp_list = FF_list_create()
	    cmp.cmp_list_toAdd = noone
	    cmp.parent = noone
	    cmp.surf_id = noone
	    cmp.surf_wh = [0,0]
	    cmp.surf_xy = [0,0]
	    cmp.resize = false
	    cmp.autosize = false
	    cmp.autodrag = false
	    cmp.scroll = true
	    cmp.scrolly = 0
	    cmp.scrolly_mn = 0
	    cmp.scrolly_mx = 0
	    cmp.cmpnt_cfg = {}
	    var cmpn = cmp.cmpnt_cfg
	    cmpn.varr = noone
	    cmpn.marginx = global.ff.FF.margin.MD
	    cmpn.marginy = global.ff.FF.margin.MD
	    cmpn.hvalign = [fa_middle,fa_top]
		
	#endregion
	
	return cmp
	
}

function container_create(xy, bgc_arr, bga, fgc_arr, fga, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.contain, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.action = action
		
	    // Additional Inits
	    cmp.cmpnt_cfg = {}
	    var cmpn = cmp.cmpnt_cfg
	    cmpn.varr = noone
	    cmpn.marginx = global.ff.FF.margin.MD
	    cmpn.marginy = global.ff.FF.margin.MD
	    cmpn.hvalign = [fa_middle,fa_center]
	    cmp.resize = false
	    cmp.autosize = false
	    cmp.autodrag = false
	    cmp.scroll = false
		
	    // Ref Init
	    cmp.ref = noone
	    cmp.load = false
		
	#endregion
	
	return cmp
	
}

function dropdown_create(xy, bgc_arr, bga, fgc_arr, fga, opt_arr, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.drop, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.opt_cfg = {}
	    var opt = cmp.opt_cfg
	    opt.arr = opt_arr
	    opt.val = 0
	    opt.scrolly = 0
	    cmp.action = action
	    cmp.state = false
		
	    // Addtional Inits (Dropdown Menu)
	    cmp.menu_cfg = {}
	    var menu = cmp.menu_cfg
	    menu.w_mx = (cmp.xy[2]-cmp.xy[0])
	    menu.w = menu.w_mx
	    cmp.cell_cfg = {}
	    var cell = cmp.cell_cfg
	    cell.w = menu.w_mx
	    cell.h = global.ff.FF.margin.BG*2
	    menu.h_mx = cell.h*6
	    menu.h = clamp(cell.h*array_length_1d(opt.arr),cell.h,menu.h_mx)
	    menu.offx = 0
	    menu.offy = 0
	    menu.xy = array_create(4,noone)
	    menu.xy[0] = cmp.xy[0]
	    menu.xy[1] = cmp.xy[3]
	    menu.xy[2] = cmp.xy[2]-menu.offx
	    menu.xy[3] = cmp.xy[3]+menu.h
	    menu.scrollx = 0
	    menu.scrolly = cell.h*opt.val
	    cmp.bgc_o = array_dupe([],cmp.bgc)
	    cmp.fgc_o = array_dupe([],cmp.fgc)
		
	#endregion
	
	return cmp
	
}

function entry_button_create(xy, bgc_arr, bga, fgc_arr, fga, str, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.ent_btn, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.action = action
		
	    // Other
	    cmp.hvalign = [fa_middle,fa_center]
	    cmp.del_btn = true
        cmp.on_update = noone
        cmp.on_delete = noone
	    cmp.bgc_o = []
	    array_copy(cmp.bgc_o,0,cmp.bgc,0,array_length_1d(cmp.bgc))
		
	#endregion
	
	return cmp
	
}

function horiz_space_create(xy, bgc_arr, bga, fgc_arr, fga, spcr_w, spcr_h, spcr_type, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.horiz_spcr, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.w = spcr_w
	    cmp.h = spcr_h
	    cmp.type = spcr_type
	    cmp.action = action
		
	    // Additional Inits
	    cmp.hvalign = [fa_middle,fa_center]
	    cmp.str = ""
	    cmp.fill = false
	    cmp.line_w = 1
	    cmp.offy = 0 // For adjusting seperator using txt on top/bottom
	    cmp.w_mx = 0
	    cmp.w_mult = 0
	    cmp.str_arr = []    // Used for Complex String Spacers when elements need to be updated
		
	#endregion
	
	return cmp
	
}

function input_field_create(xy, bgc_arr, bga, fgc_arr, fga, str, inp_type, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.inpf, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.inp_cfg = {}
	    var npt = cmp.inp_cfg
	    npt.type = inp_type
	    cmp.action = action
		
	    #region Additional Inits
			
	        cmp.w = xy[0]+((xy[2]-xy[0])/2)
	        cmp.h = xy[1]+((xy[3]-xy[1])/2)
	        cmp.state = false
	        npt.str = ""
	        npt.carot_cfg = {}
	        var crt = npt.carot_cfg
	        crt.xy = [0,0,0,0]
	        npt.w = cmp.w*.5
	        cmp.offy = string_height_ext(str,global.ff.FF.margin.SM,cmp.w*.5)
	        npt.limit = noone
	        cmp.force_bounds = false
			
	        // BG/FG Color Olds
	        cmp.bgc_o = []
	        cmp.bgc_o = array_dupe(cmp.bgc_o,cmp.bgc)
	        cmp.fgc_o = []
	        cmp.fgc_o = array_dupe(cmp.fgc_o,cmp.fgc)
			
	    #endregion
		
	#endregion
	
	return cmp
	
}

function iterator_create(xy, bgc_arr, bga, fgc_arr, fga, opt, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.iter, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.opt_cfg = opt
	    cmp.action = action
		
	#endregion
	
	#region Additional Inits
		
	    // BG/FG Color Olds
	    cmp.bgc_o = []
	    cmp.bgc_o = array_dupe(cmp.bgc_o,cmp.bgc)
	    cmp.fgc_o = []
	    cmp.fgc_o = array_dupe(cmp.fgc_o,cmp.fgc)
		
	#endregion
	
	// Do Action (Init)
	iterator_action(cmp,1)
	
	return cmp
	
}

function label_create(xy, fgc_arr, fga, str, hvalign) {
	
	#region Args
		
	    var cmp = {}
	    cmp.xy = xy
	    cmp.fgc = fgc_arr
	    cmp.fga = fga
	    cmp.str = str
	    cmp.hvalign = hvalign
	    cmp.cmpnt_type = FF_component.lbl
		
	#endregion
	
	// Additional Inits
	cmp.w_mx = 0
	cmp.w = string_width(cmp.str)
	
	return cmp
	
}

function multi_field_create(xy, bgc_arr, bga, fgc_arr, fga, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.multf, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.action = action
		
	    // Other
	    cmp.selected = false
	    cmp.scroll = false
	    cmp.scrolly = 0
	    cmp.scrolly_mn = 0
	    cmp.scrolly_mx = 0
	    cmp.limit = noone
	    cmp.overwrite = false
	    cmp.str_cfg = {}
	    cmp.str_cfg.type = noone
	    cmp.str_cfg.hvalign = [fa_left,fa_top]
	    cmp.str_cfg.limit = noone
	    cmp.str_cfg.str = ""
	    cmp.str_cfg.list_2d = FF_list_create()
	    cmp.str_cfg.list_2d[|0] = FF_list_create()
	    cmp.str_cfg.write = true
	    cmp.str_cfg.read = true
	    cmp.str_cfg.bgc = cmp.bgc
	    cmp.str_cfg.bga = cmp.bga
	    cmp.str_cfg.fgc = cmp.fgc
	    cmp.str_cfg.fga = cmp.fga
	    cmp.str_cfg.marginx = global.ff.FF.margin.MD
	    cmp.str_cfg.marginy = global.ff.FF.margin.MD
	    cmp.carot_cfg = {}
	    cmp.carot_cfg.carot_end = true
	    cmp.carot_cfg.xx = 0
	    cmp.carot_cfg.yy = 0
	    cmp.carot_cfg.xy = [0,0,0,0]
	    cmp.carot_cfg.select_rng = noone
	    cmp.carot_cfg.fgc = cmp.fgc
	    cmp.carot_cfg.fga = cmp.fga
		
	#endregion
	
	return cmp
	
}

function picker_create(xy, bgc_arr, bga, fgc_arr, fga, opt_arr, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.pckr, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.opt_cfg = {}
	    var opt = cmp.opt_cfg
	    opt.arr = opt_arr
	    opt.val = 0
	    cmp.action = action
		
	#endregion
	
	#region Additional
		
	    cmp.bgc_o = []
	    cmp.bgc_o = array_dupe(cmp.bgc_o,cmp.bgc)
	    cmp.fgc_o = []
	    cmp.fgc_o = array_dupe(cmp.fgc_o,cmp.fgc)
		
	#endregion
	
	return cmp
	
}

function preview_create(xy, bgc_arr, bga, fgc_arr, fga, str, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.preview, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.action = action
		
	#endregion
	
	// Additional Inits
	cmp.w = xy[2] - xy[0]
	cmp.h = xy[3] - xy[1]
	cmp.hvalign = [fa_middle,fa_center]
	cmp.ref = noone
    cmp.on_draw = noone
	
	return cmp
	
}

function slider_create(xy, bgc_arr, bga, fgc_arr, fga, str, sym, val, val_mn, val_mx, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.sldr, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.sym = sym
	    cmp.val = val
	    cmp.val_mn = val_mn
	    cmp.val_mx = val_mx
	    cmp.action = action
		
	    // Additional
	    cmp.num_dec = 2
		
	#endregion
	
	return cmp
	
}

function slot_grid_create(xy, bgc_arr, bga, fgc_arr, fga, columns, rows, str, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.slot_grid, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.grid = FF_grid_create(columns,rows)
	    cmp.str = str
	    cmp.action = action
		
	#endregion
	
	#region Additional Inits
		
	    cmp.w = xy[2] - xy[0]
	    cmp.h = xy[3] - xy[1]
	    cmp.bg = true
	    cmp.fg = true
	    cmp.hvalign = [fa_middle,fa_center]
	    cmp.scl_w = false
	    cmp.scl_h = false
	    cmp.scrolly = 0
	    cmp.scroll = false
	    cmp.grid_nums = false
	    cmp.type = 0 // Host-defined grid category
	    cmp.parent = noone
	    cmp.bgc_o = []
	    array_copy(cmp.bgc_o,0,cmp.bgc,0,array_length_1d(cmp.bgc))
		
	#endregion
	
	#region Additional Grid Inits
		
	    var n = 0
	    for(var iy = 0; iy < ds_grid_height(cmp.grid); iy++) {
			
	        for(var ix = 0; ix < ds_grid_width(cmp.grid); ix++) {
				
	            n += 1
	            cmp.grid[#ix,iy] = {}
	            var ge = cmp.grid[#ix,iy]
	            ge.type = noone
	            ge.val = noone
	            ge.val_arr = noone
				
	        }
			
	    }
		
	#endregion
	
	return cmp
	
}

function toggle_create(xy, bgc_arr, bga, fgc_arr, fga, str, ste, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.togl, xy, bgc_arr, bga, invert_array(fgc_arr), fga, active)
	    cmp.str = str
	    cmp.state = ste
	    cmp.action = action
		
	#endregion
	
	#region Additional
		
	    cmp.bgc_o = []
	    cmp.bgc_o = array_dupe(cmp.bgc_o,cmp.bgc)
	    cmp.fgc_o = []
	    cmp.fgc_o = array_dupe(cmp.fgc_o,cmp.fgc)
		
	#endregion
	
	return cmp
	
}

function vert_bar_create(xy, bgc_arr, bga, fgc_arr, fga, str, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.vbar, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.str = str
	    cmp.action = action
		
	    // Other Inits
	    cmp.w = 15
	    cmp.h = global.ff.FF.margin.BG*6
	    cmp.val_arr = noone
	    cmp.str_arr = []
		
	#endregion
	
	return cmp
	
}

function vert_space_create(xy, bgc_arr, bga, fgc_arr, fga, spcr_w, spcr_h, spcr_type, action, active) {
	
	#region Args
		
	    var cmp = new FFComponent(FF_component.vert_spcr, xy, bgc_arr, bga, fgc_arr, fga, active)
	    cmp.w = spcr_w
	    cmp.h = spcr_h
	    cmp.type = spcr_type
	    cmp.action = action
		
	    // Additional Inits
	    cmp.hvalign = [fa_middle,fa_center]
	    cmp.line_w = 1
		
	#endregion
	
	return cmp
	
}

// Host-controlled native bind button. The callback owns capture, validation and persistence.
function FF_host_bind_button_create(_xy,_bgc,_bga,_fgc,_fga,_key,_callback) {
    var _cmp=bind_button_create(_xy,_bgc,_bga,_fgc,_fga,{ky:_key},true);
    _cmp.host_binding=true; _cmp.on_action=_callback;
    _cmp.i=0; _cmp.str=""; _cmp.hvalign=[fa_center,fa_middle];
    _cmp.fit_text=true; _cmp.require_press=true; _cmp.press_owned=false;
    return _cmp;
}
