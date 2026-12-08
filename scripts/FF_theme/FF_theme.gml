#region Portable theme configuration (v1)

// Stable, host-independent role names. Corner order is TL, TR, BR, BL.
// Color arrays on disk are [alpha,[r,g,b],[r,g,b],[r,g,b],[r,g,b]].
function FF_theme_component_role(_type) {
    switch(_type) {
        case FF_component.btn: return "button";
        case FF_component.sldr: return "slider";
        case FF_component.pckr: return "picker";
        case FF_component.col_pckr: return "color_picker";
        case FF_component.iter: return "iterator";
        case FF_component.togl: return "toggle";
        case FF_component.drop: return "dropdown";
        case FF_component.inpf: return "input_field";
        case FF_component.multf: return "multi_field";
        case FF_component.lbl: return "label";
        case FF_component.bnd_btn: return "bind_button";
        case FF_component.vbar: return "vertical_bar";
        case FF_component.hbar: return "horizontal_bar";
        case FF_component.preview: return "preview";
        case FF_component.slot_grid: return "slot_grid";
        case FF_component.cmp_list: return "component_list";
        case FF_component.contain: return "container";
        case FF_component.ent_btn: return "entry_button";
        case FF_component.horiz_spcr: return "horizontal_spacer";
        case FF_component.vert_spcr: return "vertical_spacer";
    }
    return "";
}

function FF_theme_role_names() {
    return ["frame","title","title_text","console","button","slider","picker","color_picker",
        "iterator","toggle","dropdown","input_field","multi_field","label","bind_button",
        "vertical_bar","horizontal_bar","preview","slot_grid","component_list","container",
        "entry_button","horizontal_spacer","vertical_spacer"];
}

function FF_theme_modes() {
    return [{val:"gradient_simple",str:"Gradient Simple"},
        {val:"gradient_custom",str:"Gradient Custom"},
        {val:"efficient_simple",str:"Efficient Simple"}];
}

function FF_theme_defaults() {
    return {format:"faux-frames-ui-theme",version:1,mode:"gradient_simple",universal:{},roles:{}};
}

function FF_theme_valid_color5(_value) {
    if(!is_array(_value) or array_length(_value)!=5) return false;
    if(!is_real(_value[0]) or _value[0]<0 or _value[0]>1) return false;
    for(var i=1;i<5;i++) {
        var _rgb=_value[i];
        if(!is_array(_rgb) or array_length(_rgb)!=3) return false;
        for(var ix=0;ix<3;ix++)
            if(!is_real(_rgb[ix]) or _rgb[ix]<0 or _rgb[ix]>255 or floor(_rgb[ix])!=_rgb[ix]) return false;
    }
    return true;
}

// Reject malformed input completely; never partially apply it.
function FF_theme_validate(_data) {
    if(!is_struct(_data) or _data[$"format"]!="faux-frames-ui-theme" or _data[$"version"]!=1) return false;
    if(_data[$"mode"]!="gradient_simple" and _data[$"mode"]!="gradient_custom" and _data[$"mode"]!="efficient_simple") return false;
    if(!is_struct(_data[$"roles"])) return false;
    if(!is_undefined(_data[$"selected_preset"]) and !is_string(_data.selected_preset)) return false;
    var _universal=_data[$"universal"];
    if(!is_undefined(_universal) and !FF_theme_valid_record(_universal)) return false;
    var _gm=_data[$"gradient_mode"];
    if(!is_undefined(_gm) and _gm!="gradient_simple" and _gm!="gradient_custom") return false;
    var _keys=variable_struct_get_names(_data.roles), _allowed=FF_theme_role_names();
    for(var i=0;i<array_length(_keys);i++) {
        var _key=_keys[i], _known=false;
        for(var ix=0;ix<array_length(_allowed);ix++) if(_allowed[ix]==_key) { _known=true; break; }
        if(!_known) return false;
        var _role=_data.roles[$_key];
        if(!FF_theme_valid_record(_role)) return false;
    }
    return true;
}

// Optional universal record extends v1 without invalidating existing files.
function FF_theme_valid_record(_record) {
    if(!is_struct(_record)) return false;
    var _fields=variable_struct_get_names(_record);
    for(var i=0;i<array_length(_fields);i++) {
        var _field=_fields[i];
        if(_field=="bgc5_inherit_alpha" or _field=="fgc5_inherit_alpha") {
            if(_record[$_field]!=true or !FF_theme_valid_color5(_record[$string_copy(_field,1,4)])) return false;
            continue;
        }
        if(_field!="bgc5" and _field!="fgc5") return false;
        if(!FF_theme_valid_color5(_record[$_field])) return false;
    }
    return true;
}

function FF_theme_effective_record(_data,_role) {
    if(_data.mode=="gradient_custom") return _data.roles[$_role];
    return _data[$"universal"];
}

function FF_theme_path() {
    return "faux_frames/ui_theme.json";
}

function FF_theme_read(_path) {
    var _file=-1, _data=undefined;
    if(!file_exists(_path)) return undefined;
    try {
        _file=file_text_open_read(_path);
        if(_file<0) return undefined;
        var _text="";
        while(!file_text_eof(_file)) {
            _text+=file_text_read_string(_file);
            file_text_readln(_file);
            if(string_length(_text)>262144) break;
        }
        file_text_close(_file); _file=-1;
        if(string_length(_text)<=262144) _data=json_parse(_text);
    } catch(_error) {
        if(_file>=0) file_text_close(_file);
        return undefined;
    }
    return FF_theme_validate(_data) ? _data : undefined;
}

function FF_theme_write(_path,_data) {
    if(!FF_theme_validate(_data) or !is_string(_path) or _path=="") return false;
    var _file=-1;
    try {
        _file=file_text_open_write(_path);
        if(_file<0) return false;
        file_text_write_string(_file,json_stringify(_data));
        file_text_close(_file); _file=-1;
        return true;
    } catch(_error) {
        if(_file>=0) file_text_close(_file);
        return false;
    }
}

function FF_theme_init() {
    var _rt=global.ff.FF, _saved=FF_theme_read(FF_theme_path());
    _rt.theme=is_struct(_saved) ? _saved : FF_theme_defaults();
    _rt.theme_revision=0;
    _rt.theme_flat=_rt.theme.mode=="efficient_simple";
    _rt.theme_editor=noone;
    _rt.theme_status="";
    _rt.theme_help_kind=""; _rt.theme_export=noone;
    _rt.theme_dirty=false;
    _rt.theme_recovery_notified=false;
    _rt.theme_recovery_notice_start=-1;
    _rt.theme_manual_checkpoint=FF_theme_read(FF_theme_backup_dir()+"last_edited.json");
    _rt.theme_checkpoint_due=-1;
    // Migrate the user's pre-upgrade saved theme as the first recovery point.
    // Future presets/defaults/chaos cannot replace this baseline.
    if(!is_struct(_rt.theme_manual_checkpoint)) {
        _rt.theme_manual_checkpoint=variable_clone(_rt.theme);
        _rt.theme_checkpoint_due=current_time;
        FF_theme_checkpoint_flush(true);
    }
    _rt.theme_import=noone;
    FF_theme_seed_presets();
}

function FF_theme_touch(_keep_preset=false) {
    var _rt=global.ff.FF;
    if(!_keep_preset and variable_struct_exists(_rt.theme,"selected_preset"))
        variable_struct_remove(_rt.theme,"selected_preset");
    _rt.theme_revision+=1;
    _rt.theme_flat=_rt.theme.mode=="efficient_simple";
    _rt.theme_dirty=true;
}

function FF_theme_replace(_data) {
    if(!FF_theme_validate(_data)) return false;
    FF_theme_checkpoint_flush(true);
    global.ff.FF.theme=variable_clone(_data);
    FF_theme_touch(true);
    return true;
}

function FF_theme_save() {
    var _rt=global.ff.FF;
    if(!directory_exists("faux_frames")) directory_create("faux_frames");
    FF_theme_checkpoint_flush(true);
    var _ok=FF_theme_write(FF_theme_path(),_rt.theme);
    if(_ok) _rt.theme_dirty=false;
    return _ok;
}

function FF_theme_rgb(_col) {
    return [color_get_red(_col),color_get_green(_col),color_get_blue(_col)];
}

function FF_theme_pack5(_alpha,_colors) {
    return [_alpha,FF_theme_rgb(_colors[0]),FF_theme_rgb(_colors[1]),FF_theme_rgb(_colors[2]),FF_theme_rgb(_colors[3])];
}

function FF_theme_unpack(_value,_flat=false) {
    var _out=[];
    for(var i=1;i<5;i++) {
        var _rgb=_value[_flat ? 1 : i];
        array_push(_out,make_color_rgb(_rgb[0],_rgb[1],_rgb[2]));
    }
    return _out;
}

function FF_theme_gradient(_alpha,_a,_b,_direction) {
    switch(_direction) {
        case 0: return [_alpha,_a,_b,_b,_a]; // left to right
        case 1: return [_alpha,_a,_a,_b,_b]; // top to bottom
        case 2: return [_alpha,_a,FF_theme_mix_rgb(_a,_b),_b,FF_theme_mix_rgb(_a,_b)]; // TL to BR
        case 3: return [_alpha,FF_theme_mix_rgb(_a,_b),_a,FF_theme_mix_rgb(_a,_b),_b]; // TR to BL
    }
    return [_alpha,_a,_a,_b,_b];
}

function FF_theme_mix_rgb(_a,_b) {
    return [round((_a[0]+_b[0])/2),round((_a[1]+_b[1])/2),round((_a[2]+_b[2])/2)];
}

function FF_theme_role_set(_role,_field,_value) {
    if(!FF_theme_valid_color5(_value) or (_field!="fgc5" and _field!="bgc5")) return false;
    var _rt=global.ff.FF, _known=false, _roles=FF_theme_role_names();
    for(var i=0;i<array_length(_roles);i++) if(_roles[i]==_role) { _known=true; break; }
    if(!_known) return false;
    if(!is_struct(_rt.theme.roles[$_role])) _rt.theme.roles[$_role]={};
    var _record=_rt.theme.roles[$_role];
    _record[$_field]=variable_clone(_value);
    FF_theme_touch();
    return true;
}

// Cache original authored palettes on first override, and reapply only on a
// theme revision or new component. Do not traverse every registered tree each tick.
function FF_theme_apply_node(_node,_role) {
    if(!is_struct(_node)) return;
    if(is_string(_node[$"theme_sample_role"])) _role=_node.theme_sample_role;
    if(_role=="" or (_node[$"theme_exempt"]==true and _node[$"theme_simple_live"]!=true)) return;
    var _rt=global.ff.FF;
    var _protect=FF_theme_recovery_enabled(_node);
    if(_node[$"theme_revision"]==_rt.theme_revision and _node[$"theme_recovery_cached"]==_protect) return;
    _node.theme_revision=_rt.theme_revision;
    _node.theme_recovery_cached=_protect;
    _node.theme_safe_bgc=undefined; _node.theme_safe_fgc=undefined;
    var _config=FF_theme_effective_record(_rt.theme,_role), _flat=_rt.theme_flat;
    // The editor itself is the live sample in the two Simple modes.
    // Restore its authored appearance in Custom, where a dedicated sample is shown.
    if(_node[$"theme_simple_live"]==true and _rt.theme.mode=="gradient_custom") _config=undefined;
    var _fields=["bgc","fgc"], _alphas=["bga","fga"];
    for(var i=0;i<2;i++) {
        var _key=_fields[i], _ak=_alphas[i], _saved_key="theme_original_"+_key;
        var _colors=_node[$_key];
        if(!is_array(_colors) or array_length(_colors)!=4 or !is_real(_node[$_ak])) continue;
        var _override=is_struct(_config) ? _config[$(_key+"5")] : undefined;
        if(_key=="bgc" and (_role=="label" or _role=="title_text")) _override=undefined;
        var _old=_node[$_saved_key];
        var _simple_default=_rt.theme.mode!="gradient_custom" and !is_array(_override)
            and !(_key=="bgc" and (_role=="label" or _role=="title_text"));
        if(!is_array(_old) and !_flat and !is_array(_override) and !_simple_default and !_protect) continue;
        if(!is_array(_old)) {
            var _rest=_node[$(_key+"_o")];
            _old=FF_theme_pack5(_node[$_ak],is_array(_rest) and array_length(_rest)==4 ? _rest : _colors);
            _node[$_saved_key]=_old;
        }
        // Default Simple colors are universal; retain authored alpha until the
        // user explicitly overrides that field. Custom restores authored roles.
        var _chosen=is_array(_override) ? variable_clone(_override) : (_simple_default ? FF_theme_simple_default(_key+"5",_old[0]) : _old);
        var _inherit=is_struct(_config) and _config[$(_key+"5_inherit_alpha")]==true;
        if(_inherit) _chosen[0]=_old[0];
        _node[$_key]=FF_theme_unpack(_chosen,_flat);
        _node[$_ak]=_chosen[0];
        if(is_array(_node[$(_key+"_o")])) _node[$(_key+"_o")]=FF_theme_unpack(_chosen,_flat);
        _node[$("theme_alpha_"+_key)]=is_array(_override) and !_inherit ? _chosen[0] : undefined;
    }
    // Render-only exception: never modify the theme or recovery checkpoint.
    if(_protect) FF_theme_recovery_node(_node,_role);
}

function FF_theme_apply_frame(_e) {
    FF_theme_apply_node(_e,"frame");
    FF_theme_apply_node(_e.ttl_cfg,"title");
    FF_theme_apply_node(_e.ttl_cfg.str_cfg,"title_text");
    FF_theme_apply_node(_e.con_cfg,"console");
}

