// Frame identity, state and appearance. Layout is initialized by gui_frame_create().
function FFFrame(_w, _h, _uid) constructor {
    
    #region Defaults
    
    w = _w
    h = _h
    uid = _uid
    frame_index = noone
    registered = false
    creation_serial = -1
    tab_order = noone
    bg = false
    fg = false
    active = false
    drag = false
    autodrag = false
    focus = false
    focus_lock = false
    pointer_enabled = true
    self.layer = FF_layer.normal
    modal_dim = 0.45
    layout_cfg = new FFFrameLayout()
    size_cfg = new FFFrameSize(_w,_h)
    resize_gesture = false
    drag_gesture = false
    scroll = false
    resize = false
    resize_w = true      // Resize_w and h are true 
    resize_h = true      // Because they depend on resize anyway
    autosize = false
    title = false
    xbtn = false
    pbtn = false
    mbtn = false
    output = false
    input = false
    drag_override = false
    tab_group = false
    owner = noone     // Player Specific Frame
    bga = 1
    bgc = [global.ff.FF.color.black.rgb,global.ff.FF.color.black.rgb,global.ff.FF.color.gray.darker.rgb,global.ff.FF.color.gray.darker.rgb]
    fga = 1
    fgc = [global.ff.FF.color.white.rgb,global.ff.FF.color.white.rgb,global.ff.FF.color.gray.lighter.rgb,global.ff.FF.color.gray.lighter.rgb]
    
    #endregion
    
}