function FF_theme_focus_alpha(_cmp,_field,_fallback) {
    var _safe=_cmp[$("theme_safe_"+_field)];
    if(is_real(_safe)) return _safe;
    var _alpha=_cmp[$("theme_alpha_"+_field)];
    if(is_real(_alpha)) return _alpha;
    if(is_string(_cmp[$"theme_sample_role"])) {
        var _sample_alpha=_cmp[$(_field=="bgc" ? "theme_sample_bga" : "theme_sample_fga")];
        if(is_real(_sample_alpha)) return _sample_alpha;
    }
    return _fallback;
}

// Flat mode bypasses gradient primitives; the ordinary engine draw state is
// restored afterwards. Native sprite/semantic custom drawing remains untouched.
// All public color arrays and engine draw calls use clockwise corners:
// [TL, TR, BR, BL]. State styling changes brightness, never positions.
function FF_theme_palette_luma(_colors) {
    var _sum=0;
    for(var i=0;i<4;i++) {
        var _c=_colors[i];
        _sum+=color_get_red(_c)*0.2126+color_get_green(_c)*0.7152+color_get_blue(_c)*0.0722;
    }
    return _sum*0.25;
}

// Derived UI surfaces retain gradient direction and shift brightness
// opposite to the parent palette. This is styling, not a recovery override.
function FF_theme_surface_shift(_colors,_amount=0.28) {
    var _target=FF_theme_palette_luma(_colors)>128 ? c_black : c_white;
    return [merge_color(_colors[0],_target,_amount),merge_color(_colors[1],_target,_amount),
        merge_color(_colors[2],_target,_amount),merge_color(_colors[3],_target,_amount)];
}

function FF_theme_surface_palette(_parent=noone,_bga=0.88,_fga=1) {
    var _rt=global.ff.FF;
    if(!is_struct(_parent) or !is_array(_parent[$"bgc"]) or !is_array(_parent[$"fgc"])) {
        var _base=FF_theme_simple_default("bgc5",_bga),_ink=FF_theme_simple_default("fgc5",_fga);
        _parent={bgc:FF_theme_unpack(_base,false),fgc:FF_theme_unpack(_ink,false),bga:_bga,fga:_fga};
        FF_theme_apply_node(_parent,"frame");
    }
    return {bgc:FF_theme_surface_shift(_parent.bgc),fgc:FF_theme_surface_shift(_parent.fgc),
        bga:_parent.bga,fga:_parent.fga};
}

// Content ink is derived from the actual surface, not independently shifted.
// Preserve the authored hue when readable; otherwise move brightness away
// from the background until a useful contrast ratio is reached.
function FF_theme_surface_ink(_background,_preferred) {
    if(FF_theme_contrast_ratio(_background,_preferred)>=4.5) return _preferred;
    var _target=FF_theme_contrast_ratio(_background,c_white)>FF_theme_contrast_ratio(_background,c_black) ? c_white : c_black;
    for(var i=1;i<=20;i++) {
        var _ink=merge_color(_preferred,_target,i/20);
        if(FF_theme_contrast_ratio(_background,_ink)>=4.5) return _ink;
    }
    return _target;
}

function FF_theme_surface_text(_background,_preferred) {
    var _out=[];
    for(var i=0;i<4;i++) array_push(_out,FF_theme_surface_ink(_background[i],_preferred[i]));
    return _out;
}

// Single-colour text over a gradient (e.g. fitted slot text) uses its
// sampled background instead of the frame's unrelated foreground shade.
function FF_theme_surface_text_at(_background,_preferred,_u=0.5,_v=0.5) {
    var _bg=FF_theme_color_at(_background[0],_background[1],_background[2],_background[3],_u,_v);
    var _fg=FF_theme_color_at(_preferred[0],_preferred[1],_preferred[2],_preferred[3],_u,_v);
    return FF_theme_surface_ink(_bg,_fg);
}

// Generic noninteractive label frame, useful for world-anchored captions
// and transient tooltips. No pointer ownership, focus or simulation state.
function FF_passive_label_frame(_uid,_font,_layer=FF_layer.overlay,_alpha=0.88) {
    var _e=FF_frame_get(_uid);
    if(is_struct(_e)) return _e;
    _e=FF_frame_create(120,36,_uid);
    _e.mode=FF_content.cmpnt; _e.bg=true; _e.fg=true; _e.bga=_alpha;
    _e.pointer_enabled=false; _e.focus=false;
    _e.cmpnt_cfg.marginx=2; _e.cmpnt_cfg.marginy=2;
    _e.cmpnt_cfg.hvalign=[fa_center,fa_middle];
    var _label=label_create([0,0,0,0],array_create(4,c_white),1,"",[fa_center,fa_middle]);
    _label.w_pct=0.96; _label.h_pct=0.90; _label.fit_text=true; _label.font=_font;
    _e.cmpnt_cfg.varr=[[_label]];
    FF_frame_set_layer(_uid,_layer);
    return _e;
}

function FF_passive_label_bounds(_x,_y,_w,_h,_vw,_vh) {
    _w=max(1,min(_w,_vw-8)); _h=max(1,min(_h,_vh-8));
    return {x:clamp(_x,4,max(4,_vw-_w-4)),y:clamp(_y,4,max(4,_vh-_h-4)),w:_w,h:_h};
}

function FF_passive_label_show(_e,_text,_x,_y,_w,_h) {
    var _rt=global.ff.FF;
    var _b=FF_passive_label_bounds(_x,_y,_w,_h,_rt.runtime_width,_rt.runtime_height);
    _e.cmpnt_cfg.varr[0][0].str=_text;
    if(_e.size_cfg.requested_w!=_b.w or _e.size_cfg.requested_h!=_b.h or !_e.size_cfg.enabled)
        FF_frame_set_size(_e.uid,_b.w,_b.h,FF_size_mode.fixed,FF_size_mode.fixed);
    FF_frame_set_position(_e.uid,_b.x,_b.y,true);
    if(!_e.active) FF_frame_open(_e.uid,false);
}

// Tooltip prefab uses the same passive label frame and viewport-safe bounds.
function FF_tooltip_show(_uid,_text,_mx,_my,_font,_above=true) {
    var _e=FF_passive_label_frame(_uid,_font,FF_layer.overlay,0.92);
    var _old=draw_get_font(); draw_set_font(_font);
    var _w=min(global.ff.FF.runtime_width-8,max(32,string_width(_text)+24));
    var _h=string_height(_text)+16;
    draw_set_font(_old);
    FF_passive_label_show(_e,_text,_mx-_w*0.5,_above ? _my-_h-8 : _my+12,_w,_h);
    return _e;
}

function FF_theme_pressed_colors(_colors) {
    // Preserve every corner index. Darken light palettes, lighten dark ones.
    var _target=FF_theme_palette_luma(_colors)>128 ? c_black : c_white;
    return [merge_color(_colors[0],_target,0.18),merge_color(_colors[1],_target,0.18),
        merge_color(_colors[2],_target,0.18),merge_color(_colors[3],_target,0.18)];
}

// Sample the same parent gradient at the bounds of a subcontrol. The
// interpolated endpoints prevent the gradient restarting at arrow seams.
function FF_theme_color_at(_c1,_c2,_c3,_c4,_u,_v) {
    if(_c1==_c4 and _c2==_c3) return merge_color(_c1,_c2,clamp(_u,0,1));
    if(_c1==_c2 and _c4==_c3) return merge_color(_c1,_c4,clamp(_v,0,1));
    return merge_color(merge_color(_c1,_c2,clamp(_u,0,1)),
        merge_color(_c4,_c3,clamp(_u,0,1)),clamp(_v,0,1));
}

function FF_theme_rect_part(_x1,_y1,_x2,_y2,_c1,_c2,_c3,_c4,_outline,_parent) {
    if(global.ff.FF.theme_flat) {
        FF_theme_rect(_x1,_y1,_x2,_y2,_c1,_c1,_c1,_c1,_outline);
        return;
    }
    var _w=max(1,_parent[2]-_parent[0]),_h=max(1,_parent[3]-_parent[1]);
    var _u1=(_x1-_parent[0])/_w,_u2=(_x2-_parent[0])/_w;
    var _v1=(_y1-_parent[1])/_h,_v2=(_y2-_parent[1])/_h;
    FF_theme_rect(_x1,_y1,_x2,_y2,
        FF_theme_color_at(_c1,_c2,_c3,_c4,_u1,_v1),
        FF_theme_color_at(_c1,_c2,_c3,_c4,_u2,_v1),
        FF_theme_color_at(_c1,_c2,_c3,_c4,_u2,_v2),
        FF_theme_color_at(_c1,_c2,_c3,_c4,_u1,_v2),_outline);
}

function FF_theme_rect(_x1,_y1,_x2,_y2,_c1,_c2,_c3,_c4,_outline) {
    if(!global.ff.FF.theme_flat) {
        draw_rectangle_color(_x1,_y1,_x2,_y2,_c1,_c2,_c3,_c4,_outline);
        return;
    }
    var _old=draw_get_color();
    draw_set_color(_c1);
    draw_rectangle(_x1,_y1,_x2,_y2,_outline);
    draw_set_color(_old);
}

function FF_theme_text(_x,_y,_str,_c1,_c2,_c3,_c4,_alpha) {
    if(!global.ff.FF.theme_flat) {
        draw_text_color(_x,_y,_str,_c1,_c2,_c3,_c4,_alpha);
        return;
    }
    var _old=draw_get_color(), _a=draw_get_alpha();
    draw_set_color(_c1); draw_set_alpha(_alpha);
    draw_text(_x,_y,_str);
    draw_set_color(_old); draw_set_alpha(_a);
}

function FF_theme_text_ext(_x,_y,_str,_sep,_width,_c1,_c2,_c3,_c4,_alpha) {
    if(!global.ff.FF.theme_flat) {
        draw_text_ext_color(_x,_y,_str,_sep,_width,_c1,_c2,_c3,_c4,_alpha);
        return;
    }
    var _old=draw_get_color(), _a=draw_get_alpha();
    draw_set_color(_c1); draw_set_alpha(_alpha);
    draw_text_ext(_x,_y,_str,_sep,_width);
    draw_set_color(_old); draw_set_alpha(_a);
}

function FF_theme_text_transformed(_x,_y,_str,_sx,_sy,_angle,_c1,_c2,_c3,_c4,_alpha) {
    if(!global.ff.FF.theme_flat) {
        draw_text_transformed_color(_x,_y,_str,_sx,_sy,_angle,_c1,_c2,_c3,_c4,_alpha);
        return;
    }
    var _old=draw_get_color(), _a=draw_get_alpha();
    draw_set_color(_c1); draw_set_alpha(_alpha);
    draw_text_transformed(_x,_y,_str,_sx,_sy,_angle);
    draw_set_color(_old); draw_set_alpha(_a);
}

// Optional host-supplied ordered font families, smallest to largest.
// Font assets remain host-owned; no runtime font creation or SDF dependency.
// Preserve the requested fit bounds and choose the largest native raster that
// fits. A residual transform is only needed below the smallest raster.
function FF_text_fit_plan(_text,_scale) {
    var _base=draw_get_font();
    _scale=max(0.001,_scale);
    var _plan={font:_base,scale:_scale};
    if(_scale>=1) return _plan;
    var _families=global.ff.FF[$"text_font_families"];
    if(!is_array(_families)) return _plan;
    var _w=max(1,string_width(_text))*_scale,_h=max(1,string_height("Mg"),string_height(_text))*_scale;
    for(var i=0;i<array_length(_families);i++) {
        var _family=_families[i];
        if(!is_array(_family) or !array_contains(_family,_base)) continue;
        var _smallest=_base;
        for(var ix=array_length(_family)-1;ix>=0;ix--) {
            var _font=_family[ix];
            if(!font_exists(_font)) continue;
            draw_set_font(_font);
            _smallest=_font;
            if(string_width(_text)<=_w+0.001 and max(string_height("Mg"),string_height(_text))<=_h+0.001) {
                _plan={font:_font,scale:1}; break;
            }
        }
        if(_plan.scale!=1) {
            draw_set_font(_smallest);
            _plan={font:_smallest,scale:min(1,_w/max(1,string_width(_text)),_h/max(1,string_height("Mg"),string_height(_text)))};
        }
        draw_set_font(_base);
        break;
    }
    return _plan;
}

// Aligned fitted text uses native font pixels wherever possible. Filtering
// is scoped to a residual transform and restored before other UI/world draws.
function FF_theme_text_fitted(_x,_y,_text,_scale,_c1,_c2,_c3,_c4,_alpha) {
    if(_text=="") return;
    var _old=draw_get_font(),_plan=FF_text_fit_plan(_text,_scale);
    var _smooth=abs(_plan.scale-1)>0.001;
    var _filter=_smooth ? gpu_get_texfilter() : false;
    if(_plan.font!=_old) draw_set_font(_plan.font);
    if(_smooth and !_filter) gpu_set_texfilter(true);
    if(!_smooth) FF_theme_text(round(_x),round(_y),_text,_c1,_c2,_c3,_c4,_alpha);
    else FF_theme_text_transformed(round(_x),round(_y),_text,_plan.scale,_plan.scale,0,_c1,_c2,_c3,_c4,_alpha);
    if(_smooth and !_filter) gpu_set_texfilter(false);
    if(_plan.font!=_old) draw_set_font(_old);
}

// Pure-data smoke tests; host runtime/rendering still needs manual verification.
function FF_theme_self_test() {
    var _d=FF_theme_defaults(), _a=[255,255,255], _b=[255,0,0];
    var _c=FF_theme_gradient(0.67,_a,_b,0);
    var _tests=[FF_theme_validate(_d),FF_theme_valid_color5(_c),
        _c[1][1]==255 and _c[2][1]==0 and _c[3][1]==0 and _c[4][1]==255,
        !FF_theme_valid_color5([1,[256,0,0],[0,0,0],[0,0,0],[0,0,0]]),
        !FF_theme_valid_color5([2,_a,_b,_a,_b]),
        array_equals(FF_theme_unpack(_c,true),array_create(4,c_white))];
    _d.roles.button={bgc5:[0.67,_a,_b,_b,_b]};
    array_push(_tests,FF_theme_validate(json_parse(json_stringify(_d))));
    _d.universal={bgc5:_c};
    array_push(_tests,FF_theme_validate(_d));
    array_push(_tests,FF_theme_effective_record(_d,"button")==_d.universal);
    array_push(_tests,FF_theme_effective_record(_d,"title")==_d.universal);
    _d.mode="gradient_custom";
    array_push(_tests,FF_theme_effective_record(_d,"button")==_d.roles.button);
    _d.universal.bgc5=[-1,_a,_b,_a,_b];
    array_push(_tests,!FF_theme_validate(_d));
    var _default_bg=FF_theme_simple_default("bgc5",0.66);
    var _default_fg=FF_theme_simple_default("fgc5",1);
    array_push(_tests,FF_theme_valid_color5(_default_bg));
    array_push(_tests,array_equals(_default_bg[1],[0,0,0]) and array_equals(_default_bg[3],[64,64,64]));
    array_push(_tests,array_equals(_default_fg[1],[255,255,255]) and array_equals(_default_fg[3],[192,192,192]));
    array_push(_tests,FF_theme_ui_direction(_default_bg)==1 and FF_theme_ui_direction(_default_fg)==1);
    array_push(_tests,array_equals(FF_theme_ui_scaled(FF_theme_ui_norm(_default_bg[3]),64),_default_bg[3]));
    array_push(_tests,array_equals(FF_theme_ui_scaled(FF_theme_ui_norm(_default_fg[3]),192),_default_fg[3]));
    var _corners=[c_red,c_lime,c_blue,c_yellow];
    array_push(_tests,FF_theme_color_at(_corners[0],_corners[1],_corners[2],_corners[3],0,0)==_corners[0]);
    array_push(_tests,FF_theme_color_at(_corners[0],_corners[1],_corners[2],_corners[3],1,0)==_corners[1]);
    array_push(_tests,FF_theme_color_at(_corners[0],_corners[1],_corners[2],_corners[3],1,1)==_corners[2]);
    array_push(_tests,FF_theme_color_at(_corners[0],_corners[1],_corners[2],_corners[3],0,1)==_corners[3]);
    var _pressed=FF_theme_pressed_colors([c_white,c_black,c_black,c_white]);
    array_push(_tests,color_get_red(_pressed[0])>color_get_red(_pressed[1]) and _pressed[0]==_pressed[3] and _pressed[1]==_pressed[2]);
    var _vertical=FF_theme_gradient(1,_a,_b,1);
    var _diagonal_a=FF_theme_gradient(1,_a,_b,2), _diagonal_b=FF_theme_gradient(1,_a,_b,3);
    array_push(_tests,array_equals(_vertical[1],_vertical[2]) and array_equals(_vertical[3],_vertical[4]));
    array_push(_tests,array_equals(_diagonal_a[1],_a) and array_equals(_diagonal_a[3],_b));
    array_push(_tests,array_equals(_diagonal_b[2],_a) and array_equals(_diagonal_b[4],_b));
    // New color-only fields retain authored opacity unless explicitly edited.
    var _record={bgc5:FF_theme_gradient(0.37,_a,_b,1)};
    FF_theme_record_colors(_record,"bgc5",FF_theme_gradient(1,_b,_a,0));
    array_push(_tests,_record.bgc5[0]==0.37 and array_equals(_record.bgc5[1],_b));
    var _empty={};
    FF_theme_record_colors(_empty,"fgc5",FF_theme_gradient(1,_a,_b,0));
    array_push(_tests,_empty.fgc5_inherit_alpha==true and FF_theme_valid_record(_empty));
    array_push(_tests,!FF_theme_valid_record({bgc5_inherit_alpha:true}));
    var _names=FF_theme_preset_names();
    for(var i=0;i<array_length(_names);i++) {
        var _preset=FF_theme_defaults();
        _preset.universal=FF_theme_preset_record(i); _preset.preset=true;
        var _roundtrip=json_parse(json_stringify(_preset));
        array_push(_tests,FF_theme_validate(_roundtrip)
            and FF_theme_ui_direction(_roundtrip.universal.bgc5)==0
            and FF_theme_ui_direction(_roundtrip.universal.fgc5)==0);
    }
    var _black=array_create(4,c_black),_white=array_create(4,c_white);
    array_push(_tests,FF_theme_recovery_unsafe(_white,_white,1,1));
    array_push(_tests,FF_theme_recovery_unsafe(_black,_black,1,1));
    array_push(_tests,FF_theme_recovery_unsafe(_black,_white,1,0.1));
    array_push(_tests,!FF_theme_recovery_unsafe(_black,_white,0.1,1));
    array_push(_tests,!FF_theme_recovery_unsafe(_black,_white,1,1));
    array_push(_tests,!FF_theme_recovery_unsafe(_white,_black,1,1));
    array_push(_tests,!FF_theme_recovery_unsafe([c_black,c_white,c_white,c_black],[c_white,c_black,c_black,c_white],1,1));
    array_push(_tests,!FF_theme_recovery_unsafe(_black,[c_black,c_white,c_white,c_white],1,1));
    array_push(_tests,FF_theme_contrast_ratio(c_white,FF_theme_recovery_ink(c_white,c_white))>=3);
    array_push(_tests,FF_theme_contrast_ratio(c_black,FF_theme_recovery_ink(c_black,c_black))>=3);
    array_push(_tests,FF_theme_recovery_notice_alpha(0)==0 and FF_theme_recovery_notice_alpha(200)==0.8);
    array_push(_tests,FF_theme_recovery_notice_alpha(10200)==0.8 and FF_theme_recovery_notice_alpha(10400)==0);
    array_push(_tests,FF_theme_join_directory("C:/GameSave","faux_frames/backup/")=="C:/GameSave/faux_frames/backup/");
    array_push(_tests,FF_theme_join_directory("C:\\GameSave\\","faux_frames/backup/")=="C:/GameSave/faux_frames/backup/");
    var _dialog_node=FF_theme_dialog_component({theme_exempt:true,h_pct:0.075},0.20);
    array_push(_tests,_dialog_node.theme_exempt==false and _dialog_node.theme_recovery==true and _dialog_node.h_pct==0.20);
    var _mid=make_color_rgb(112,89,145),_pale=make_color_rgb(151,131,171);
    array_push(_tests,FF_theme_contrast_ratio(_mid,FF_theme_surface_ink(_mid,_pale))>=4.5);
    array_push(_tests,FF_theme_surface_ink(c_black,c_white)==c_white and FF_theme_surface_ink(c_white,c_black)==c_black);
    var _slot_bg=[c_black,c_white,c_white,c_black],_slot_ink=FF_theme_surface_text(_slot_bg,array_create(4,c_gray));
    array_push(_tests,FF_theme_contrast_ratio(_slot_bg[0],_slot_ink[0])>=4.5 and FF_theme_contrast_ratio(_slot_bg[1],_slot_ink[1])>=4.5);
    var _edge_label=FF_passive_label_bounds(390,290,120,40,400,300);
    array_push(_tests,_edge_label.x==276 and _edge_label.y==256 and _edge_label.w==120 and _edge_label.h==40);
    var _large_label=FF_passive_label_bounds(-20,-20,800,600,400,300);
    array_push(_tests,_large_label.x==4 and _large_label.y==4 and _large_label.w==392 and _large_label.h==292);
    var _pass=0;
    for(var i=0;i<array_length(_tests);i++) if(_tests[i]) _pass+=1;
    return {passed:_pass,total:array_length(_tests)};
}

#endregion


#region Shared UI theme editor prefab

function FF_theme_options(_names) {
    var _out=[];
    for(var i=0;i<array_length(_names);i++)
        array_push(_out,{val:_names[i],str:string_capital_all(string_replace_all(_names[i],"_"," "))});
    return _out;
}

function FF_theme_palette() {
    var _out=[{str:"White / Gray",rgb:c_white}];
    var _names=["Red","Scarlet","Orange","Amber","Yellow","Lime","Chartreuse","Leaf",
        "Green","Mint","Jade","Aqua","Cyan","Sky","Azure","Blue","Indigo","Violet",
        "Purple","Orchid","Magenta","Fuchsia","Rose","Crimson"];
    for(var i=0;i<24;i++)
        array_push(_out,{str:_names[i],rgb:make_color_hsv(round(i*256/24) mod 256,255,255)});
    return _out;
}

function FF_theme_ui_style(_cmp,_w,_h,_key="") {
    _cmp.w_pct=_w; _cmp.h_pct=_h; _cmp.fit_text=true;
    _cmp.theme_key=_key; _cmp.theme_last=undefined; _cmp.theme_exempt=true;
    _cmp.require_press=true; _cmp.press_owned=false;
    if(_key!="") _cmp.on_action=FF_theme_ui_action;
    return _cmp;
}

function FF_theme_ui_label(_str,_w=0.93,_h=0.06) {
    return FF_theme_ui_style(label_create([0,0,0,0],array_create(4,c_white),1,_str,[fa_center,fa_middle]),_w,_h);
}

function FF_theme_ui_dropdown(_options,_key,_w=0.45) {
    var _cmp=dropdown_create([0,0,0,0],array_create(4,c_black),0.9,
        array_create(4,c_white),1,_options,noone,true);
    _cmp.option_press=noone;
    _cmp.menu_cfg.keep_in_frame=true;
    return FF_theme_ui_style(_cmp,_w,0.075,_key);
}

function FF_theme_ui_slider(_key,_max,_w=0.44,_label="",_suffix="") {
    var _cmp=slider_create([0,0,0,0],array_create(4,c_black),0.85,
        array_create(4,c_white),1,_label,_suffix,_max,0,_max,noone,true);
    _cmp.num_dec=0; _cmp.endpoint_snap=0; _cmp.show_hover_value=false;
    return FF_theme_ui_style(_cmp,_w,0.07,_key);
}

function FF_theme_ui_picker(_key) {
    var _cmp=color_picker_create([0,0,0,0],array_create(4,c_black),0.85,
        array_create(4,c_white),1,FF_theme_palette(),noone,true);
    return FF_theme_ui_style(_cmp,0.37,0.075,_key);
}

function FF_theme_ui_button(_text,_key,_w=0.28) {
    return FF_theme_ui_style(button_create([0,0,0,0],array_create(4,c_black),0.85,
        array_create(4,c_white),1,_text,noone,true),_w,0.075,_key);
}

function FF_theme_ui_field(_label,_key,_w=0.25,_type=FF_input.posnum) {
    var _cmp=input_field_create([0,0,0,0],array_create(4,c_black),0.85,
        array_create(4,c_white),1,_label,_type,noone,true);
    _cmp.inp_cfg.limit=_type==FF_input.posnum ? 3 : 1024;
    return FF_theme_ui_style(_cmp,_w,0.075,_key);
}

function FF_theme_ui_select(_cmp,_index) {
    _cmp.opt_cfg.val=clamp(_index,0,array_length(_cmp.opt_cfg.arr)-1);
    _cmp.theme_last=_cmp.opt_cfg.val;
    if(_cmp.cmpnt_type==FF_component.drop) {
        _cmp.state=false; _cmp.opt_cfg.scrolly=0; _cmp.option_press=noone;
    }
}

function FF_theme_ui_number(_cmp,_number) {
    _cmp.val=round(_number); _cmp.theme_last=_cmp.val;
}

function FF_theme_ui_rgb_field(_cmp,_number) {
    _cmp.inp_cfg.str=string(round(_number));
    _cmp.theme_last=_cmp.inp_cfg.str;
}

function FF_theme_default_role_value(_role,_field) {
    // Prefer an actual authored component/frame from this host; missing role
    // falls back to a neutral palette without creating an override.
    var _list=global.ff.FF.frame.map_list, _key=_field=="bgc5" ? "bgc" : "fgc";
    var _alpha=_key=="bgc" ? "bga" : "fga";
    for(var i=0;i<ds_list_size(_list);i++) {
        var _e=_list[|i], _nodes=[];
        if(_role=="frame") _nodes=[_e];
        else if(_role=="title") _nodes=[_e.ttl_cfg];
        else if(_role=="title_text") _nodes=[_e.ttl_cfg.str_cfg];
        else if(_role=="console") _nodes=[_e.con_cfg];
        else {
            var _all=FF_component_tree_collect(_e,[]);
            for(var ix=0;ix<array_length(_all);ix++) {
                var _n=_all[ix];
                if(FF_theme_component_role(_n[$"cmpnt_type"])==_role and _n[$"theme_exempt"]!=true)
                    array_push(_nodes,_n);
            }
        }
        for(var ix=0;ix<array_length(_nodes);ix++) {
            var _n=_nodes[ix];
            if(_n[$"theme_exempt"]==true or is_string(_n[$"theme_sample_role"])) continue;
            var _original=_n[$("theme_original_"+_key)];
            if(is_array(_original)) return variable_clone(_original);
            var _cols=_n[$(_key+"_o")];
            if(!is_array(_cols)) _cols=_n[$_key];
            if(is_array(_cols) and array_length(_cols)==4 and is_real(_n[$_alpha]))
                return FF_theme_pack5(clamp(_n[$_alpha],0,1),_cols);
        }
    }
    var _rgb=_key=="bgc" ? [0,0,0] : [255,255,255];
    return [1,_rgb,_rgb,_rgb,_rgb];
}