function gui_frame_create(w, h, uid) {

	#region Init
    
	    // Args

	    if(global.ff.FF.debug) trace("Begin Create Frame: " + uid)
    
	    // Replace a matching UID through the registry so focus and indexes remain valid.
        var gfi = get_frame(uid)
        if(gfi != noone) FF_frame_remove_at(gfi,false)

        // The DS list owns draw order; the struct registry owns stable UID lookup.
        var registry = global.ff.FF.frame
        var focused = FF_frame_at(registry.focus)
        var i = ds_list_size(registry.map_list)
        var e = new FFFrame(w, h, uid)
        e.frame_index = i
        e.registered = true
        e.creation_serial = registry.next_frame_serial
        registry.next_frame_serial += 1
        // New normal frames are inserted below overlay and modal layers.
        for(var ix = 0; ix < i; ix++) {
            var other_frame = registry.map_list[|ix]
            if(FF_frame_layer(other_frame) > e.layer) {
                i = ix
                break
            }
        }
        if(i == ds_list_size(registry.map_list)) ds_list_add(registry.map_list,e)
        else ds_list_insert(registry.map_list,i,e)
        FF_frame_reindex(i)
        if(focused != noone) registry.focus = focused.frame_index
        registry.by_uid[$string(uid)] = e
        if(registry.drawing_frame != noone) registry.draw_break = true

    #endregion

	#region Init XX/YY/W/H // Updatees
    
	    // Frame Auto Align
	    e.hvalign = [fa_middle,fa_center]
    
	    var w2 = e.w/2
	    var h2 = e.h/2
    
	    // Use: when we want to refrence frame from center origin
	    e.xy = []
	    e.xy[0] = global.ff.FF.margin.RW2 - w2                              // Updatee
	    e.xy[1] = global.ff.FF.margin.RH2 - h2                              // Updatee
	    e.xy[2] = e.xy[0] + e.w                     // Updatee
	    e.xy[3] = e.xy[1] + e.h                     // Updatee
	    e.wo = e.w                                      // Updatee
	    e.ho = e.h                                      // Updatee
	    e.xx = lerp(e.xy[0],e.xy[2],0.5)            // Updatee
	    e.yy = lerp(e.xy[1],e.xy[3],0.5)            // Updatee
	    e.marginx = global.ff.FF.margin.BG
	    e.marginy = global.ff.FF.margin.BG
	    e.content_ho = 0

	#endregion

	#region Label/Tab Defaults;
    
	    e.ttl_cfg = {}
	    var ttl = e.ttl_cfg
	    ttl.uid = string(uid)
	    ttl.xy = []
	    ttl.xy[0] = (e.xy[0])                           // Updatee
	    ttl.xy[1] = (e.xy[1])                           // Updatee
	    ttl.xy[2] = (e.xy[2])                           // Updatee
	    ttl.xy[3] = ((e.xy[1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	    ttl.w = ttl.xy[2]-ttl.xy[0]                 // Updatee
	    ttl.h = ttl.xy[3]-ttl.xy[1]                 // Updatee
	    ttl.xx = lerp(ttl.xy[0],ttl.xy[2],0.5)      // Updatee
	    ttl.yy = lerp(ttl.xy[1],ttl.xy[3],0.5)      // Updatee
	    ttl.w_mn = string_width(ttl.uid)                // label_active min width (for minimizing frame)
	    ttl.bga = 1
	    ttl.bgc = [c_dkgray,c_dkgray,c_black,c_black]
	    ttl.fga = 1
	    ttl.fgc = [c_ltgray,c_ltgray,c_white,c_white]
	    ttl.bgc_o = []
	    ttl.bgc_o = array_dupe(ttl.bgc_o,ttl.bgc)
	    ttl.fgc_o = []
	    ttl.fgc_o = array_dupe(ttl.fgc_o,ttl.fgc)
	    ttl.str_cfg = {}
	    ttl.str_cfg.bga = ttl.bga
	    ttl.str_cfg.bgc = ttl.bgc
	    ttl.str_cfg.fga = ttl.fga
	    ttl.str_cfg.fgc = ttl.fgc
	    ttl.pbtn = false
	    ttl.mbtn = false
	    e.tg_cfg = {}
	    var tg = e.tg_cfg
	    tg.uid = noone
	    tg.xy = []
	    tg.xy[0] = (e.xy[0])                            // Updatee
	    tg.xy[1] = (ttl.xy[3])                          // Updatee
	    tg.xy[2] = (e.xy[2])                            // Updatee
	    tg.xy[3] = ((tg.xy[1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	    tg.w = tg.xy[2]-tg.xy[0]                    // Updatee
	    tg.h = tg.xy[3]-tg.xy[1]                    // Updatee
	    tg.xx = lerp(tg.xy[0],tg.xy[2],0.5)         // Updatee
	    tg.yy = lerp(tg.xy[0],tg.xy[2],0.5)         // Updatee

	#endregion

	#region Content Inits
    
	    // Content Mode Flag
	    e.mode = FF_content.none
    
	    #region Console Defaults
        
	        e.con_cfg = {}
        
	        // Console
	        var con = e.con_cfg
	        con.fga = e.fga
	        con.fgc = e.fgc
	        con.bga = e.bga
	        con.bgc = e.bgc
	        con.sep = global.ff.FF.margin.STR_H
	        con.marginx = global.ff.FF.margin.SM
	        con.marginy = global.ff.FF.margin.SM
	        con.xy = []
	        con.xy[0] = e.xy[0] + con.marginx       // Updatee
	        con.xy[1] = e.xy[1] + con.marginy       // Updatee
	        if(e.title) con.xy[1] += ttl.h          // Updatee
	        if(e.tab_group) con.xy[1] += tg.h       // Updatee
	        con.xy[2] = e.xy[2] - con.marginx       // Updatee
	        con.xy[3] = e.xy[3] - con.marginy       // Updatee
	        con.w = con.xy[2] - con.xy[0]           // Updatee
	        con.h = con.xy[3] - con.xy[1]           // Updatee
	        con.xx = lerp(con.xy[0],con.xy[2],0.5)  // Updatee
	        con.yy = lerp(con.xy[1],con.xy[3],0.5)  // Updatee
	        con.offx = 0                                    // Updatee
	        con.offy = 0                                    // Updatee
	        con.hvalign = []
	        con.hvalign[0] = fa_left
	        con.hvalign[1] = fa_top
	        con.out_cfg = noone
	        con.inp_cfg = {}
        
	        // Input
	        var npt = con.inp_cfg
	        npt.arr = array_create(1,"")
	        npt.arri = 0
	        npt.xy = array_create(4,0)
	        npt.xy[0] = e.xy[0]
	        npt.xy[1] = e.xy[3]-(global.ff.FF.margin.STR_H+(global.ff.FF.margin.SM*2))
	        npt.xy[2] = e.xy[2]
	        npt.xy[3] = e.xy[3]
	        npt.str = ""
	        npt.time = true
	        npt.carot_cfg = {}
        
	        // Carot
	        var crt = npt.carot_cfg
	        crt.xy = array_create(4,0)
	        crt.xy[0] = (npt.xy[0]+global.ff.FF.margin.SM)+string_width(npt.str)
	        crt.xy[1] = npt.xy[1]+global.ff.FF.margin.SM
	        crt.xy[2] = (npt.xy[0]+(global.ff.FF.margin.SM+global.ff.FF.margin.STR_H))+string_width(npt.str)
	        crt.xy[3] = npt.xy[3]-global.ff.FF.margin.SM
    
	    #endregion
    
	    #region Components
        
	        e.cmpnt_cfg = {}
        
	        var cmpn = e.cmpnt_cfg
	        cmpn.varr = [[]]
	        cmpn.marginx = global.ff.FF.margin.SM
	        cmpn.marginy = global.ff.FF.margin.BG
	        cmpn.hvalign = [fa_middle,fa_center]
        
	    #endregion

	#endregion

	if(global.ff.FF.debug) trace("End Create Frame: " + uid + " index @ " + i)

	// Return index of new frame
	return i

}

// Stable frame reference by UID. A deleted/replaced frame is no longer registered.
function FF_frame_get(uid) {
    var e = global.ff.FF.frame.by_uid[$string(uid)]
    if(!is_struct(e)) return noone
    if(!e.registered) return noone
    return e
}

// Compatibility API: the returned index is valid until the next order change.
function get_frame(uid) {
    var e = FF_frame_get(uid)
    if(e == noone) return noone
    return e.frame_index
}

// Reference-returning API for new host code.
function FF_frame_create(w, h, uid) {
    var i = gui_frame_create(w,h,uid)
    return global.ff.FF.frame.map_list[|i]
}

function FF_frame_at(i) {
    var registry = global.ff.FF.frame
    if(!is_numeric(i) or i == noone) return noone
    if(i < 0 or i >= ds_list_size(registry.map_list) or floor(i) != i) return noone
    return registry.map_list[|i]
}

function FF_frame_reindex(start_index = 0) {
    var registry = global.ff.FF.frame
    for(var i = max(0,start_index); i < ds_list_size(registry.map_list); i++) {
        var e = registry.map_list[|i]
        e.frame_index = i
    }
}

#region Frame lifecycle

// Opening preserves the existing frame contents. Optional focus raises it.
function FF_frame_open(uid, take_focus = true) {
    var e = FF_frame_get(uid)
    if(e == noone) return noone
    if(e.tab_group and e.tg_cfg.uid != noone)
        return FF_tab_select(e.tg_cfg.uid,uid,take_focus)
    return FF_frame_activate(e,take_focus)
}

// Internal activation bypasses group selection to avoid recursion.
function FF_frame_activate(e, take_focus = true) {
    if(!is_struct(e) or !e.registered) return noone
    var registry = global.ff.FF.frame
    var prior_index = e.frame_index
    var was_active = e.active
    e.active = true
    if(FF_frame_layer(e) == FF_layer.modal) {
        set_top_frame(e.frame_index)
        FF_modal_sync()
    } else if(take_focus) FF_input_focus_frame(e)
    if(registry.drawing_frame != noone and (!was_active or prior_index != e.frame_index)) registry.draw_break = true
    return e
}

// Closing hides a frame without destroying its components or native resources.
function FF_frame_close(uid) {
    var registry = global.ff.FF.frame
    var e = FF_frame_get(uid)
    if(e == noone) return false

    // Reset transient interaction state, not persistent component values.
    var nodes = FF_component_tree_collect(e,[])
    for(var i = 0; i < array_length(nodes); i++) {
        var cmp = nodes[i]
        if(cmp[$"cmpnt_type"] == FF_component.drop) {
            cmp.state = false
            if(cmp[$"require_press"] == true) { cmp.press_owned=false; cmp.option_press=noone; }
        }
        if(cmp[$"require_press"] == true) cmp.press_owned=false
        if(registry.component_focus == cmp) FF_input_clear_component()
    }
    e.active = false
    if(registry.pointer_captured and registry.pointer_capture == e) FF_input_cancel_capture()
    if(registry.pointer_owner == e) registry.pointer_owner = noone
    if(registry.drawing_frame == e) registry.draw_break = true
    e.resize_gesture = false
    e.drag_gesture = false
    e.ttl_cfg.pbtn = false
    if(registry.focus == e.frame_index) {
        registry.focus = noone
        FF_input_clear_component()
    }
    for(var i = array_length(registry.hold_list)-1; i >= 0; i--) {
        if(registry.hold_list[i] == e) array_delete(registry.hold_list,i,1)
    }
    return true
}

function FF_frame_toggle(uid, take_focus = true) {
    var e = FF_frame_get(uid)
    if(e == noone) return noone
    if(e.active) {
        FF_frame_close(uid)
        return false
    }
    FF_frame_open(uid,take_focus)
    return true
}

// Permanent removal invalidates the frame immediately. Native resources are
// released at the next safe Begin Step, after current draw callbacks return.
function FF_frame_remove_at(i, select_next = true) {
    var registry = global.ff.FF.frame
    var e = FF_frame_at(i)
    if(e == noone) return false

    var was_active = e.active
    var was_focused = registry.focus == i
    var group_uid = noone
    if(e.tab_group) group_uid = e.tg_cfg.uid
    var next_uid = noone
    if(select_next and was_active and group_uid != noone) {
        update_tabs()
        var group = FF_tab_group_get(group_uid)
        if(is_struct(group)) {
            var members = group.members
            for(var ix = 0; ix < array_length(members); ix++) {
                if(members[ix] != e.uid) continue
                if(ix+1 < array_length(members)) next_uid = members[ix+1]
                else if(ix > 0) next_uid = members[ix-1]
                break
            }
        }
    }

    var was_pinned = e.ttl_cfg.pbtn
    FF_frame_close(e.uid)
    if(registry.focus != noone and registry.focus > i) registry.focus -= 1

    e.registered = false
    e.frame_index = noone
    variable_struct_remove(registry.by_uid,string(e.uid))
    ds_list_delete(registry.map_list,i)
    FF_frame_reindex(i)
    update_tabs()
    array_push(registry.dispose_queue,e)
    if(next_uid != noone) {
        var next_frame = FF_frame_get(next_uid)
        var next_group = FF_tab_group_get(group_uid)
        if(next_frame != noone and is_struct(next_group)) {
            if(next_group.share_geometry) FF_tab_copy_geometry(e,next_frame)
            next_frame.layer = FF_frame_layer(e)
            if(next_group.share_geometry) next_frame.ttl_cfg.pbtn = was_pinned
            FF_tab_select(group_uid,next_uid,was_focused)
        }
    }

    // A callback may remove the currently rendered frame. Abort that pass.
    registry.draw_break = true
    return true
}

function FF_frame_remove(uid, select_next = true) {
    return FF_frame_remove_at(get_frame(uid),select_next)
}

#endregion

function frame_minimize(e) {
	
	var w2 = e[$"w"]/2
	var h2 = e[$"h"]/2
	
	#region Init CFG Vars
		
	    var ttl = e[$"ttl_cfg"]         // Title
	    var tg = e[$"tg_cfg"]           // Tag Group
	    var con = e[$"con_cfg"]         // Console
	    var out = con[$"out_cfg"]         // Output
	    var npt = con[$"inp_cfg"]        // Input
	    var crt = npt[$"carot_cfg"]     // Carot
	    var cmpn = e[$"cmpnt_cfg"]      // Component
		
	#endregion
	
	ttl[$"mbtn"] = !ttl[$"mbtn"]
	e.resize_gesture = false
	e.drag_gesture = false

    // Hidden components cannot retain keyboard focus or an open popup.
    if(ttl.mbtn) {
        var registry = global.ff.FF.frame
        if(registry.pointer_captured and registry.pointer_capture == e) FF_input_cancel_capture()
        var nodes = FF_component_tree_collect(e,[])
        for(var i = 0; i < array_length(nodes); i++) {
            var cmp = nodes[i]
            if(cmp[$"cmpnt_type"] == FF_component.drop) cmp.state = false
            if(registry.component_focus == cmp) FF_input_clear_component()
        }
    }
	
	// Set new width/height; Made sloppy xx/yy adjustements
	// inorder to stop window from moving around when (un)minimizing
	if(ttl[$"mbtn"]) {
		
	    e[$"wo"] = e[$"w"]
	    e[$"ho"] = e[$"h"]
	    e[$"xy"][2] = e[$"xy"][0] + max(1,ttl[$"w_mn"])
	    e[$"xy"][3] = e[$"xy"][1] + ttl[$"h"]
	    e[$"w"] = e[$"xy"][2] - e[$"xy"][0]
	    e[$"h"] = e[$"xy"][3] - e[$"xy"][1]
		
	} else {
		
	    e[$"xy"][2] = e[$"xy"][0] + e[$"wo"]
	    e[$"xy"][3] = e[$"xy"][1] + e[$"ho"]
	    e[$"w"] = e[$"xy"][2] - e[$"xy"][0]
	    e[$"h"] = e[$"xy"][3] - e[$"xy"][1]
		
	}
	
	FF_layout_apply(e)
	return noone
	
}

#region Tab group management

function FF_tab_group_get(group_uid) {
    var group = global.ff.FF.frame.tab_groups[$string(group_uid)]
    if(!is_struct(group)) return noone
    return group
}

function FF_tab_member_order(e) {
    if(is_numeric(e.tab_order) and e.tab_order != noone) return e.tab_order
    return e.creation_serial
}

// Preserve creation order independently of focus and draw order.
// Rebuild from registered members so legacy direct field assignments still work.
function update_tabs() {
    var registry = global.ff.FF.frame
    var previous = registry.tab_groups
    var groups = {}
    for(var i = 0; i < ds_list_size(registry.map_list); i++) {
        var e = registry.map_list[|i]
        if(!e.tab_group or e.tg_cfg.uid == noone) continue
        var key = string(e.tg_cfg.uid)
        var group = groups[$key]
        if(!is_struct(group)) {
            var old = previous[$key]
            group = {uid:e.tg_cfg.uid,members:[],selected_uid:noone,share_geometry:true}
            if(is_struct(old)) {
                group.selected_uid = old.selected_uid
                group.share_geometry = old.share_geometry
            }
            groups[$key] = group
        }
        var members = group.members
        var pos = array_length(members)
        for(var ix = 0; ix < array_length(members); ix++) {
            var other_frame = FF_frame_get(members[ix])
            var order = FF_tab_member_order(e)
            var other_order = FF_tab_member_order(other_frame)
            if(order < other_order or (order == other_order and e.creation_serial < other_frame.creation_serial)) {
                pos = ix
                break
            }
        }
        array_insert(members,pos,e.uid)
        group.members = members
    }
    registry.tab_groups = groups
    registry.tab_array_map = {}
    var keys = variable_struct_get_names(groups)
    for(var i = 0; i < array_length(keys); i++) {
        var key = keys[i]
        var group = groups[$key]
        var selected = FF_frame_get(group.selected_uid)
        if(selected == noone or !selected.tab_group or string(selected.tg_cfg.uid) != key)
            group.selected_uid = group.members[0]
        registry.tab_array_map[$key] = group.members
    }
    return noone
}

function FF_tab_active(group_uid) {
    var group = FF_tab_group_get(group_uid)
    if(group == noone) return noone
    var focused = FF_frame_at(global.ff.FF.frame.focus)
    if(FF_input_frame_live(focused) and focused.tab_group and string(focused.tg_cfg.uid) == string(group_uid)) return focused
    var selected = FF_frame_get(group.selected_uid)
    if(FF_input_frame_live(selected) and selected.tab_group and string(selected.tg_cfg.uid) == string(group_uid)) return selected
    var result = noone
    for(var i = 0; i < array_length(group.members); i++) {
        var e = FF_frame_get(group.members[i])
        if(!FF_input_frame_live(e)) continue
        if(result == noone or e.frame_index > result.frame_index) result = e
    }
    return result
}

function FF_tab_join(uid, group_uid, order = noone) {
    var e = FF_frame_get(uid)
    if(e == noone or group_uid == noone) return false
    if(order != noone and !is_numeric(order)) return false
    e.tab_group = true
    e.tg_cfg.uid = group_uid
    e.tab_order = order
    update_tabs()
    return true
}

function FF_tab_leave(uid) {
    var e = FF_frame_get(uid)
    if(e == noone) return false
    e.tab_group = false
    e.tg_cfg.uid = noone
    e.tab_order = noone
    update_tabs()
    return true
}

function FF_tab_share_geometry(group_uid, enabled = true) {
    update_tabs()
    var group = FF_tab_group_get(group_uid)
    if(group == noone) return false
    group.share_geometry = enabled
    return true
}

// Copy declarative geometry, not component data or mutable layout caches.
// Per-tab content measurement and scroll state remain independent.
function FF_tab_copy_geometry(source, target) {
    var old = source.layout_cfg
    var cfg = new FFFrameLayout()
    cfg.enabled = old.enabled
    cfg.anchor_x = old.anchor_x
    cfg.anchor_y = old.anchor_y
    cfg.pivot_x = old.pivot_x
    cfg.pivot_y = old.pivot_y
    cfg.offset_x = old.offset_x
    cfg.offset_y = old.offset_y
    cfg.target_uid = old.target_uid
    // Do not turn a relative anchor into a self-anchor on tab switch.
    if(string(cfg.target_uid) == string(target.uid)) {
        cfg.target_uid = noone
        cfg.anchor_x = 0
        cfg.anchor_y = 0
        cfg.pivot_x = 0
        cfg.pivot_y = 0
        cfg.offset_x = source.xy[0]
        cfg.offset_y = source.xy[1]
    }
    cfg.keep_inside = old.keep_inside
    target.layout_cfg = cfg
    var size = source.size_cfg
    var sc = new FFFrameSize(source.w,source.h)
    sc.enabled = size.enabled
    sc.mode_w = size.mode_w
    sc.mode_h = size.mode_h
    sc.requested_w = size.requested_w
    sc.requested_h = size.requested_h
    sc.min_w = size.min_w
    sc.min_h = size.min_h
    sc.max_w = size.max_w
    sc.max_h = size.max_h
    sc.fit_viewport = size.fit_viewport
    sc.aspect = size.aspect
    if(!target.resize and target.autosize) sc.aspect = 0
    target.size_cfg = sc
    target.w = source.w
    target.h = source.h
    if(source.ttl_cfg.mbtn) {
        target.w = source.wo
        target.h = source.ho
    }
    target.wo = target.w
    target.ho = target.h
    target.xy = [source.xy[0],source.xy[1],source.xy[0]+target.w,source.xy[1]+target.h]
    target.ttl_cfg.mbtn = false
    target.ttl_cfg.pbtn = source.ttl_cfg.pbtn
    if(!cfg.enabled and target.drag) {
        target.autodrag = source.autodrag
    }
}

function FF_tab_select(group_uid, uid, take_focus = true) {
    update_tabs()
    var registry = global.ff.FF.frame
    var group = FF_tab_group_get(group_uid)
    var target = FF_frame_get(uid)
    if(group == noone or target == noone or !target.tab_group or string(target.tg_cfg.uid) != string(group_uid)) return noone

    var source = FF_tab_active(group_uid)
    var modal = FF_modal_top()
    if(modal != noone and modal != source and modal != target) {
        if(FF_frame_layer(target) != FF_layer.modal) return noone
    }
    if(source != noone and source != target) {
        if(group.share_geometry) FF_tab_copy_geometry(source,target)
        // A group behaves as one window at the active member's layer.
        target.layer = FF_frame_layer(source)
    }
    for(var i = 0; i < array_length(group.members); i++) {
        var e = FF_frame_get(group.members[i])
        if(e == noone or e == target or !e.active) continue
        FF_frame_close(e.uid)
    }
    group.selected_uid = target.uid
    FF_frame_sort_layers()
    FF_frame_activate(target,take_focus)
    // Refresh target anchors using its own measured content and current viewport.
    FF_layout_prepare()
    if(source != target and registry.drawing_frame != noone) registry.draw_break = true
    return target
}

// UI tab opening and selection are committed at Begin Step, after the
// current GUI pass. An omitted UID restores the group's selected member.
function FF_tab_request(group_uid, uid = noone, take_focus = true) {
    global.ff.FF.frame.tab_pending = {group_uid:group_uid,uid:uid,take_focus:take_focus}
}

function FF_tab_flush_request() {
    var registry = global.ff.FF.frame
    var pending = registry.tab_pending
    registry.tab_pending = noone
    if(!is_struct(pending)) return noone
    return FF_tab_open(pending.group_uid,pending.uid,pending.take_focus)
}

function FF_tab_open(group_uid, uid = noone, take_focus = true) {
    update_tabs()
    var group = FF_tab_group_get(group_uid)
    if(group == noone) return noone
    if(uid == noone) uid = group.selected_uid
    return FF_tab_select(group_uid,uid,take_focus)
}

function FF_tab_close(group_uid) {
    update_tabs()
    var group = FF_tab_group_get(group_uid)
    if(group == noone) return false
    var active = FF_tab_active(group_uid)
    if(active != noone) group.selected_uid = active.uid
    for(var i = 0; i < array_length(group.members); i++) {
        var e = FF_frame_get(group.members[i])
        if(e != noone and e.active) FF_frame_close(e.uid)
    }
    return true
}

// Synchronize legacy direct active assignments without changing tab order.
function FF_tabs_prepare() {
    update_tabs()
    var registry = global.ff.FF.frame
    var keys = variable_struct_get_names(registry.tab_groups)
    for(var i = 0; i < array_length(keys); i++) {
        var group = registry.tab_groups[$keys[i]]
        var active = FF_tab_active(group.uid)
        if(active == noone) continue
        group.selected_uid = active.uid
        for(var ix = 0; ix < array_length(group.members); ix++) {
            var e = FF_frame_get(group.members[ix])
            if(e != noone and e != active and e.active) FF_frame_close(e.uid)
        }
    }
}

#endregion

function enable_title_buttons(e) {
	
	// Args
	
	// Enable
	e[$"xbtn"] = true
	e[$"pbtn"] = true
	e[$"mbtn"] = true
	
	return noone
	
}

function disable_title_buttons(e) {
	
	// Args
	
	// Disable
	e[$"xbtn"] = false
	e[$"pbtn"] = false
	e[$"mbtn"] = false
	
	return noone
	
}

function is_tab_group_active(tab_group_uid) {
    update_tabs()
    return FF_tab_active(tab_group_uid) != noone
}

function cmpnt_find_type_first(varr, toFind) {
	
	#region Params
		
		
	#endregion
	
	var result = noone
	var varrh = array_height_2d(varr)
	for(var iy = 0; iy < varrh; iy++) {
		
	    var varrw = array_length_2d(varr,iy)
	    for(var ix = 0; ix < varrw; ix++) {
			
	        if(varr[iy][ix][$"cmpnt_type"] == toFind) {
				
	            result = [iy,ix]
	            break
				
	        }
			
	    }
		
	    if(result != noone) break
		
	}
	
	return result
	
}

function cmpnt_find_type_last(varr, toFind) {
	
	#region Params
		
		
	#endregion
	
	var result = noone
	var varrh = array_height_2d(varr)
	for(var iy = 0; iy < varrh; iy++) {
		
	    var varrw = array_length_2d(varr,iy)
	    for(var ix = 0; ix < varrw; ix++) {
			
	        if(varr[iy][ix][$"cmpnt_type"] == toFind)
	            result = [iy,ix]
				
	    }
		
	}
	
	return result
	
}

#region Layer ordering

function FF_frame_layer(e) {
    var value = e.layer
    if(!is_numeric(value)) return FF_layer.normal
    return clamp(floor(value),FF_layer.background,FF_layer.modal)
}

// Stable sort by layer. Preserve relative order within each layer.
function FF_frame_sort_layers() {
    var registry = global.ff.FF.frame
    var focused = FF_frame_at(registry.focus)
    var list = registry.map_list
    for(var i = 1; i < ds_list_size(list); i++) {
        var e = list[|i]
        var pos = i
        while(pos > 0) {
            var prev = list[|pos-1]
            if(FF_frame_layer(prev) <= FF_frame_layer(e)) break
            pos--
        }
        if(pos != i) {
            ds_list_delete(list,i)
            ds_list_insert(list,pos,e)
            if(registry.drawing_frame != noone) registry.draw_break = true
        }
    }
    FF_frame_reindex()
    if(focused != noone) registry.focus = focused.frame_index
    else registry.focus = noone
}

// Raise within the frame's own layer; never leap over higher layers.
function set_top_frame(gfi) {
    var registry = global.ff.FF.frame
    var e = FF_frame_at(gfi)
    if(e == noone) return noone

    var frame_layer = FF_frame_layer(e)
    var last = gfi
    for(var i = gfi+1; i < ds_list_size(registry.map_list); i++) {
        var other_frame = registry.map_list[|i]
        if(FF_frame_layer(other_frame) > frame_layer) break
        last = i
    }
    if(last == gfi) return gfi

    var focused = FF_frame_at(registry.focus)
    ds_list_delete(registry.map_list,gfi)
    if(last == ds_list_size(registry.map_list)) ds_list_add(registry.map_list,e)
    else ds_list_insert(registry.map_list,last,e)
    FF_frame_reindex(gfi)
    if(focused != noone) registry.focus = focused.frame_index
    else registry.focus = noone

    if(registry.drawing_frame != noone) registry.draw_break = true
    return last
}

function FF_frame_set_layer(uid, _layer) {
    var e = FF_frame_get(uid)
    if(e == noone or !is_numeric(_layer)) return false
    if(_layer < FF_layer.background or _layer > FF_layer.modal or floor(_layer) != _layer) return false
    e.layer = _layer
    FF_frame_sort_layers()
    if(global.ff.FF.frame.drawing_frame != noone) global.ff.FF.frame.draw_break = true
    return true
}

function FF_modal_top() {
    var list = global.ff.FF.frame.map_list
    for(var i = ds_list_size(list)-1; i >= 0; i--) {
        var e = list[|i]
        if(e.active and FF_frame_layer(e) == FF_layer.modal) return e
    }
    return noone
}

// Store the pre-modal focus once. Nested modals restore the highest remaining
// active modal; the last modal restores the original frame if still alive.
function FF_modal_sync() {
    var registry = global.ff.FF.frame
    var top = FF_modal_top()
    var old = registry.modal_owner

    if(top != noone) {
        if(old == noone) {
            var focused = FF_frame_at(registry.focus)
            if(focused != top) registry.modal_base_focus = focused
        }
        if(old != top or FF_frame_at(registry.focus) != top) {
            FF_input_clear_component()
            registry.pointer_component = noone
            // Dismiss lower popups, but preserve their selected values.
            for(var i = 0; i < ds_list_size(registry.map_list); i++) {
                var frame = registry.map_list[|i]
                if(frame == top or !frame.active) continue
                var nodes = FF_component_tree_collect(frame,[])
                for(var ix = 0; ix < array_length(nodes); ix++) {
                    var cmp = nodes[ix]
                    if(cmp[$"cmpnt_type"] == FF_component.drop) cmp.state = false
                }
            }
            registry.focus = top.frame_index
            if(top.input) keyboard_string = top.con_cfg.inp_cfg.str
        }
        // A gesture captured before the modal appeared cannot activate it.
        if(registry.pointer_captured and registry.pointer_capture != top)
            FF_input_cancel_capture()
    } else if(old != noone) {
        FF_input_clear_component()
        var restore = registry.modal_base_focus
        registry.focus = noone
        registry.modal_base_focus = noone
        if(FF_input_frame_live(restore)) FF_input_focus_frame(restore)
    }
    registry.modal_owner = top
    return top
}

function FF_modal_open(uid, dim = 0.45) {
    var e = FF_frame_get(uid)
    if(e == noone) return noone
    e.modal_dim = clamp(dim,0,1)
    FF_frame_set_layer(uid,FF_layer.modal)
    return FF_frame_open(uid,true)
}

function FF_modal_close(uid) {
    var e = FF_frame_get(uid)
    if(e == noone or FF_frame_layer(e) != FF_layer.modal) return false
    var result = FF_frame_close(uid)
    FF_modal_sync()
    return result
}

#endregion

// Raise a stable frame UID without invalidating the caller's frame reference.
function FF_frame_raise(uid) {
    var e = FF_frame_get(uid)
    if(e == noone) return noone
    var prior_index = e.frame_index
    set_top_frame(prior_index)
    var registry = global.ff.FF.frame
    if(registry.drawing_frame != noone and prior_index != e.frame_index) registry.draw_break = true
    return e
}

#region Frame layout

// Anchor coordinates and frame pivots are normalized 0..1. Offsets are UI pixels.
// Legacy positioning is the default until the host opts into an anchor.
function FFFrameLayout() constructor {
    enabled = false
    anchor_x = 0.5
    anchor_y = 0.5
    pivot_x = 0.5
    pivot_y = 0.5
    offset_x = 0
    offset_y = 0
    target_uid = noone
    keep_inside = false
    resolved_target = noone
    pass = -1
    visiting = false
    valid = true
}

function FF_frame_anchor(uid, ax, ay, px = noone, py = noone, dx = 0, dy = 0, keep_inside = false) {
    var e = FF_frame_get(uid)
    if(e == noone) return false
    if(!is_numeric(ax) or !is_numeric(ay) or !is_numeric(dx) or !is_numeric(dy)) return false
    if(px == noone) px = ax
    if(py == noone) py = ay
    if(!is_numeric(px) or !is_numeric(py)) return false

    var cfg = e.layout_cfg
    cfg.enabled = true
    cfg.anchor_x = clamp(ax,0,1)
    cfg.anchor_y = clamp(ay,0,1)
    cfg.pivot_x = clamp(px,0,1)
    cfg.pivot_y = clamp(py,0,1)
    cfg.offset_x = dx
    cfg.offset_y = dy
    cfg.target_uid = noone
    cfg.resolved_target = noone
    cfg.keep_inside = keep_inside
    FF_layout_apply(e)
    return true
}

// Anchor to a registered frame by UID, not by a volatile draw-list index.
// Reject self-links and cycles before changing the current configuration.
function FF_frame_anchor_to(uid, target_uid, ax, ay, px = noone, py = noone, dx = 0, dy = 0, keep_inside = false) {
    var e = FF_frame_get(uid)
    var target = FF_frame_get(target_uid)
    if(e == noone or target == noone or e == target) return false

    var registry = global.ff.FF.frame
    var cursor = target
    var limit = ds_list_size(registry.map_list)
    for(var i = 0; i <= limit; i++) {
        if(cursor == e) return false
        if(!cursor.layout_cfg.enabled or cursor.layout_cfg.target_uid == noone) break
        cursor = FF_frame_get(cursor.layout_cfg.target_uid)
        if(cursor == noone) break
        if(i == limit) return false
    }

    if(!FF_frame_anchor(uid,ax,ay,px,py,dx,dy,keep_inside)) return false
    e.layout_cfg.target_uid = target.uid
    if(target.active) e.layout_cfg.resolved_target = target
    FF_layout_apply(e)
    return true
}

function FF_frame_set_position(uid, xx, yy, keep_inside = false) {
    return FF_frame_anchor(uid,0,0,0,0,xx,yy,keep_inside)
}

function FF_frame_set_offset(uid, dx, dy) {
    var e = FF_frame_get(uid)
    if(e == noone or !is_numeric(dx) or !is_numeric(dy)) return false
    if(!e.layout_cfg.enabled) return false
    e.layout_cfg.offset_x = dx
    e.layout_cfg.offset_y = dy
    FF_layout_apply(e)
    return true
}

function FF_frame_reset_layout(uid) {
    var e = FF_frame_get(uid)
    if(e == noone) return false
    e.layout_cfg = new FFFrameLayout()
    FF_layout_apply(e)
    return true
}

// Autosized content is measured during rendering. Keep the design height
// separate from that measured height so percentage-based rows stay stable.
function FF_layout_visible_height(e) {
    if(!e.resize and e.autosize and !e.ttl_cfg.mbtn and e.content_ho > 0)
        return e.content_ho
    return e.h
}

function FF_layout_apply(e) {
    var runtime = global.ff.FF
    var cfg = e.layout_cfg
    var sw = max(1,runtime.runtime_width)
    var sh = max(1,runtime.runtime_height)

    FF_size_apply(e)

    var vh = FF_layout_visible_height(e)
    if(cfg.enabled) {
        var rx = 0
        var ry = 0
        var rw = sw
        var rh = sh
        var target = cfg.resolved_target
        if(FF_input_frame_live(target)) {
            rx = target.xy[0]
            ry = target.xy[1]
            rw = target.w
            rh = FF_layout_visible_height(target)
        }
        e.xy[0] = round(rx+rw*cfg.anchor_x-e.w*cfg.pivot_x+cfg.offset_x)
        e.xy[1] = round(ry+rh*cfg.anchor_y-vh*cfg.pivot_y+cfg.offset_y)
        if(cfg.keep_inside) {
            e.xy[0] = clamp(e.xy[0],0,max(0,sw-e.w))
            e.xy[1] = clamp(e.xy[1],0,max(0,sh-vh))
        }
    } else if(!e.drag and e.autodrag) {
        // Compatibility: keep legacy alignment and margins.
        switch(e.hvalign[0]) {
            case fa_left: e.xy[0] = e.marginx; break
            case fa_right: e.xy[0] = sw-e.w-e.marginx; break
            default: e.xy[0] = round(sw/2)-round(e.w/2); break
        }
        switch(e.hvalign[1]) {
            case fa_top: e.xy[1] = e.marginy; break
            case fa_bottom: e.xy[1] = sh-vh-e.marginy; break
            default: e.xy[1] = round(sh/2)-round(vh/2); break
        }
    }

    e.xy[2] = e.xy[0]+e.w
    e.xy[3] = e.xy[1]+e.h
    e.xx = lerp(e.xy[0],e.xy[2],0.5)
    e.yy = lerp(e.xy[1],e.xy[3],0.5)
}

// Resolve dependencies once per GUI pass. A missing or inactive target uses
// the screen as its reference; malformed direct assignments cannot recurse forever.
function FF_layout_resolve(e, pass) {
    var cfg = e.layout_cfg
    if(cfg.pass == pass) {
        if(cfg.visiting) return false
        return cfg.valid
    }
    cfg.pass = pass
    cfg.visiting = true
    cfg.valid = true
    cfg.resolved_target = noone
    if(cfg.enabled and cfg.target_uid != noone) {
        var target = FF_frame_get(cfg.target_uid)
        if(FF_input_frame_live(target)) {
            if(FF_layout_resolve(target,pass)) cfg.resolved_target = target
            else cfg.valid = false
        }
    }
    FF_layout_apply(e)
    cfg.visiting = false
    return cfg.valid
}

function FF_layout_prepare() {
    var registry = global.ff.FF.frame
    registry.layout_pass += 1
    for(var i = 0; i < ds_list_size(registry.map_list); i++) {
        var e = registry.map_list[|i]
        if(e.active) FF_layout_resolve(e,registry.layout_pass)
    }
}

// Convert a desired GUI top-left position into the current anchor's offsets.
// Start from resolved geometry, never from a possibly clamped requested offset.
function FF_layout_rebase(e, xx, yy) {
    var cfg = e.layout_cfg
    var runtime = global.ff.FF
    var rx = 0
    var ry = 0
    var rw = max(1,runtime.runtime_width)
    var rh = max(1,runtime.runtime_height)
    var target = cfg.resolved_target
    if(FF_input_frame_live(target)) {
        rx = target.xy[0]
        ry = target.xy[1]
        rw = target.w
        rh = FF_layout_visible_height(target)
    }
    cfg.offset_x = xx - rx - rw*cfg.anchor_x + e.w*cfg.pivot_x
    cfg.offset_y = yy - ry - rh*cfg.anchor_y + FF_layout_visible_height(e)*cfg.pivot_y
}

// A manually dragged anchored frame keeps its anchor, with a new pixel offset.
function FF_layout_drag(e, dx, dy) {
    var cfg = e.layout_cfg
    var xx = e.xy[0] + dx
    var yy = e.xy[1] + dy
    if(cfg.enabled) FF_layout_rebase(e,xx,yy)
    else {
        e.xy[0] = xx
        e.xy[1] = yy
    }
    FF_layout_apply(e)
    // Discard excess motion, including offsets clamped by a viewport change.
    if(cfg.enabled and cfg.keep_inside) FF_layout_rebase(e,e.xy[0],e.xy[1])
}

#endregion

#region Frame sizing

// Requested dimensions are independent of the resolved dimensions.
// Relative values are fractions of the UI viewport, not the game room.
function FFFrameSize(_w,_h) constructor {
    enabled = false
    mode_w = FF_size_mode.legacy
    mode_h = FF_size_mode.legacy
    requested_w = _w
    requested_h = _h
    min_w = 1
    min_h = 1
    max_w = noone
    max_h = noone
    fit_viewport = true
    aspect = 0
    aspect_satisfied = true
}

function FF_size_mode_valid(mode) {
    return is_numeric(mode) and floor(mode) == mode and mode >= FF_size_mode.legacy and mode <= FF_size_mode.fill
}

// Configure both axes atomically. Fill uses existing frame margins.
// Relative sizes use nonnegative fractions (1 = full viewport).
function FF_frame_set_size(uid, width, height, mode_w = FF_size_mode.fixed, mode_h = FF_size_mode.fixed) {
    var e = FF_frame_get(uid)
    if(e == noone or !FF_size_mode_valid(mode_w) or !FF_size_mode_valid(mode_h)) return false
    if(!is_numeric(width) or !is_numeric(height) or width < 0 or height < 0) return false
    if((mode_w == FF_size_mode.fixed or mode_w == FF_size_mode.relative) and width <= 0) return false
    if((mode_h == FF_size_mode.fixed or mode_h == FF_size_mode.relative) and height <= 0) return false
    var cfg = e.size_cfg
    cfg.enabled = true
    cfg.mode_w = mode_w
    cfg.mode_h = mode_h
    cfg.requested_w = width
    cfg.requested_h = height
    FF_layout_apply(e)
    return true
}

function FF_frame_set_constraints(uid, min_w = 1, min_h = 1, max_w = noone, max_h = noone, fit_viewport = true) {
    var e = FF_frame_get(uid)
    if(e == noone or !is_numeric(min_w) or !is_numeric(min_h)) return false
    if(min_w < 1 or min_h < 1) return false
    if(max_w != noone and (!is_numeric(max_w) or max_w < min_w)) return false
    if(max_h != noone and (!is_numeric(max_h) or max_h < min_h)) return false
    var cfg = e.size_cfg
    cfg.enabled = true
    cfg.min_w = min_w
    cfg.min_h = min_h
    cfg.max_w = max_w
    cfg.max_h = max_h
    cfg.fit_viewport = fit_viewport
    FF_layout_apply(e)
    return true
}

// Aspect ratios apply to design dimensions. A naturally autosized height
// is incompatible with an exact visible aspect ratio; reject that combination.
function FF_frame_set_aspect(uid, ratio = 0) {
    var e = FF_frame_get(uid)
    if(e == noone or !is_numeric(ratio) or ratio < 0) return false
    if(ratio > 0 and !e.resize and e.autosize) return false
    var cfg = e.size_cfg
    cfg.enabled = true
    cfg.aspect = ratio
    FF_layout_apply(e)
    return true
}

function FF_frame_reset_size(uid) {
    var e = FF_frame_get(uid)
    if(e == noone) return false
    var width = e.w
    var height = e.h
    if(e.ttl_cfg.mbtn) {
        width = e.wo
        height = e.ho
    }
    e.size_cfg = new FFFrameSize(width,height)
    FF_layout_apply(e)
    return true
}

function FF_size_axis(mode, requested, current, viewport, margin, legacy_resize) {
    switch(mode) {
        case FF_size_mode.fixed: return requested
        case FF_size_mode.relative: return requested*viewport
        case FF_size_mode.fill: return viewport-margin*2
    }
    if(!legacy_resize) return viewport-margin*2
    return current
}

// Resolve constraints in one place. Viewport/max bounds win if a minimum
// cannot fit. When aspect and bounds conflict, use legal independent dimensions.
function FF_size_constrain(e, width, height, preferred_axis = -1, limit_w = infinity, limit_h = infinity) {
    var cfg = e.size_cfg
    var runtime = global.ff.FF
    var sw = max(1,runtime.runtime_width)
    var sh = max(1,runtime.runtime_height)
    var hi_w = limit_w
    var hi_h = limit_h
    if(cfg.max_w != noone) hi_w = min(hi_w,cfg.max_w)
    if(cfg.max_h != noone) hi_h = min(hi_h,cfg.max_h)
    if(cfg.fit_viewport) {
        hi_w = min(hi_w,sw)
        hi_h = min(hi_h,sh)
    }
    var lo_w = cfg.min_w
    if(e.title) lo_w = max(lo_w,e.ttl_cfg.w_mn)
    var lo_h = cfg.min_h
    if(e.title) lo_h = max(lo_h,runtime.margin.STR_H*1.5)
    if(e.tab_group) lo_h = max(lo_h,runtime.margin.STR_H*3)
    lo_w = min(lo_w,hi_w)
    lo_h = min(lo_h,hi_h)

    cfg.aspect_satisfied = true
    var ratio = cfg.aspect
    if(ratio > 0 and !(!e.resize and e.autosize)) {
        var lo = max(lo_w,lo_h*ratio)
        var hi = min(hi_w,hi_h*ratio)
        if(lo <= hi) {
            var desired = min(width,height*ratio)
            if(preferred_axis == 0) desired = width
            else if(preferred_axis == 1) desired = height*ratio
            width = clamp(desired,lo,hi)
            height = width/ratio
            return [width,height]
        }
        cfg.aspect_satisfied = false
    } else if(ratio > 0) cfg.aspect_satisfied = false
    return [clamp(width,lo_w,hi_w),clamp(height,lo_h,hi_h)]
}

function FF_size_apply(e) {
    if(e.ttl_cfg.mbtn) return noone
    var runtime = global.ff.FF
    var sw = max(1,runtime.runtime_width)
    var sh = max(1,runtime.runtime_height)
    var cfg = e.size_cfg
    if(!cfg.enabled) {
        if(!e.resize_w) e.w = max(1,sw-e.marginx*2)
        if(!e.resize_h) e.h = max(1,sh-e.marginy*2)
        if(e.title) e.w = clamp(e.w,min(e.ttl_cfg.w_mn,sw),sw)
        return noone
    }
    var width = FF_size_axis(cfg.mode_w,cfg.requested_w,e.w,sw,e.marginx,e.resize_w)
    var height = FF_size_axis(cfg.mode_h,cfg.requested_h,e.h,sh,e.marginy,e.resize_h)
    var size = FF_size_constrain(e,width,height)
    e.w = max(1,size[0])
    e.h = max(1,size[1])
    return noone
}

// Resize the requested dimensions, not just the temporary resolved size.
// Fill axes are not manually resizable; legacy axes retain their old flags.
function FF_size_drag(e, dx, dy) {
    if(e.ttl_cfg.mbtn or !e.resize) return false
    var runtime = global.ff.FF
    var sw = max(1,runtime.runtime_width)
    var sh = max(1,runtime.runtime_height)
    var cfg = e.size_cfg
    var can_w = e.resize_w and (!cfg.enabled or cfg.mode_w != FF_size_mode.fill)
    var can_h = e.resize_h and (!cfg.enabled or cfg.mode_h != FF_size_mode.fill)
    var width = e.w
    var height = e.h
    var old_x = e.xy[0]
    var old_y = e.xy[1]
    var limit_w = infinity
    var limit_h = infinity
    if(cfg.enabled and cfg.fit_viewport and e.layout_cfg.keep_inside) {
        limit_w = max(1,sw-old_x)
        limit_h = max(1,sh-old_y)
    }
    if(!can_w and !can_h) return false
    if(can_w) width += dx
    if(can_h) height += dy
    e.wo = e.w
    e.ho = e.h

    if(!cfg.enabled) {
        var min_w = runtime.margin.RW8
        if(e.title) min_w = e.ttl_cfg.w_mn
        if(can_w) e.w = clamp(width,min(min_w,sw),sw)
        if(can_h) e.h = clamp(height,min(runtime.margin.RH8,sh),sh)
    } else {
        var axis = 0
        if(!can_w or (can_h and abs(dy)/max(1,e.h) > abs(dx)/max(1,e.w))) axis = 1
        // With one locked axis, preserve it as the aspect driver.
        if(cfg.aspect > 0) {
            if(!can_w) axis = 0
            else if(!can_h) axis = 1
        }
        var size = FF_size_constrain(e,width,height,axis,limit_w,limit_h)
        e.w = size[0]
        e.h = size[1]
        if(can_w) {
            if(cfg.mode_w == FF_size_mode.relative) cfg.requested_w = e.w/sw
            else if(cfg.mode_w == FF_size_mode.fixed) cfg.requested_w = e.w
        }
        if(can_h) {
            if(cfg.mode_h == FF_size_mode.relative) cfg.requested_h = e.h/sh
            else if(cfg.mode_h == FF_size_mode.fixed) cfg.requested_h = e.h
        }
    }
    // A user resize is a bottom-right gesture, not an anchor-centred scale.
    // Retain the declarative anchor; compensate its offset for the new size.
    if(e.layout_cfg.enabled) FF_layout_rebase(e,old_x,old_y)
    else {
        e.xy[0] = old_x
        e.xy[1] = old_y
        if(!e.drag) e.autodrag = false
    }
    FF_layout_apply(e)
    return true
}

#endregion