// Native Everything Template frame palette. Unlike a scanned first button,
 // this is deterministic even when a host authors solid-black menu buttons.
function FF_theme_simple_default(_field,_alpha=1) {
    var _colors=global.ff.FF.color;
    var _a=_field=="bgc5" ? FF_theme_rgb(_colors.black.rgb) : FF_theme_rgb(_colors.white.rgb);
    var _b=_field=="bgc5" ? FF_theme_rgb(_colors.gray.darker.rgb) : FF_theme_rgb(_colors.gray.lighter.rgb);
    return FF_theme_gradient(_alpha,_a,_b,1);
}

function FF_theme_editor_value(_ed) {
    var _role=_ed.role.opt_cfg.arr[_ed.role.opt_cfg.val].val;
    var _field=_ed.element.opt_cfg.arr[_ed.element.opt_cfg.val].val;
    var _theme=global.ff.FF.theme;
    var _data=FF_theme_effective_record(_theme,_role);
    var _v=is_struct(_data) ? _data[$_field] : undefined;
    if(is_array(_v)) {
        var _copy=variable_clone(_v);
        if(_data[$(_field+"_inherit_alpha")]==true) {
            var _authored=FF_theme_default_role_value(_theme.mode=="gradient_custom" ? _role : "frame",_field);
            _copy[0]=_authored[0];
        }
        return _copy;
    }
    if(_theme.mode=="gradient_custom") return FF_theme_default_role_value(_role,_field);
    var _frame=FF_frame_get(_ed.uid),_alpha=1;
    if(is_struct(_frame)) {
        var _key=_field=="bgc5" ? "bgc" : "fgc";
        var _original=_frame[$("theme_original_"+_key)];
        var _authored=_frame[$(_key=="bgc" ? "bga" : "fga")];
        if(is_array(_original)) _alpha=_original[0];
        else if(is_real(_authored)) _alpha=_authored;
    }
    return FF_theme_simple_default(_field,_alpha);
}

function FF_theme_editor_store(_ed,_value,_alpha_changed=false) {
    var _role=_ed.role.opt_cfg.arr[_ed.role.opt_cfg.val].val;
    var _field=_ed.element.opt_cfg.arr[_ed.element.opt_cfg.val].val;
    var _theme=global.ff.FF.theme;
    if(_theme.mode=="gradient_custom") {
        if(FF_theme_role_set(_role,_field,_value)) _ed.value=variable_clone(_value);
    } else if(FF_theme_valid_color5(_value)) {
        if(!is_struct(_theme[$"universal"])) _theme.universal={};
        _theme.universal[$_field]=variable_clone(_value);
        _ed.value=variable_clone(_value);
        FF_theme_touch();
    }
    var _record=FF_theme_effective_record(_theme,_role);
    if(_alpha_changed and is_struct(_record) and variable_struct_exists(_record,_field+"_inherit_alpha"))
        variable_struct_remove(_record,_field+"_inherit_alpha");
    // A real edit immediately clears the displayed preset, without rebuilding
    // the rows or stealing focus from a slider/input currently being edited.
    FF_theme_ui_select(_ed.preset,0);
    FF_theme_manual_checkpoint();
}

function FF_theme_ui_norm(_rgb) {
    var _v=max(_rgb[0],_rgb[1],_rgb[2]);
    if(_v==0) return [255,255,255];
    return [round(_rgb[0]*255/_v),round(_rgb[1]*255/_v),round(_rgb[2]*255/_v)];
}

function FF_theme_ui_scaled(_rgb,_brightness) {
    return [round(_rgb[0]*_brightness/255),round(_rgb[1]*_brightness/255),round(_rgb[2]*_brightness/255)];
}

function FF_theme_ui_palette_index(_cmp,_rgb) {
    var _best=0,_distance=1000000000;
    for(var i=0;i<array_length(_cmp.opt_cfg.arr);i++) {
        var _col=FF_theme_rgb(_cmp.opt_cfg.arr[i].rgb);
        var _d=sqr(_col[0]-_rgb[0])+sqr(_col[1]-_rgb[1])+sqr(_col[2]-_rgb[2]);
        if(_d<_distance) { _best=i; _distance=_d; }
    }
    return _best;
}

function FF_theme_ui_direction(_v) {
    if(array_equals(_v[1],_v[2]) and array_equals(_v[3],_v[4])) return 1;
    if(array_equals(_v[1],_v[4]) and array_equals(_v[2],_v[3])) return 0;
    if(array_equals(_v[2],_v[4])) return 2;
    if(array_equals(_v[1],_v[3])) return 3;
    return 1;
}

function FF_theme_editor_sync() {
    var _rt=global.ff.FF, _ed=_rt.theme_editor;
    if(!is_struct(_ed)) return;
    var _e=FF_frame_get(_ed.uid);
    if(!is_struct(_e)) return;
    var _modes=FF_theme_modes(), _mode=0;
    for(var i=0;i<array_length(_modes);i++) if(_modes[i].val==_rt.theme.mode) _mode=i;
    FF_theme_ui_select(_ed.mode,_mode);
    var _role=_ed.role.opt_cfg.arr[_ed.role.opt_cfg.val].val;
    if(_mode==1 and (_role=="label" or _role=="title_text")) {
        FF_theme_ui_select(_ed.element,1); _ed.element.active=false;
    } else _ed.element.active=true;
    _ed.value=FF_theme_editor_value(_ed);
    var _v=_ed.value, _dir=FF_theme_ui_direction(_v);
    FF_theme_ui_select(_ed.direction,_dir);
    _ed.base_a=FF_theme_ui_norm(_v[_mode==2 ? 1 : (_dir==3 ? 2 : 1)]);
    _ed.base_b=FF_theme_ui_norm(_v[_dir==0 ? 2 : (_dir==3 ? 4 : 3)]);
    var _aa=_v[_mode==2 ? 1 : (_dir==3 ? 2 : 1)], _bb=_v[_dir==0 ? 2 : (_dir==3 ? 4 : 3)];
    FF_theme_ui_select(_ed.palette_a,FF_theme_ui_palette_index(_ed.palette_a,_ed.base_a));
    FF_theme_ui_select(_ed.palette_b,FF_theme_ui_palette_index(_ed.palette_b,_ed.base_b));
    FF_theme_ui_number(_ed.brightness_a,max(_aa[0],_aa[1],_aa[2]));
    FF_theme_ui_number(_ed.brightness_b,max(_bb[0],_bb[1],_bb[2]));
    FF_theme_editor_swatches(_ed);
    FF_theme_ui_number(_ed.alpha,_v[0]*100);
    var _rgb=_v[_ed.corner.opt_cfg.val+1];
    for(var i=0;i<3;i++) FF_theme_ui_rgb_field(_ed.rgb[i],_rgb[i]);
    var _preset_index=0,_names=FF_theme_preset_names();
    for(var i=0;i<array_length(_names);i++) if(_rt.theme[$"selected_preset"]==_names[i]) _preset_index=i+1;
    FF_theme_ui_select(_ed.preset,_preset_index);
    var _rows=[[_ed.mode_label,_ed.mode],[_ed.preset_label,_ed.preset]];
    if(_mode==1) array_push(_rows,[_ed.role_label,_ed.role,_ed.element]);
    else array_push(_rows,[_ed.field_label,_ed.element]);
    array_push(_rows,[_ed.alpha]);
    if(_mode==1) {
        array_push(_rows,[_ed.corner_label,_ed.corner]);
        array_push(_rows,_ed.rgb);
    } else {
        if(_mode==0) array_push(_rows,[_ed.direction_label,_ed.direction]);
        array_push(_rows,[_ed.palette_a,_ed.brightness_a]);
        if(_mode==0) array_push(_rows,[_ed.palette_b,_ed.brightness_b]);
    }
    _ed.brightness_a.str=_mode==2 ? "Brightness" : "Color 1 Brightness";
    _ed.reset_button.str=_mode==1 ? "Reset Component" : "Reset Palette";
    if(_mode==1) {
        var _sample=FF_theme_sample_get(_ed,_role);
        array_push(_rows,[_ed.sample_label,_sample]);
    }
    array_push(_rows,_ed.buttons);
    array_push(_rows,_ed.file_buttons);
    _ed.status.str=_rt.theme_status;
    if(_ed.status.str!="") array_push(_rows,[_ed.status]);
    _e.cmpnt_cfg.varr=_rows;
    // Keep the mode, palette selector and reset accessible even if the user
    // deliberately makes every ordinary foreground or background transparent.
    for(var iy=0;iy<array_length(_rows);iy++) for(var ix=0;ix<array_length(_rows[iy]);ix++) {
        var _node=_rows[iy][ix];
        if(is_string(_node[$"theme_sample_role"])) continue;
        _node.theme_recovery=true;
        if(_node[$"theme_simple_live"]!=true) {
            if(is_array(_node[$"bgc"])) _node.theme_original_bgc=FF_theme_pack5(_node.bga,_node.bgc);
            if(is_array(_node[$"fgc"])) _node.theme_original_fgc=FF_theme_pack5(_node.fga,_node.fgc);
            _node.theme_simple_live=true;
        }
    }
}

// Samples use native component factories wherever safe. No sample action can
// invoke host gameplay, settings persistence, bindings or inventory transfers.
function FF_theme_sample_noop(_cmp,_delta=0) { return noone; }

function FF_theme_sample_iterator(_cmp,_delta=0) {
    var _opt=_cmp.opt_cfg;
    _opt.val=clamp(_opt.val+_delta,_opt.val_mn,_opt.val_mx);
}

function FF_theme_sample_get(_ed,_role) {
    var _cached=_ed.samples[$_role];
    if(is_struct(_cached)) return _cached;
    var _xy=[0,0,0,0],_bg=FF_theme_default_role_value(_role,"bgc5"),_fg=FF_theme_default_role_value(_role,"fgc5");
    var _b=FF_theme_unpack(_bg),_f=FF_theme_unpack(_fg),_ba=_bg[0],_fa=_fg[0];
    var _options=[{str:"Option1",val:0},{str:"Option2",val:1},{str:"Option3",val:2}];
    var _sample=noone;
    switch(_role) {
        case "button": _sample=button_create(_xy,_b,_ba,_f,_fa,"Label",noone,true); break;
        case "slider":
            _sample=slider_create(_xy,_b,_ba,_f,_fa,"Label","%",50,0,100,noone,true);
            _sample.num_dec=0; _sample.show_hover_value=false; break;
        case "picker": _sample=picker_create(_xy,_b,_ba,_f,_fa,_options,noone,true); break;
        case "color_picker":
            _sample=color_picker_create(_xy,_b,_ba,_f,_fa,[{str:"Black",rgb:c_black},{str:"Gray",rgb:c_gray},{str:"White",rgb:c_white}],function(_cmp) {},true);
            break;
        case "iterator":
            _sample=iterator_create(_xy,_b,_ba,_f,_fa,{str:"Label",val:2,val_mn:1,val_mx:3},function(_cmp,_delta) {},true);
            _sample.on_action=FF_theme_sample_iterator; break;
        case "toggle": _sample=toggle_create(_xy,_b,_ba,_f,_fa,"Label",true,noone,true); break;
        case "dropdown":
            _sample=dropdown_create(_xy,_b,_ba,_f,_fa,_options,noone,true);
            _sample.menu_cfg.keep_in_frame=true; _sample.option_press=noone; break;
        case "input_field":
            _sample=input_field_create(_xy,_b,_ba,_f,_fa,"Label",FF_input.none,noone,true);
            _sample.inp_cfg.str="Label"; _sample.inp_cfg.limit=24; break;
        case "label": _sample=label_create(_xy,_f,_fa,"Label",[fa_center,fa_middle]); break;
        case "bind_button":
            _sample=FF_host_bind_button_create(_xy,_b,_ba,_f,_fa,ord("A"),FF_theme_sample_noop);
            _sample.str="Label"; break;
        case "entry_button":
            _sample=entry_button_create(_xy,_b,_ba,_f,_fa,"Label",noone,true);
            _sample.on_delete=FF_theme_sample_noop; break;
        default:
            // Structural examples are read-only and avoid creating extra registered
            // frames, surfaces, data structures or live inventory/binding state.
            _sample=preview_create(_xy,_b,_ba,_f,_fa,"",noone,true);
            _sample.ref={role:_role}; _sample.on_draw=FF_theme_sample_structure_draw;
            break;
    }
    _sample.w_pct=0.72; _sample.h_pct=0.075; _sample.fit_text=true;
    _sample.theme_sample_role=_role; _sample.require_press=true; _sample.press_owned=false;
    if(_role!="iterator") _sample.on_action=FF_theme_sample_noop;
    // The sample alpha must remain independent of the host frame's focus alpha.
    _sample.theme_sample_bga=_ba; _sample.theme_sample_fga=_fa;
    if(is_array(_sample[$"bgc"])) _sample.theme_original_bgc=FF_theme_pack5(_ba,_sample.bgc);
    if(is_array(_sample[$"fgc"])) _sample.theme_original_fgc=FF_theme_pack5(_fa,_sample.fgc);
    _ed.samples[$_role]=_sample;
    return _sample;
}

function FF_theme_sample_structure_draw(_cmp,_ref,_x,_y) {
    var _old_c=draw_get_color(),_old_a=draw_get_alpha(),_old_h=draw_get_halign(),_old_v=draw_get_valign();
    var _b=_cmp.bgc,_f=_cmp.fgc,_ba=_cmp.bga,_fa=_cmp.fga;
    var _x1=_cmp.xy[0]+3,_y1=_cmp.xy[1]+3,_x2=_cmp.xy[2]-3,_y2=_cmp.xy[3]-3;
    var _w=max(1,_x2-_x1),_h=max(1,_y2-_y1),_role=_ref.role;
    draw_set_halign(fa_center); draw_set_valign(fa_middle);
    switch(_role) {
        case "slot_grid": case "component_list":
            for(var i=0;i<3;i++) {
                var _l=_x1+i*_w/3+2,_r=_x1+(i+1)*_w/3-2;
                draw_set_alpha(_ba);
                FF_theme_rect(_l,_y1,_r,_y2,_b[0],_b[1],_b[2],_b[3],false);
                draw_set_alpha(_fa);
                FF_theme_rect(_l,_y1,_r,_y2,_f[0],_f[1],_f[2],_f[3],true);
                FF_theme_text((_l+_r)*0.5,_y,"Option"+string(i+1),_f[0],_f[1],_f[2],_f[3],_fa);
            }
            break;
        case "vertical_bar": case "horizontal_bar":
            var _vertical=_role=="vertical_bar";
            var _l=_vertical ? _x-_h*0.25 : _x1+_w*0.18;
            var _r=_vertical ? _x+_h*0.25 : _x2-_w*0.18;
            var _t=_vertical ? _y1 : _y-_h*0.24;
            var _bt=_vertical ? _y2 : _y+_h*0.24;
            draw_set_alpha(_fa);
            FF_theme_rect(_l,_t,_r,_bt,_f[0],_f[1],_f[2],_f[3],true);
            draw_set_alpha(_ba);
            FF_theme_rect(_l,_vertical ? lerp(_t,_bt,0.4) : _t,_vertical ? _r : lerp(_l,_r,0.6),_bt,_b[0],_b[1],_b[2],_b[3],false);
            break;
        case "horizontal_spacer": case "vertical_spacer":
            draw_set_alpha(_fa);
            if(_role=="horizontal_spacer") FF_theme_rect(_x1,_y-1,_x2,_y+1,_f[0],_f[1],_f[2],_f[3],false);
            else FF_theme_rect(_x-1,_y1,_x+1,_y2,_f[0],_f[1],_f[2],_f[3],false);
            break;
        case "frame": case "title": case "title_text":
            draw_set_alpha(_fa);
            FF_theme_rect(_x1,_y1,_x2,_role=="frame" ? _y1+_h*0.45 : _y2,_f[0],_f[1],_f[2],_f[3],true);
            FF_theme_text(_x,_role=="frame" ? _y1+_h*0.23 : _y,"Label",_f[0],_f[1],_f[2],_f[3],_fa);
            break;
        default:
            FF_theme_text(_x,_y,"Label",_f[0],_f[1],_f[2],_f[3],_fa);
            break;
    }
    draw_set_color(_old_c); draw_set_alpha(_old_a); draw_set_halign(_old_h); draw_set_valign(_old_v);
}

// Reusable prefab: host owns the tab/frame and its save transaction.
function FF_theme_ui_build(_e,_standalone=false) {
    var _rt=global.ff.FF;
    var _ed={uid:_e.uid,group:_e.tg_cfg.uid,standalone:_standalone,pending:noone,value:[1,[0,0,0],[0,0,0],[0,0,0],[0,0,0]]};
    _rt.theme_editor=_ed;
    _e.theme_exempt=true; _e.ttl_cfg.theme_exempt=true; _e.ttl_cfg.str_cfg.theme_exempt=true;
    _e.theme_simple_live=true; _e.ttl_cfg.theme_simple_live=true; _e.ttl_cfg.str_cfg.theme_simple_live=true;
    _e.theme_recovery=true;
    _ed.samples={};
    _e.cmpnt_cfg.marginx=4; _e.cmpnt_cfg.marginy=2;
    _e.cmpnt_cfg.hvalign=[fa_center,fa_middle]; _e.cmpnt_cfg.space_evenly=true;
    _e.cmpnt_cfg.theme_aligned_fill=true;
    _ed.mode_label=FF_theme_ui_side_label("Pattern:");
    _ed.preset_label=FF_theme_ui_side_label("Preset:");
    _ed.mode=FF_theme_ui_dropdown(FF_theme_modes(),"mode",0.55);
    _ed.role_label=FF_theme_ui_side_label("Component:");
    _ed.field_label=FF_theme_ui_side_label("Palette:");
    _ed.role=FF_theme_ui_dropdown(FF_theme_options(FF_theme_role_names()),"role",0.40);
    _ed.element=FF_theme_ui_dropdown([{val:"bgc5",str:"Background"},{val:"fgc5",str:"Foreground"}],"element",0.37);
    _ed.alpha=FF_theme_ui_slider("alpha",100,0.66,"Opacity","%");
    _ed.direction_label=FF_theme_ui_side_label("Direction:");
    _ed.direction=FF_theme_ui_dropdown([{val:0,str:"Horizontal"},{val:1,str:"Vertical"},{val:2,str:"Diagonal Forward"},{val:3,str:"Diagonal Backward"}],"direction",0.56);
    _ed.corner_label=FF_theme_ui_side_label("Corner:");
    _ed.corner=FF_theme_ui_dropdown([{val:0,str:"1 - Top Left"},{val:1,str:"2 - Top Right"},{val:2,str:"3 - Bottom Right"},{val:3,str:"4 - Bottom Left"}],"corner",0.56);
    _ed.rgb=[FF_theme_ui_field("R (0-255):","red"),FF_theme_ui_field("G (0-255):","green"),FF_theme_ui_field("B (0-255):","blue")];
    _ed.palette_a=FF_theme_ui_picker("palette_a"); _ed.palette_b=FF_theme_ui_picker("palette_b");
    _ed.brightness_a=FF_theme_ui_slider("brightness_a",255,0.39,"Color 1 Brightness");
    _ed.brightness_b=FF_theme_ui_slider("brightness_b",255,0.39,"Color 2 Brightness");
    _ed.sample_label=FF_theme_ui_side_label("Preview:");
    _ed.export_button=FF_theme_ui_button("Export JSON","export",0.26);
    _ed.reset_button=FF_theme_ui_button("Reset Palette","reset_role",0.26);
    _ed.preset=FF_theme_ui_dropdown(FF_theme_preset_options("Custom / Select preset"),"preset",0.55);
    _ed.restore_button=FF_theme_ui_button("Restore Edit","restore_edit",0.27);
    _ed.chaos_button=FF_theme_ui_button("Chaos","chaos",0.19);
    _ed.import_button=FF_theme_ui_button("Open JSON","import",0.26);
    _ed.buttons=[_ed.reset_button,_ed.restore_button,_ed.chaos_button];
    _ed.file_buttons=[_ed.import_button,_ed.export_button];
    if(_standalone) {
        array_push(_ed.file_buttons,FF_theme_ui_button("Save theme","save",0.19));
        array_push(_ed.file_buttons,FF_theme_ui_button("Revert","revert",0.19));
    }
    _ed.status=FF_theme_ui_label("",0.93,0.055);
    FF_theme_editor_sync();
}

function FF_theme_ui_action(_cmp) {
    var _rt=global.ff.FF, _ed=_rt.theme_editor;
    if(!is_struct(_ed) or !is_string(_cmp[$"theme_key"])) return;
    var _key=_cmp.theme_key, _value=true;
    switch(_cmp.cmpnt_type) {
        case FF_component.drop: case FF_component.col_pckr: _value=_cmp.opt_cfg.val; break;
        case FF_component.sldr: _value=round(_cmp.val); break;
        case FF_component.togl: _value=_cmp.state; break;
        case FF_component.inpf: _value=_cmp.inp_cfg.str; break;
    }
    if(_cmp.cmpnt_type!=FF_component.btn and _value==_cmp.theme_last) return;
    if(is_struct(_ed.pending)) return;
    _cmp.theme_last=_value;
    _ed.pending={key:_key,value:_value};
}

function FF_theme_ui_apply_pending() {
    var _rt=global.ff.FF, _ed=_rt.theme_editor;
    FF_theme_checkpoint_flush(false);
    if(!is_struct(_ed) or !is_struct(_ed.pending)) return;
    var _cmd=_ed.pending; _ed.pending=noone;
    if(!is_struct(FF_tab_active(_ed.group))) return;
    var _key=_cmd.key,_value=_cmd.value, _v=_ed.value;
    switch(_key) {
        case "mode":
            var _modes=FF_theme_modes(),_before=_rt.theme.mode;
            FF_theme_set_mode(_modes[_value].val);
            if(_before!=_rt.theme.mode) FF_theme_manual_checkpoint();
            return;
        case "role": case "element": case "corner": FF_theme_editor_sync(); return;
        case "reset_role":
            var _role=_ed.role.opt_cfg.arr[_ed.role.opt_cfg.val].val;
            var _field=_ed.element.opt_cfg.arr[_ed.element.opt_cfg.val].val;
            var _record=FF_theme_effective_record(_rt.theme,_role);
            if(is_struct(_record)) {
                variable_struct_remove(_record,_field);
                if(variable_struct_exists(_record,_field+"_inherit_alpha")) variable_struct_remove(_record,_field+"_inherit_alpha");
            }
            FF_theme_touch(); FF_theme_editor_sync(); return;
        case "save":
            _rt.theme_status=FF_theme_save() ? "Theme saved." : "Unable to save theme.";
            FF_theme_editor_sync(); return;
        case "revert":
            var _saved=FF_theme_read(FF_theme_path());
            FF_theme_replace(is_struct(_saved) ? _saved : FF_theme_defaults());
            _rt.theme_dirty=false; _rt.theme_status="Theme restored.";
            FF_theme_editor_sync(); return;
        case "efficient_toggle":
            var _before=_rt.theme.mode; FF_theme_set_efficient(_value);
            if(_before!=_rt.theme.mode) FF_theme_manual_checkpoint();
            return;
        case "preset":
            if(_value>0) FF_theme_apply_preset(_value);
            else FF_theme_editor_sync(); // Placeholder is not a destructive action.
            return;
        case "chaos": FF_theme_chaos(); return;
        case "restore_edit": FF_theme_restore_edit(); return;
        case "import": FF_theme_help_hide(); FF_theme_import_open(); return;
        case "import_cancel": FF_theme_import_close(); return;
        case "import_choose": FF_theme_import_choose(); return;
        case "import_browse": FF_theme_import_browse(); return;
        case "export": FF_theme_help_hide(); FF_theme_export_open(false); return;
        case "export_cancel": FF_theme_export_close(); return;
        case "export_next": FF_theme_export_open(true); return;
        case "export_back": FF_theme_export_open(false,true); return;
        case "export_write": FF_theme_export_write(); return;
        case "export_local": FF_theme_export_write(true); return;
        case "discord": url_open("https://discord.gg/HK2S69dPUA"); return;
        case "copy_discord": clipboard_set_text("https://discord.gg/HK2S69dPUA"); return;
        case "alpha": _v[0]=clamp(_value/100,0,1); break;
        case "red": case "green": case "blue":
            var _channel=_key=="red" ? 0 : (_key=="green" ? 1 : 2), _corner=_ed.corner.opt_cfg.val+1;
            var _num=_value=="" ? 0 : clamp(round(real(_value)),0,255);
            var _rgb=_v[_corner]; _rgb[_channel]=_num; _v[_corner]=_rgb;
            FF_theme_ui_rgb_field(_ed.rgb[_channel],_num);
            break;
        case "palette_a": case "palette_b": case "brightness_a": case "brightness_b": case "direction":
            if(_key=="palette_a") _ed.base_a=FF_theme_rgb(_ed.palette_a.opt_cfg.arr[_value].rgb);
            if(_key=="palette_b") _ed.base_b=FF_theme_rgb(_ed.palette_b.opt_cfg.arr[_value].rgb);
            var _a=FF_theme_ui_scaled(_ed.base_a,clamp(round(_ed.brightness_a.val),0,255));
            var _b=FF_theme_ui_scaled(_ed.base_b,clamp(round(_ed.brightness_b.val),0,255));
            if(_rt.theme_flat) _v[1]=_a;
            else _v=FF_theme_gradient(_v[0],_a,_b,_ed.direction.opt_cfg.val);
            break;
        default: return;
    }
    FF_theme_editor_store(_ed,_v,_key=="alpha");
    FF_theme_editor_swatches(_ed);
}

// Only editor hue pickers use this optional display value. Their option RGB
// remains the full-brightness hue for selection and persistence.
function FF_theme_editor_swatches(_ed) {
    var _a=FF_theme_ui_scaled(_ed.base_a,_ed.brightness_a.val);
    var _b=FF_theme_ui_scaled(_ed.base_b,_ed.brightness_b.val);
    _ed.palette_a.theme_swatch_rgb=make_color_rgb(_a[0],_a[1],_a[2]);
    _ed.palette_b.theme_swatch_rgb=make_color_rgb(_b[0],_b[1],_b[2]);
}

#endregion

#region Portable export dialog

function FF_theme_join_directory(_root,_relative) {
    _root=string_replace_all(_root,"\\","/");
    if(string_char_at(_root,string_length(_root))!="/") _root+="/";
    return _root+_relative;
}

function FF_theme_export_directory() {
    // working_directory may resolve to packaged assets; use the actual save root.
    return FF_theme_join_directory(game_save_id,FF_theme_backup_dir());
}

// Dialog rows use their own heights rather than the full editor's compact rows.
// Keep the same theme roles as ordinary UI; protect actionable text if unreadable.
function FF_theme_dialog_component(_cmp,_height) {
    _cmp.h_pct=_height;
    _cmp.theme_exempt=false;
    _cmp.theme_recovery=true;
    return _cmp;
}

function FF_theme_dialog_frame(_e) {
    _e.theme_exempt=false;
    _e.ttl_cfg.theme_exempt=false;
    _e.ttl_cfg.str_cfg.theme_exempt=false;
    _e.ttl_cfg.str_cfg.theme_recovery=true;
    _e.cmpnt_cfg.marginx=5; _e.cmpnt_cfg.marginy=4;
    _e.cmpnt_cfg.hvalign=[fa_center,fa_middle];
    FF_frame_set_size(_e.uid,0.68,0.42,FF_size_mode.relative,FF_size_mode.relative);
    FF_frame_set_constraints(_e.uid,1,1,760,340,true);
    FF_frame_anchor(_e.uid,0.5,0.5,0.5,0.5,0,0,true);
    return _e;
}

function FF_theme_normalize_path(_path) {
    var _out=string_replace_all(_path,"\\","/");
    return os_type==os_windows or os_type==os_macosx ? string_lower(_out) : _out;
}

function FF_theme_export_protected(_path) {
    var _absolute=FF_theme_normalize_path(_path),_save=FF_theme_normalize_path(FF_theme_join_directory(game_save_id,""));
    var _active=FF_theme_normalize_path(FF_theme_path());
    if(_absolute==_active or _absolute==_save+_active) return true;
    var _backup=FF_theme_normalize_path(FF_theme_backup_dir()),_name=string_lower(filename_name(_absolute));
    if(string_pos(_save+_backup,_absolute)==1 or string_pos(_backup,_absolute)==1)
        return _name=="last_edited.json" or string_pos("preset_",_name)==1;
    return false;
}

function FF_theme_export_filename(_raw) {
    var _name=string_trim(_raw);
    // Strip any supplied extensions; user chooses only a basename.
    var _dot=string_pos(".",_name);
    if(_dot>0) _name=string_copy(_name,1,_dot-1);
    var _out="";
    for(var i=1;i<=string_length(_name);i++) {
        var _ch=string_char_at(_name,i);
        if(string_pos(_ch,"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_- ")>0) _out+=_ch;
    }
    _out=string_trim(_out);
    return (_out=="" ? "ui_theme" : _out)+".json";
}

function FF_theme_export_close() {
    var _rt=global.ff.FF;
    if(FF_frame_get("FF Theme Export")!=noone) FF_modal_close("FF Theme Export");
    _rt.theme_export=noone;
    FF_theme_import_close();
}

function FF_theme_export_open(_filename,_back=false) {
    var _rt=global.ff.FF, _ex=_rt[$"theme_export"];
    if(!is_struct(_ex)) _ex={directory:FF_theme_export_directory(),filename:"ui_theme",stage:0};
    else if(_ex.stage==0 and is_struct(_ex[$"field"])) _ex.directory=_ex.field.inp_cfg.str;
    else if(_ex.stage==1 and is_struct(_ex[$"field"])) _ex.filename=_ex.field.inp_cfg.str;
    _rt.theme_export=_ex;
    var _e=FF_frame_get("FF Theme Export");
    if(_e==noone) {
        _e=FF_frame_create(640,220,"FF Theme Export");
        _e.bg=true; _e.fg=true; _e.mode=FF_content.cmpnt; _e.title=true; _e.focus=false;
        FF_theme_dialog_frame(_e);
    }
    _ex.stage=_filename ? 1 : 0;
    _ex.field=FF_theme_dialog_component(FF_theme_ui_field(_filename ? "File Name: (.json)" : "Save in:",_filename ? "export_name" : "export_dir",0.93,FF_input.none),0.21);
    _ex.field.inp_cfg.str=_filename ? _ex.filename : _ex.directory;
    _ex.field.allow_long_text=true;
    // No callback for editing path text; read the final field at the button.
    _ex.field.on_action=FF_theme_export_field_noop;
    var _native=os_type==os_windows or os_type==os_macosx;
    _ex.status=FF_theme_dialog_component(FF_theme_ui_label(_native ? (_filename ? "Save locally or choose another folder." : "Defaults to your saved UI theme library.")
        : "Exports are saved in the local UI theme library.",0.93,0.17),0.17);
    _e.cmpnt_cfg.varr=[[_ex.field],[_ex.status],
        [FF_theme_dialog_component(FF_theme_ui_button(_filename ? "Back" : "Cancel",_filename ? "export_back" : "export_cancel",0.32),0.20),
         FF_theme_dialog_component(FF_theme_ui_button(_filename ? "Export JSON..." : "Next",_filename ? "export_write" : "export_next",0.42),0.20)]];
    if(_filename and _native) array_push(_e.cmpnt_cfg.varr,
        [FF_theme_dialog_component(FF_theme_ui_button("Save to UI library","export_local",0.76),0.16)]);
    if(!_e.active) FF_modal_open(_e.uid,0.48);
}

function FF_theme_export_write(_local=false) {
    var _rt=global.ff.FF, _ex=_rt[$"theme_export"];
    if(!is_struct(_ex) or _ex.stage!=1) return;
    var _name=FF_theme_export_filename(_ex.field.inp_cfg.str), _path="";
    if(!_local and (os_type==os_windows or os_type==os_macosx)) {
        // Native file selection grants sandbox permission to the selected path.
        _path=get_save_filename_ext("Faux Frames theme|*.json",_name,_ex.directory,"Export Faux Frames theme");
        if(_path=="") return;
        if(string_lower(filename_ext(_path))!=".json") { _ex.status.str="Choose a filename ending in .json."; return; }
    } else {
        // A guaranteed sandbox-local route, independent of native picker behavior.
        _path=FF_theme_backup_dir()+_name;
        if(file_exists(_path)) { _ex.status.str="File exists. Choose another name."; return; }
    }
    if(FF_theme_export_protected(_path)) {
        _ex.status.str="That is a protected settings/recovery/preset file. Choose another filename."; return;
    }
    if(!FF_theme_write(_path,_rt.theme)) { _ex.status.str="Export failed. Choose another location."; return; }
    var _norm=FF_theme_normalize_path(_path);
    var _local_dir=FF_theme_normalize_path(FF_theme_backup_dir());
    var _absolute_dir=FF_theme_normalize_path(FF_theme_export_directory());
    var _copied=string_pos(_local_dir,_norm)==1 or string_pos(_absolute_dir,_norm)==1;
    // A file already in the library is its own copy. External exports retain
    // a separate non-overwriting local backup.
    if(!_copied) {
        var _backup=FF_theme_backup_dir()+"export_"+FF_theme_export_filename(filename_name(_path)), _suffix=1;
        while(file_exists(_backup)) {
            _backup=FF_theme_backup_dir()+"export_"+string(_suffix)+"_"+FF_theme_export_filename(filename_name(_path));
            _suffix+=1;
        }
        _copied=FF_theme_write(_backup,_rt.theme);
    }
    _rt.theme_status="Theme exported: "+filename_name(_path)+(_copied ? " (backup saved)" : " (backup failed)");
    FF_theme_export_close();
    FF_theme_editor_sync();
}

#endregion

function FF_theme_export_field_noop(_cmp) { return noone; }


#region Theme shortcut and pinned help

function FF_theme_set_mode(_mode) {
    var _rt=global.ff.FF;
    if(_mode!="gradient_simple" and _mode!="gradient_custom" and _mode!="efficient_simple") return;
    if(_rt.theme.mode==_mode) return;
    if(_rt.theme.mode!="efficient_simple") _rt.theme.gradient_mode=_rt.theme.mode;
    _rt.theme.mode=_mode;
    if(_mode!="efficient_simple") _rt.theme.gradient_mode=_mode;
    FF_theme_touch(); FF_theme_editor_sync();
}

function FF_theme_set_efficient(_enabled) {
    var _rt=global.ff.FF, _previous=_rt.theme[$"gradient_mode"];
    FF_theme_set_mode(_enabled ? "efficient_simple" : (_previous=="gradient_custom" ? "gradient_custom" : "gradient_simple"));
}

function FF_theme_display_button(_w=0.075) {
    var _cmp=toggle_create([0,0,0,0],array_create(4,c_black),0.85,
        array_create(4,c_white),1,"",global.ff.FF.theme_flat,noone,true);
    FF_theme_ui_style(_cmp,_w,0.075,"efficient_toggle");
    _cmp.theme_exempt=false; _cmp.square_in_slot=true;
    _cmp.theme_last=_cmp.state;
    global.ff.FF.theme_display_button=_cmp;
    return _cmp;
}

function FF_theme_display_sync() {
    var _rt=global.ff.FF, _cmp=_rt[$"theme_display_button"];
    if(is_struct(_cmp)) { _cmp.state=_rt.theme_flat; _cmp.theme_last=_cmp.state; }
}

function FF_theme_hit_rect(_xy,_mx,_my) {
    return is_array(_xy) and array_length(_xy)==4 and _mx>=_xy[0] and _mx<=_xy[2]
        and _my>=_xy[1] and _my<=_xy[3];
}

function FF_theme_help_hide() {
    var _rt=global.ff.FF, _e=FF_frame_get("FF Theme Help");
    if(is_struct(_e) and _e.active) FF_frame_close(_e.uid);
    _rt.theme_help_kind="";
}

// Hover popup is an actual overlay frame, so normal framework arbitration
// blocks click-through and the pointer may travel directly into the popup.
function FF_theme_help_tick() {
    var _rt=global.ff.FF,_ed=_rt.theme_editor;
    FF_theme_display_sync();
    if(!is_struct(_ed)) return;
    var _active=FF_tab_active(_ed.group);
    var _focused=window_has_focus() and !os_is_paused();
    if(!is_struct(_active) or FF_modal_top()!=noone or !_focused) {
        FF_theme_help_hide();
        if(!is_struct(_active) and is_struct(_rt[$"theme_export"])) FF_theme_export_close();
        return;
    }
    var _group=FF_tab_group_get(_ed.group),_tabs=_active.tg_cfg.xy;
    if(!is_struct(_group) or !is_array(_tabs)) { FF_theme_help_hide(); return; }
    var _tab=noone, _count=array_length(_group.members);
    if(_count>0) {
        var _tw=(_tabs[2]-_tabs[0])/_count;
        for(var i=0;i<_count;i++) if(_group.members[i]==_ed.uid) {
            _tab=[_tabs[0]+i*_tw,_tabs[1],_tabs[0]+(i+1)*_tw,_tabs[3]];
            break;
        }
    }
    var _mx=_rt.mouse_gui_x,_my=_rt.mouse_gui_y,_kind="",_trigger=noone;
    var _popup=FF_frame_get("FF Theme Help");
    var _old_kind=_rt[$"theme_help_kind"];
    if(is_struct(_popup) and _popup.active and FF_theme_hit_rect(_popup.xy,_mx,_my)) return;
    if(FF_theme_hit_rect(_tab,_mx,_my)) { _kind="tab"; _trigger=_tab; }
    else if(_active.uid==_ed.uid and FF_theme_hit_rect(_ed.export_button.xy,_mx,_my)) {
        _kind="export"; _trigger=_ed.export_button.xy;
    }
    if(_kind=="") { FF_theme_help_hide(); return; }
    if(_rt.frame.component_focus!=noone or _rt.frame.menu_override or
        mouse_check_button(mb_left) or mouse_check_button(mb_right)) {
        // Keep an already-open popup stable during its click gesture.
        if(!is_struct(_popup) or !_popup.active) return;
    }
    if(_popup==noone) {
        _popup=FF_frame_create(460,126,"FF Theme Help");
        _popup.mode=FF_content.cmpnt; _popup.bg=true; _popup.fg=true; _popup.bga=0.97;
        _popup.theme_exempt=false; _popup.focus=false;
        _popup.cmpnt_cfg.marginx=4; _popup.cmpnt_cfg.marginy=2;
        _popup.cmpnt_cfg.hvalign=[fa_center,fa_middle];
        _rt.theme_help_text=FF_theme_dialog_component(FF_theme_ui_label("",0.94,0.45),0.45);
        _popup.cmpnt_cfg.varr=[[_rt.theme_help_text],
            [FF_theme_dialog_component(FF_theme_ui_button("Open Discord","discord",0.42),0.30),
             FF_theme_dialog_component(FF_theme_ui_button("Copy invite","copy_discord",0.42),0.30)]];
        FF_frame_set_layer(_popup.uid,FF_layer.overlay);
    }
    if(_kind!=_old_kind or !_popup.active) {
        _rt.theme_help_kind=_kind;
        _rt.theme_help_text.str=_kind=="tab"
            ? "Powered by Faux Frames, by Fawhxl Studio.\nJoin Discord for the repository link and community."
            : "Portable theme: copy to the target app's save area\nfaux_frames/ui_theme.json, then restart. Repo link in Discord.";
    }
    var _w=min(480,max(1,_rt.runtime_width-8)),_h=min(136,max(1,_rt.runtime_height-8));
    var _x=clamp((_trigger[0]+_trigger[2]-_w)*0.5,4,max(4,_rt.runtime_width-_w-4));
    // Touch the trigger edge exactly, with no dead gap between hover regions.
    var _y=_trigger[3];
    if(_y+_h>_rt.runtime_height-4) _y=_trigger[1]-_h;
    _y=clamp(_y,4,max(4,_rt.runtime_height-_h-4));
    if(_popup.size_cfg.requested_w!=_w or _popup.size_cfg.requested_h!=_h)
        FF_frame_set_size(_popup.uid,_w,_h,FF_size_mode.fixed,FF_size_mode.fixed);
    if(!_popup.layout_cfg.enabled or _popup.layout_cfg.offset_x!=_x or _popup.layout_cfg.offset_y!=_y)
        FF_frame_anchor(_popup.uid,0,0,0,0,_x,_y,true);
    if(!_popup.active) FF_frame_open(_popup.uid,false);
}

#endregion


// Prefab-specific aligned rows: common centered track, side labels justified
// against its left edge, and enough room for slider ranges and native captions.
function FF_theme_ui_side_label(_text) {
    var _cmp=FF_theme_ui_label(_text,0.13);
    _cmp.theme_side_label=true;
    _cmp.hvalign=[fa_right,fa_middle];
    return _cmp;
}

function FF_theme_layout_item(_rows,_iy,_ix,_x1,_y1,_x2,_y2) {
    var _row=_rows[_iy],_cmp=_row[_ix],_rt=global.ff.FF;
    var _fw=max(1,_x2-_x1),_fh=max(1,_y2-_y1),_font=max(1,_rt.margin.STR_H);
    var _range=string_width("255")+_font+4;
    var _side=min(_fw*0.24,max(_fw*0.12,_range,string_width("Component:")+12));
    var _left=_x1+_side,_right=_x2-_side,_track=max(1,_right-_left);
    var _gap=max(6,_font*0.65),_count=0,_total=0,_extra=0,_caption=false;
    var _has_label=_row[0][$"theme_side_label"]==true;
    var _first=_has_label ? 1 : 0;
    for(var i=_first;i<array_length(_row);i++) {
        var _item=_row[i];
        _count+=1; _total+=max(0.01,_item.w_pct);
        if(_item.cmpnt_type==FF_component.sldr or _item.cmpnt_type==FF_component.inpf) _caption=true;
        if(i>_first and _item.cmpnt_type==FF_component.sldr) _extra+=_range;
    }
    // Divide full available height across visible rows, not authored nominal heights.
    var _row_h=_fh/max(1,array_length(_rows));
    var _pad=min(_row_h*0.10,max(2,_font*0.25));
    var _label_h=_caption ? min(round(_font*1.34),_row_h*0.44) : 0;
    var _body=max(1,min(_font*2.4,_row_h-2*_pad-_label_h));
    var _top=_y1+_iy*_row_h+(_row_h-_body-_label_h)*0.5+_label_h;
    var _xx1,_xx2;
    if(_has_label and _ix==0) {
        _xx1=_x1; _xx2=max(_xx1+1,_left-_gap);
    } else {
        var _usable=max(1,_track-max(0,_count-1)*_gap-_extra);
        var _cursor=_left;
        for(var i=_first;i<=_ix;i++) {
            var _item=_row[i];
            if(i>_first) _cursor+=_gap+(_item.cmpnt_type==FF_component.sldr ? _range : 0);
            var _width=_usable*max(0.01,_item.w_pct)/max(0.01,_total);
            if(i==_ix) { _xx1=_cursor; _xx2=i==array_length(_row)-1 ? _right : _cursor+_width; }
            _cursor+=_width;
        }
    }
    _cmp.xy=[round(_xx1),round(_top),max(round(_xx1)+1,round(_xx2)),max(round(_top)+1,round(_top+_body))];
    _cmp.bound=[_cmp.xy[0],_cmp.xy[1]-_label_h,_cmp.xy[2],_cmp.xy[3]];
    _cmp.w=_cmp.xy[2]-_cmp.xy[0]; _cmp.h=_cmp.xy[3]-_cmp.xy[1];
    if(_cmp.cmpnt_type==FF_component.lbl) _cmp.w_mx=_cmp.w;
}


#region Theme presets, recovery and import
// Relative writes resolve to the platform's GameMaker user save area.
function FF_theme_backup_dir() {
    if(!directory_exists("faux_frames")) directory_create("faux_frames");
    if(!directory_exists("faux_frames/backup")) directory_create("faux_frames/backup");
    return "faux_frames/backup/";
}

function FF_theme_preset_names() {
    return ["Spitfire","Terra","Coffee","Vampire","Glacier","Royal Dusk","Moonstone"];
}

function FF_theme_preset_record(_index) {
    // Horizontal background and foreground, separately applicable.
    var _colors=[
        [[186,48,15],[255,211,64],[5,5,5],[48,48,48]],
        [[5,28,68],[13,69,106],[91,172,108],[182,245,153]],
        [[47,25,17],[105,66,43],[231,195,151],[255,238,212]],
        [[25,9,24],[90,13,36],[255,190,201],[255,238,239]],
        [[12,38,64],[37,98,123],[159,229,255],[247,255,255]],
        [[29,15,56],[75,43,104],[220,173,255],[255,219,148]],
        [[28,34,46],[65,76,93],[206,223,242],[250,253,255]]
    ];
    var _p=_colors[_index];
    return {bgc5:FF_theme_gradient(1,_p[0],_p[1],0),fgc5:FF_theme_gradient(1,_p[2],_p[3],0),
        bgc5_inherit_alpha:true,fgc5_inherit_alpha:true};
}

function FF_theme_preset_path(_index) {
    var _names=FF_theme_preset_names();
    return FF_theme_backup_dir()+"preset_"+string_replace_all(string_lower(_names[_index])," ","_")+".json";
}

function FF_theme_seed_presets() {
    var _names=FF_theme_preset_names();
    for(var i=0;i<array_length(_names);i++) {
        var _path=FF_theme_preset_path(i);
        if(file_exists(_path)) {
            // Preserve player-modified preset RGB; add metadata to interim files.
            var _existing=FF_theme_read(_path);
            if(is_struct(_existing) and _existing[$"preset"]!=true) {
                _existing.preset=true; FF_theme_write(_path,_existing);
            }
            continue;
        }
        var _data=FF_theme_defaults();
        _data.universal=FF_theme_preset_record(i);
        _data.preset=true;
        FF_theme_write(_path,_data);
    }
}

function FF_theme_preset_options(_label) {
    var _out=[{str:_label,val:-1}],_names=FF_theme_preset_names();
    for(var i=0;i<array_length(_names);i++) array_push(_out,{str:_names[i],val:i});
    return _out;
}

// The recovery file is distinct from the active theme and from exported copies.
// Snapshot immediately in memory; debounce writes during continuous sliders.
function FF_theme_manual_checkpoint() {
    var _rt=global.ff.FF;
    _rt.theme_manual_checkpoint=variable_clone(_rt.theme);
    _rt.theme_checkpoint_due=current_time+300;
}

function FF_theme_checkpoint_flush(_force=false) {
    var _rt=global.ff.FF,_due=_rt[$"theme_checkpoint_due"];
    if(!is_real(_due) or _due<0 or (! _force and current_time<_due)) return;
    if(FF_theme_write(FF_theme_backup_dir()+"last_edited.json",_rt.theme_manual_checkpoint))
        _rt.theme_checkpoint_due=-1;
    else _rt.theme_checkpoint_due=current_time+3000;
}

function FF_theme_restore_edit() {
    var _rt=global.ff.FF;
    if(!is_struct(_rt.theme_manual_checkpoint)) {
        _rt.theme_status="No manual theme edit to restore.";
    } else {
        FF_theme_replace(_rt.theme_manual_checkpoint);
        _rt.theme_status="Last manual edit restored. Save to keep it active.";
    }
    FF_theme_editor_sync();
}

// Change RGB only; absent alpha overrides must continue to inherit each
// component's original alpha rather than replacing them with a shared value.
function FF_theme_record_colors(_record,_field,_colors) {
    var _old=_record[$_field],_next=variable_clone(_colors);
    if(is_array(_old)) _next[0]=_old[0];
    else _record[$(_field+"_inherit_alpha")]=true;
    _record[$_field]=_next;
}

// Apply both palettes to all roles of the current mode, preserving all alpha
// overrides and leaving the other mode's stored palette untouched.
function FF_theme_apply_preset_colors(_data,_name="") {
    var _rt=global.ff.FF,_t=_rt.theme,_fields=["bgc5","fgc5"];
    if(!is_struct(_data) or !is_struct(_data[$"universal"])
        or !FF_theme_valid_color5(_data.universal[$"bgc5"]) or !FF_theme_valid_color5(_data.universal[$"fgc5"])) return false;
    FF_theme_checkpoint_flush(true);
    if(_t.mode=="gradient_custom") {
        var _roles=FF_theme_role_names();
        for(var i=0;i<array_length(_roles);i++) {
            var _role=_roles[i];
            if(!is_struct(_t.roles[$_role])) _t.roles[$_role]={};
            for(var ix=0;ix<2;ix++) {
                if(ix==0 and (_role=="label" or _role=="title_text")) continue;
                FF_theme_record_colors(_t.roles[$_role],_fields[ix],_data.universal[$_fields[ix]]);
            }
        }
    } else {
        if(!is_struct(_t[$"universal"])) _t.universal={};
        for(var i=0;i<2;i++) FF_theme_record_colors(_t.universal,_fields[i],_data.universal[$_fields[i]]);
    }
    if(_name!="") _t.selected_preset=_name;
    else if(variable_struct_exists(_t,"selected_preset")) variable_struct_remove(_t,"selected_preset");
    FF_theme_touch(true);
    return true;
}

function FF_theme_apply_preset(_index) {
    var _rt=global.ff.FF,_names=FF_theme_preset_names();
    if(_index<1 or _index>array_length(_names)) return;
    var _name=_names[_index-1],_data=FF_theme_read(FF_theme_preset_path(_index-1));
    _rt.theme_status=FF_theme_apply_preset_colors(_data,_name) ? _name+" applied. Opacity retained." : "Preset file missing or invalid.";
    FF_theme_editor_sync();
}

function FF_theme_chaos_rgb() {
    return [irandom(255),irandom(255),irandom(255)];
}

function FF_theme_chaos_colors(_custom) {
    if(_custom) return [1,FF_theme_chaos_rgb(),FF_theme_chaos_rgb(),FF_theme_chaos_rgb(),FF_theme_chaos_rgb()];
    return FF_theme_gradient(1,FF_theme_chaos_rgb(),FF_theme_chaos_rgb(),irandom(3));
}

function FF_theme_chaos() {
    var _rt=global.ff.FF,_t=_rt.theme,_roles=FF_theme_role_names(),_fields=["bgc5","fgc5"];
    FF_theme_checkpoint_flush(true);
    if(!is_struct(_t[$"universal"])) _t.universal={};
    for(var i=0;i<2;i++) FF_theme_record_colors(_t.universal,_fields[i],FF_theme_chaos_colors(false));
    for(var i=0;i<array_length(_roles);i++) {
        var _role=_roles[i];
        if(!is_struct(_t.roles[$_role])) _t.roles[$_role]={};
        for(var ix=0;ix<2;ix++) {
            if(ix==0 and (_role=="label" or _role=="title_text")) continue;
            FF_theme_record_colors(_t.roles[$_role],_fields[ix],FF_theme_chaos_colors(true));
        }
    }
    var _modes=FF_theme_modes(),_mode=_modes[irandom(array_length(_modes)-1)].val;
    _t.mode=_mode;
    if(_mode!="efficient_simple") _t.gradient_mode=_mode;
    FF_theme_touch();
    _rt.theme_status="Chaos applied. Restore Edit recovers your work.";
    FF_theme_editor_sync();
}

function FF_theme_import_path(_path) {
    var _rt=global.ff.FF,_data=FF_theme_read(_path);
    if(!is_struct(_data)) {
        _rt.theme_status="Invalid or unreadable theme. Nothing changed.";
    } else if(_data[$"preset"]==true
        and is_struct(_data[$"universal"]) and is_array(_data.universal[$"bgc5"]) and is_array(_data.universal[$"fgc5"])) {
        var _name="",_names=FF_theme_preset_names();
        for(var i=0;i<array_length(_names);i++)
            if(string_lower(filename_name(_path))==filename_name(FF_theme_preset_path(i))) _name=_names[i];
        FF_theme_apply_preset_colors(_data,_name);
        _rt.theme_status="Preset opened: "+filename_name(_path)+". Opacity retained.";
    } else {
        FF_theme_replace(_data);
        _rt.theme_status="Theme opened: "+filename_name(_path)+". Save to keep it active.";
    }
    FF_theme_import_close();
    FF_theme_editor_sync();
}

function FF_theme_import_close() {
    if(FF_frame_get("FF Theme Import")!=noone) FF_modal_close("FF Theme Import");
    global.ff.FF.theme_import=noone;
}

function FF_theme_import_open() {
    var _rt=global.ff.FF,_dir=FF_theme_backup_dir();
    // Always show the persistent local library first. Native dialogs may
    // ignore their initial directory; external browsing is explicitly opt-in.
    FF_theme_seed_presets();
    var _options=[],_file=file_find_first(_dir+"*.json",0);
    while(_file!="") {
        var _name=filename_name(_file);
        array_push(_options,{str:_name,val:_name});
        _file=file_find_next();
    }
    file_find_close();
    var _has_local=array_length(_options)>0;
    if(!_has_local) array_push(_options,{str:"No saved UI themes",val:""});
    var _e=FF_frame_get("FF Theme Import");
    if(_e==noone) {
        _e=FF_frame_create(640,220,"FF Theme Import");
        _e.bg=true; _e.fg=true; _e.mode=FF_content.cmpnt; _e.title=true; _e.focus=false;
        FF_theme_dialog_frame(_e);
    }
    var _picker=FF_theme_dialog_component(FF_theme_ui_dropdown(_options,"",0.88),0.20);
    _picker.on_action=FF_theme_sample_noop;
    _rt.theme_import={picker:_picker};
    var _open=FF_theme_dialog_component(FF_theme_ui_button("Open JSON","import_choose",0.42),0.20);
    _open.active=_has_local;
    _e.cmpnt_cfg.varr=[[FF_theme_dialog_component(FF_theme_ui_label("Saved UI themes and presets"),0.15)],[_picker],
        [FF_theme_dialog_component(FF_theme_ui_button("Cancel","import_cancel",0.32),0.20),_open]];
    if(os_type==os_windows or os_type==os_macosx)
        array_push(_e.cmpnt_cfg.varr,[FF_theme_dialog_component(FF_theme_ui_button("Browse other files...","import_browse",0.76),0.16)]);
    if(!_e.active) FF_modal_open(_e.uid,0.48);
}

function FF_theme_import_browse() {
    if(os_type!=os_windows and os_type!=os_macosx) return;
    var _path=get_open_filename_ext("Faux Frames theme|*.json","",FF_theme_export_directory(),"Open Faux Frames theme");
    if(_path!="") FF_theme_import_path(_path);
}

function FF_theme_import_choose() {
    var _im=global.ff.FF[$"theme_import"];
    if(!is_struct(_im)) return;
    var _name=_im.picker.opt_cfg.arr[_im.picker.opt_cfg.val].val;
    if(_name!="") FF_theme_import_path(FF_theme_backup_dir()+_name);
}
#endregion


#region Scoped readability recovery and meta console

function FF_theme_meta_color() { return make_color_rgb(255,0,255); }

function FF_theme_recovery_enabled(_node) {
    if(is_string(_node[$"theme_sample_role"]) or _node[$"theme_recovery"]!=true) return false;
    if(_node[$"theme_recovery_ui_only"]==true) {
        var _ed=global.ff.FF[$"theme_editor"];
        if(!is_struct(_ed)) return false;
        var _active=FF_tab_active(_ed.group);
        return is_struct(_active) and _active.uid==_ed.uid;
    }
    return true;
}

function FF_theme_recovery_notice() {
    var _rt=global.ff.FF;
    if(_rt.theme_recovery_notified) return;
    _rt.theme_recovery_notified=true;
    _rt.theme_recovery_notice_start=current_time;
}

// Relative luminance. Detection uses a majority of samples below 2:1;
// corrected foreground shades target 3:1 when possible.
function FF_theme_contrast_channel(_v) {
    var _s=_v/255;
    return _s<=0.04045 ? _s/12.92 : power((_s+0.055)/1.055,2.4);
}
function FF_theme_contrast_luma(_c) {
    return 0.2126*FF_theme_contrast_channel(color_get_red(_c))
        +0.7152*FF_theme_contrast_channel(color_get_green(_c))
        +0.0722*FF_theme_contrast_channel(color_get_blue(_c));
}
function FF_theme_contrast_ratio(_bg,_fg,_alpha=1) {
    var _a=FF_theme_contrast_luma(_bg),_b=FF_theme_contrast_luma(merge_color(_bg,_fg,clamp(_alpha,0,1)));
    return (max(_a,_b)+0.05)/(min(_a,_b)+0.05);
}
function FF_theme_contrast_min(_bg,_fg,_alpha=1,_all_pairs=false) {
    if(!is_array(_bg) or !is_array(_fg) or array_length(_bg)!=4 or array_length(_fg)!=4) return 21;
    var _min=21;
    for(var i=0;i<4;i++) {
        if(_all_pairs) {
            for(var ix=0;ix<4;ix++) _min=min(_min,FF_theme_contrast_ratio(_bg[i],_fg[ix],_alpha));
        } else _min=min(_min,FF_theme_contrast_ratio(_bg[i],_fg[i],_alpha));
    }
    var _mb=merge_color(merge_color(_bg[0],_bg[2],0.5),merge_color(_bg[1],_bg[3],0.5),0.5);
    var _mf=merge_color(merge_color(_fg[0],_fg[2],0.5),merge_color(_fg[1],_fg[3],0.5),0.5);
    return min(_min,FF_theme_contrast_ratio(_mb,_mf,_alpha));
}
// A single similar gradient corner is not sufficient. Require a majority
// of corresponding corners and the center to be low contrast, or near-zero ink.
function FF_theme_recovery_unsafe(_bg,_fg,_ba,_fa) {
    if(_fa<0.20) return true;
    if(!is_array(_bg) or !is_array(_fg) or array_length(_bg)!=4 or array_length(_fg)!=4) return false;
    var _bad=0;
    for(var i=0;i<4;i++) if(FF_theme_contrast_ratio(_bg[i],_fg[i],_fa)<2) _bad++;
    var _mb=merge_color(merge_color(_bg[0],_bg[2],0.5),merge_color(_bg[1],_bg[3],0.5),0.5);
    var _mf=merge_color(merge_color(_fg[0],_fg[2],0.5),merge_color(_fg[1],_fg[3],0.5),0.5);
    if(FF_theme_contrast_ratio(_mb,_mf,_fa)<2) _bad++;
    return _bad>=3;
}

// Retain the configured foreground hue; invert its brightness relative to
// the corresponding background. Nudge toward a readable shade only when
// the inverted brightness alone is insufficient (e.g. middle gray).
function FF_theme_recovery_ink(_bg,_fg) {
    var _v=255-max(color_get_red(_bg),color_get_green(_bg),color_get_blue(_bg));
    var _rgb=FF_theme_rgb(_fg),_peak=max(_rgb[0],_rgb[1],_rgb[2]);
    var _base=_peak==0 ? [255,255,255] : FF_theme_ui_norm(_rgb);
    var _scaled=FF_theme_ui_scaled(_base,_v);
    var _ink=make_color_rgb(_scaled[0],_scaled[1],_scaled[2]);
    if(FF_theme_contrast_ratio(_bg,_ink)>=3) return _ink;
    var _target=FF_theme_contrast_ratio(_bg,c_white)>FF_theme_contrast_ratio(_bg,c_black) ? c_white : c_black;
    for(var i=1;i<=20;i++) {
        var _candidate=merge_color(_ink,_target,i/20);
        if(FF_theme_contrast_ratio(_bg,_candidate)>=3) return _candidate;
    }
    return _target;
}

function FF_theme_recovery_palette(_bg,_fg) {
    var _out=[];
    for(var i=0;i<4;i++) array_push(_out,FF_theme_recovery_ink(_bg[i],_fg[i]));
    return _out;
}
function FF_theme_recovery_node(_node,_role) {
    var _bg=_node[$"bgc"],_fg=_node[$"fgc"];
    if(!is_array(_fg) or array_length(_fg)!=4) return;
    var _frame=global.ff.FF.frame.drawing_frame;
    var _parent=is_struct(_frame) and _frame!=_node and _frame[$"bg"]==true ? _frame[$"bgc"] : undefined;
    var _external=_role=="label" or _role=="slider" or _role=="input_field";
    var _local=is_array(_bg) and _role!="label" and FF_theme_recovery_unsafe(_bg,_fg,_node.bga,_node.fga);
    var _outer=_external and is_array(_parent) and FF_theme_recovery_unsafe(_parent,_fg,1,_node.fga);
    if(!_local and !_outer) return;
    var _against=_outer ? _parent : _bg;
    if(!is_array(_against)) return;
    _node.fgc=FF_theme_recovery_palette(_against,_fg);
    _node.fga=1; _node.theme_safe_fgc=1;
    if(is_array(_node[$"fgc_o"])) _node.fgc_o=variable_clone(_node.fgc);
    FF_theme_recovery_notice();
}

// Protect only the text of the UI tab, without repainting its background
// or changing the selected-tab fill and other tabs' palettes.
function FF_theme_recovery_tab_text(_e,_uid,_x,_y,_bg,_fg,_alpha) {
    var _ed=global.ff.FF[$"theme_editor"],_ink=_fg,_a=_alpha;
    if(is_struct(_ed) and _e.tg_cfg.uid==_ed.group and _uid==_ed.uid
        and FF_theme_recovery_unsafe(_bg,_fg,1,_alpha)) {
        _ink=FF_theme_recovery_palette(_bg,_fg); _a=1;
        FF_theme_recovery_notice();
    }
    FF_theme_text(_x,_y,string(_uid),_ink[0],_ink[1],_ink[2],_ink[3],_a);
}

function FF_theme_recovery_title_begin(_e,_ttl) {
    var _ed=global.ff.FF[$"theme_editor"];
    if(!is_struct(_ed) or _e.uid!=_ed.uid) return undefined;
    var _edge=FF_theme_recovery_unsafe(_ttl.bgc,_ttl.fgc,_ttl.bga,_ttl.fga);
    var _text=FF_theme_recovery_unsafe(_ttl.bgc,_ttl.str_cfg.fgc,_ttl.bga,FF_theme_focus_alpha(_ttl.str_cfg,"fgc",_ttl.bga));
    if(!_edge and !_text) return undefined;
    var _old={bgc:_ttl.bgc,fgc:_ttl.fgc,bgc_o:_ttl.bgc_o,fgc_o:_ttl.fgc_o,bga:_ttl.bga,fga:_ttl.fga,
        text:_ttl.str_cfg.fgc,text_alpha:_ttl.str_cfg.fga,text_safe:_ttl.str_cfg[$"theme_safe_fgc"]};
    if(_edge) {
        _ttl.fgc=FF_theme_recovery_palette(_ttl.bgc,_ttl.fgc);
        _ttl.fgc_o=variable_clone(_ttl.fgc); _ttl.fga=1;
    }
    if(_text) {
        _ttl.str_cfg.fgc=FF_theme_recovery_palette(_ttl.bgc,_ttl.str_cfg.fgc);
        _ttl.str_cfg.fga=1; _ttl.str_cfg.theme_safe_fgc=1;
    }
    FF_theme_recovery_notice();
    return _old;
}
function FF_theme_recovery_title_end(_ttl,_old) {
    if(!is_struct(_old)) return;
    _ttl.bgc=_old.bgc; _ttl.fgc=_old.fgc; _ttl.bgc_o=_old.bgc_o; _ttl.fgc_o=_old.fgc_o;
    _ttl.bga=_old.bga; _ttl.fga=_old.fga;
    _ttl.str_cfg.fgc=_old.text; _ttl.str_cfg.fga=_old.text_alpha; _ttl.str_cfg.theme_safe_fgc=_old.text_safe;
}

function FF_theme_meta_console(_e) {
    var _nodes=[_e,_e.ttl_cfg,_e.ttl_cfg.str_cfg,_e.con_cfg];
    for(var i=0;i<array_length(_nodes);i++) {
        var _n=_nodes[i];
        _n.theme_exempt=true;
        _n.bgc=array_create(4,c_black); _n.fgc=array_create(4,FF_theme_meta_color());
        _n.bga=0.8; _n.fga=1;
        if(is_array(_n[$"bgc_o"])) _n.bgc_o=array_create(4,c_black);
        if(is_array(_n[$"fgc_o"])) _n.fgc_o=array_create(4,FF_theme_meta_color());
    }
}

function FF_theme_recovery_notice_alpha(_elapsed) {
    return 0.8*clamp(min(_elapsed/200,(10400-_elapsed)/200),0,1);
}

// Non-interactive cursor overlay, independent of theme and input ownership.
function FF_theme_recovery_notice_draw() {
    var _rt=global.ff.FF,_start=_rt[$"theme_recovery_notice_start"];
    if(!is_real(_start) or _start<0) return;
    var _elapsed=current_time-_start;
    if(_elapsed>=10400) { _rt.theme_recovery_notice_start=-1; return; }
    var _opacity=FF_theme_recovery_notice_alpha(_elapsed);
    if(_opacity<=0) return;
    var _a=draw_get_alpha(),_c=draw_get_color(),_h=draw_get_halign(),_v=draw_get_valign(),_f=draw_get_font();
    var _meta_font=_rt[$"host_meta_font"];
    draw_set_font(is_undefined(_meta_font) ? -1 : _meta_font); draw_set_halign(fa_left); draw_set_valign(fa_top);
    var _heading="[META] READABILITY EXCEPTION";
    var _msg="High contrast exceptions are active on the Settings > UI recovery route so you can still find and control your theme. Once you're done torturing yourself, feel free to set a proper theme. Sorry for intruding on your otherwise uninhibited experience.";
    var _vw=max(1,display_get_gui_width()),_vh=max(1,display_get_gui_height());
    var _pad=10,_gap=14,_width=min(440,max(1,_vw-24)),_textw=max(1,_width-2*_pad);
    var _sep=max(1,string_height("M")+2);
    var _height=2*_pad+string_height_ext(_heading,_sep,_textw)+6+string_height_ext(_msg,_sep,_textw);
    var _mx=device_mouse_x_to_gui(0),_my=device_mouse_y_to_gui(0),_x=_mx+_gap,_y=_my+_gap;
    if(_x+_width>_vw-4) _x=_mx-_gap-_width;
    if(_y+_height>_vh-4) _y=_my-_gap-_height;
    _x=clamp(_x,4,max(4,_vw-_width-4)); _y=clamp(_y,4,max(4,_vh-_height-4));
    draw_set_alpha(_opacity); draw_set_color(c_black);
    draw_rectangle(_x,_y,_x+_width,_y+_height,false);
    draw_set_color(FF_theme_meta_color());
    draw_rectangle(_x,_y,_x+_width,_y+_height,true);
    draw_text_ext(_x+_pad,_y+_pad,_heading,_sep,_textw);
    draw_text_ext(_x+_pad,_y+_pad+string_height_ext(_heading,_sep,_textw)+6,_msg,_sep,_textw);
    draw_set_font(_f); draw_set_alpha(_a); draw_set_color(_c); draw_set_halign(_h); draw_set_valign(_v);
}

#endregion
