// Everything Template hooks invoked by oFF in the original event sequence.
function ET_begin_step() {
    var FF = global.ff.FF
    var ET = M.ET
    ET.main.scroll_spd = FF.scroll_spd
    // The regression lab is opt-in and isolated from normal demo controls.
    if(keyboard_check_pressed(vk_f8)) {
        if(FF_frame_get("__FF Lab") != noone) ET_frame_lab_close()
        else if(ET.main.game.state == FF_game.none and FF_modal_top() == noone) ET_frame_lab_open()
        return noone
    }
    var lab = FF_frame_get("__FF Lab")
    if(lab != noone) {
        if(keyboard_check_pressed(vk_f9) or lab.smoke_pending) {
            lab.smoke_pending = false
            if(FF_modal_top() == noone) ET_frame_lab_smoke()
            else show_debug_message("[FF-03] Close lab modals before running F9.")
        }
        return noone
    }
    if(keyboard_check_pressed(vk_f1)) {
        
        if(FF_frame_toggle(ET.UID.rt_console) == true) {
            keyboard_string = ET.runtime_console[$"con_cfg"][$"inp_cfg"][$"str"]
        }
        
    } else if(ET.main.game.state != FF_game.none and ET.main.game.state != FF_game.pause and keyboard_check_pressed(ET.command.menu.ky)) {
        
        #region Toggle Main Menu n game state
            
            var mm = FF.frame.map_list[|get_frame(ET.UID.main_menu)]
            mm[$"active"] = true
            ET.main.game.state_prv = ET.main.game.state
            ET.main.game.state = FF_game.pause
            
        #endregion
        
        #region Insert resume button into menu
            
            var varr = mm[$"cmpnt_cfg"][$"varr"]
            var first_btn = cmpnt_find_type_first(varr,FF_component.btn)
            if(first_btn != noone) {
                var btn_h = varr[first_btn[0]][first_btn[1]][$"h_pct"]
                
                if(varr[first_btn[0]][first_btn[1]][$"action"] != FF_action.resume) {
                    
                    // Move everything up in the cmpnt array to fit resume button in
                    for(var iy = array_height_2d(varr)-1; iy >= first_btn[0]; iy--) 
                        varr[iy+1] = varr[iy]
                    
                    // Insert new button for resume
                    varr[first_btn[0]] = []
                    varr[first_btn[0]][0] = button_create([0,0,0,0],invert_array(mm[$"bgc"]),mm[$"bga"],invert_array(mm[$"fgc"]),mm[$"fga"],"Resume",FF_action.resume,true)
                    varr[first_btn[0]][0][$"w_pct"] = .5
                    varr[first_btn[0]][0][$"h_pct"] = btn_h
                    varr[first_btn[0]][0][$"hvalign"][0] = fa_middle
                    varr[first_btn[0]][0][$"hvalign"][1] = fa_center
                        
                }
                
            } else ET.runtime_console[$"out_cfg"][$"arr"][array_length_1d(ET.runtime_console[$"out_cfg"][$"arr"])] = "ERROR: COULDN'T FIND FIRST BUTTON IN MENU."
            
        #endregion
        
        #region Pop GUI Holds
            
            for(var i = 0; i < ds_list_size(FF.frame.map_list); i++) {
                
                var frame = FF.frame.map_list[|i]
                if(frame[$"uid"] == "Main") continue // Skip Main Menu
                else if(frame[$"active"]) {
                    
                    array_push(FF.frame.hold_list,frame)
                    frame[$"active"] = false
                    
                }
                
            }
            
        #endregion
        
        FF.frame.focus = noone
        FF.frame.draw_break = true
        
    }
}

function ET_draw_gui_before() {
    var FF = global.ff.FF
    var ET = M.ET
    #region In-Game GUI Stuff/Logic
        
        if(!FF.frame.ingame_override and !FF_pointer_blocked()) {
        
        // We are doing Dynamic Entities here because
        // We need to draw tooltips on the GUI layer
        #region Dynamic Entities
                
                for(var i = 0; i < array_length(ET.entity.dynamic.map_list); i++) {
                    
                    var e = ET.entity.dynamic.map_list[i]
                    
                    #region Dynamic Entity Logic
                        
                        var xy = []
                        if(e[$"ref"].shape == FFv.circle) {
                            
                            xy[0] = (e[$"xx"]-(e[$"ref"].rsz*e[$"scl"]))-FF.margin.SM
                            xy[1] = (e[$"yy"]-(e[$"ref"].rsz*e[$"scl"]))-FF.margin.SM
                            xy[2] = (e[$"xx"]+(e[$"ref"].rsz*e[$"scl"]))+FF.margin.SM
                            xy[3] = (e[$"yy"]+(e[$"ref"].rsz*e[$"scl"]))+FF.margin.SM
                            
                        } else if(e[$"ref"].shape == FFv.rectangle) {
                            
                            xy[0] = (e[$"xx"]-((e[$"ref"].w/2)*e[$"scl"]))-FF.margin.SM
                            xy[1] = (e[$"yy"]-((e[$"ref"].h/2)*e[$"scl"]))-FF.margin.SM
                            xy[2] = (e[$"xx"]+((e[$"ref"].w/2)*e[$"scl"]))+FF.margin.SM
                            xy[3] = (e[$"yy"]+((e[$"ref"].h/2)*e[$"scl"]))+FF.margin.SM
                            
                        }
                        
                        if(mouse_x-FF.surface_xy[0] > xy[0] and mouse_x-FF.surface_xy[0] < xy[2]
                            and mouse_y-FF.surface_xy[1] > xy[1] and mouse_y-FF.surface_xy[1] < xy[3]) {
                            
                            #region Tooltip
                                
                                var type_str
                                if(e[$"ref"].type == FFv.food) type_str = "Food"
                                else if(e[$"ref"].type == FFv.resource) type_str = "Resource"
                                else if(e[$"ref"].type == FFv.weapon_tool) type_str = "Weapon/Tool"
                                else if(e[$"ref"].type == FFv.clothe_armor) type_str = "Clothe/Armor"
                                
                                var str_arr = [string(e[$"ref"].str)+" :",
                                    ["Weight : "+string(e[$"ref"].weight)],
                                    ["Type : "+type_str]]
                                
                                if(e[$"ref"].stack)
                                    str_arr[3] = ["Stack Limit: "+string(e[$"ref"].stack_lim)]
                                
                                // We pass console as the frame since we need
                                // to use some frame's colors/alphas and ET.runtime_console is
                                // the global console
                                draw_tool_tip(ET.runtime_console,str_arr)
                                
                            #endregion
                            
                            #region Pick Up
                                
                                if(FF.MBLP) {
                                    
                                    // Using 0 for singleplayer
                                    if(add_to_inv(0,e)) array_delete(ET.entity.dynamic.map_list,i,1)
                                    
                                }
                                
                            #endregion
                            
                        }
                        
                    #endregion
                    
                }
            
        #endregion
        
        }
        
    #endregion
}

#region FF-03 regression lab

// Demo-only test interface. No new project assets or host-game dependencies.
function ET_frame_lab_make(uid, w, h, ax, ay, dx, dy, _layer = FF_layer.normal) {
    var e = FF_frame_create(w,h,uid)
    e.bg = true
    e.fg = true
    e.title = true
    e.focus = true
    e.drag = true
    e.resize = true
    e.mode = FF_content.cmpnt
    enable_title_buttons(e)
    FF_frame_set_layer(uid,_layer)
    FF_frame_set_size(uid,w,h)
    FF_frame_set_constraints(uid,220,140,noone,noone,true)
    FF_frame_anchor(uid,ax,ay,ax,ay,dx,dy,true)
    return e
}

function ET_frame_lab_button(e, str, command, width_pct = 0.95, height_pct = 0.10) {
    var cmp = button_create([0,0,0,0],invert_array(e.bgc),e.bga,invert_array(e.fgc),e.fga,str,noone,true)
    cmp.w_pct = width_pct
    cmp.h_pct = height_pct
    cmp.lab_command = command
    cmp.on_action = ET_frame_lab_action
    return cmp
}

function ET_frame_lab_input(e) {
    var cmp = input_field_create([0,0,0,0],e.bgc,e.bga,e.fgc,e.fga,"Independent input",FF_input.none,noone,true)
    cmp.w_pct = 0.95
    cmp.h_pct = 0.22
    cmp.on_action = ET_frame_lab_action
    cmp.lab_command = "input"
    return cmp
}

function ET_frame_lab_action(cmp) {
    switch(cmp.lab_command) {
        case "overlap":
            FF_frame_open("__FF A",true)
            FF_frame_open("__FF B",true)
            break
        case "raise_a":
            FF_frame_raise("__FF A")
            break
        case "modal":
            FF_modal_open("__FF Modal 1")
            break
        case "nested":
            FF_modal_open("__FF Modal 2")
            break
        case "close_m1":
            FF_modal_close("__FF Modal 1")
            break
        case "close_m2":
            FF_modal_close("__FF Modal 2")
            break
        case "tabs":
            FF_tab_request("__FF Tabs")
            break
        case "remove_tab":
            var selected = FF_tab_active("__FF Tabs")
            if(selected != noone) FF_frame_remove(selected.uid)
            break
        case "hits":
            cmp.str = "Hits: " + string(cmp.i+1)
            break
        case "smoke":
            var lab = FF_frame_get("__FF Lab")
            if(lab != noone) lab.smoke_pending = true
            break
        case "dropdown_mutation":
            switch(cmp.opt_cfg.val) {
                case 1:
                    // Reversible callback-driven close; Open overlapping A/B restores it.
                    FF_frame_close("__FF B")
                    break
                case 2:
                    // Permanent removal exercises index invalidation in the overlay pass.
                    // Close/reopen the lab to recreate the removed frame.
                    FF_frame_remove("__FF B")
                    break
            }
            break
        case "input":
            break
        case "exit":
            ET_frame_lab_close()
            break
    }
}

function ET_frame_lab_open() {
    var registry = global.ff.FF.frame
    var prior = FF_frame_at(registry.focus)
    var held = []
    for(var i = 0; i < ds_list_size(registry.map_list); i++) {
        var e = registry.map_list[|i]
        if(e.active) {
            array_push(held,e)
            e.active = false
        }
    }
    FF_input_clear_component()
    registry.focus = noone
    var lab = ET_frame_lab_make("__FF Lab",370,420,0,0,12,12,FF_layer.overlay)
    lab.lab_held = held
    lab.lab_prior_focus = prior
    lab.smoke_pending = false
    lab.resize = false
    disable_title_buttons(lab)
    lab.cmpnt_cfg.varr = [
        [ET_frame_lab_button(lab,"Open overlapping A / B","overlap")],
        [ET_frame_lab_button(lab,"Raise normal A","raise_a")],
        [ET_frame_lab_button(lab,"Open modal","modal")],
        [ET_frame_lab_button(lab,"Open tabs","tabs")],
        [ET_frame_lab_button(lab,"Run API checks (F9)","smoke")],
        [ET_frame_lab_button(lab,"Close lab (F8)","exit")]
    ]
    var a = ET_frame_lab_make("__FF A",420,250,0.65,0.55,-35,-35)
    var b = ET_frame_lab_make("__FF B",420,250,0.65,0.55,65,35,FF_layer.overlay)
    a.cmpnt_cfg.varr = [[ET_frame_lab_button(a,"Hits: 0","hits",0.95,0.22)],[ET_frame_lab_input(a)]]
    var drop = dropdown_create([0,0,0,0],b.bgc,b.bga,b.fgc,b.fga,
        [{str:"Keep B open"},{str:"Close B"},{str:"Remove B (reset F8)"}],noone,true)
    drop.w_pct = 0.95
    drop.h_pct = 0.22
    drop.on_action = ET_frame_lab_action
    drop.lab_command = "dropdown_mutation"
    b.cmpnt_cfg.varr = [[ET_frame_lab_button(b,"Hits: 0","hits",0.95,0.22)],[ET_frame_lab_input(b)],[drop]]

    var m1 = ET_frame_lab_make("__FF Modal 1",400,230,0.5,0.5,-25,-20,FF_layer.modal)
    var m2 = ET_frame_lab_make("__FF Modal 2",330,180,0.5,0.5,30,25,FF_layer.modal)
    m1.cmpnt_cfg.varr = [[ET_frame_lab_button(m1,"Open nested modal","nested",0.95,0.25)],[ET_frame_lab_button(m1,"Close modal","close_m1",0.95,0.25)]]
    m2.cmpnt_cfg.varr = [[ET_frame_lab_button(m2,"Close top modal","close_m2",0.95,0.3)]]

    var t1 = ET_frame_lab_make("__FF Tab A",470,280,0.65,0.55,0,0)
    var t2 = ET_frame_lab_make("__FF Tab B",470,280,0.65,0.55,0,0)
    t1.cmpnt_cfg.varr = [[ET_frame_lab_button(t1,"Hits: 0","hits",0.95,0.20)],[ET_frame_lab_input(t1)],[ET_frame_lab_button(t1,"Remove active tab","remove_tab")]]
    t2.cmpnt_cfg.varr = [[ET_frame_lab_button(t2,"Hits: 0","hits",0.95,0.20)],[ET_frame_lab_input(t2)],[ET_frame_lab_button(t2,"Remove active tab","remove_tab")]]
    FF_tab_join(t1.uid,"__FF Tabs",0)
    FF_tab_join(t2.uid,"__FF Tabs",1)
    FF_frame_open(lab.uid,true)
    show_debug_message("[FF-03] Frame Lab opened. F8 closes; F9 runs API checks.")
}

function ET_frame_lab_close() {
    var lab = FF_frame_get("__FF Lab")
    if(lab == noone) return noone
    var held = lab.lab_held
    var prior = lab.lab_prior_focus
    var uids = ["__FF Modal 2","__FF Modal 1","__FF Tab A","__FF Tab B","__FF B","__FF A","__FF Lab"]
    for(var i = 0; i < array_length(uids); i++) FF_frame_remove(uids[i],false)
    FF_modal_sync()
    for(var i = 0; i < array_length(held); i++) {
        var e = held[i]
        if(e.registered) e.active = true
    }
    if(FF_input_frame_live(prior)) FF_input_focus_frame(prior)
    show_debug_message("[FF-03] Frame Lab closed.")
}

function ET_frame_lab_record(report, passed, description) {
    report.total += 1
    if(passed) {
        report.passed += 1
        show_debug_message("[FF-03] PASS: " + description)
    } else {
        array_push(report.failed,description)
        show_debug_message("[FF-03] FAIL: " + description)
    }
}

// Runs in Begin Step only. Temporary frames are removed before any draw.
// No synthetic keyboard/mouse events, no resolution changes, no gameplay data.
function ET_frame_lab_smoke() {
    var registry = global.ff.FF.frame
    var prior = FF_frame_at(registry.focus)
    var report = {passed:0,total:0,failed:[]}
    var uid_a = "__FF Smoke A"
    var uid_b = "__FF Smoke B"
    var uid_c = "__FF Smoke C"
    var a = FF_frame_create(320,200,uid_a)
    var b = FF_frame_create(320,200,uid_b)
    var c = FF_frame_create(240,160,uid_c)
    ET_frame_lab_record(report,FF_frame_get(uid_a) == a and FF_frame_at(a.frame_index) == a,"Stable UID and index lookup")
    FF_frame_set_layer(uid_b,FF_layer.overlay)
    FF_frame_open(uid_a,true)
    FF_frame_raise(uid_a)
    ET_frame_lab_record(report,a.frame_index < b.frame_index and FF_frame_at(registry.focus) == a,"Layer raise preserves focus")
    FF_frame_open(uid_c,false)
    FF_frame_raise(uid_c)
    ET_frame_lab_record(report,c.frame_index > a.frame_index and c.frame_index < b.frame_index and FF_frame_at(registry.focus) == a,"Same-layer raise without changing focus")
    FF_input_focus_frame(a)
    ET_frame_lab_record(report,a.frame_index > c.frame_index and FF_frame_at(registry.focus) == a,"Explicit refocus raises already-focused frame")
    FF_frame_close(uid_c)
    FF_frame_set_size(uid_a,0.5,0.25,FF_size_mode.relative,FF_size_mode.relative)
    ET_frame_lab_record(report,abs(a.w-global.ff.FF.runtime_width*0.5) < 0.01,"Relative width")
    FF_frame_set_constraints(uid_a,1,1,150,100,true)
    ET_frame_lab_record(report,a.w <= 150 and a.h <= 100,"Maximum dimensions")
    FF_frame_set_aspect(uid_a,2)
    ET_frame_lab_record(report,a.size_cfg.aspect_satisfied and abs(a.w/a.h-2) < 0.01,"Aspect ratio")
    FF_frame_set_position(uid_a,20,30)
    ET_frame_lab_record(report,a.xy[0] == 20 and a.xy[1] == 30,"Absolute positioning")
    FF_frame_anchor_to(uid_b,uid_a,1,0,0,0,10,0)
    ET_frame_lab_record(report,!FF_frame_anchor_to(uid_a,uid_b,1,0),"Reject circular anchor")
    FF_frame_reset_layout(uid_b)
    FF_tab_join(uid_a,"__FF Smoke Tabs",0)
    FF_tab_join(uid_b,"__FF Smoke Tabs",1)
    FF_tab_select("__FF Smoke Tabs",uid_b,true)
    var group = FF_tab_group_get("__FF Smoke Tabs")
    ET_frame_lab_record(report,group.members[0] == uid_a and group.members[1] == uid_b and b.active and !a.active,"Stable tab order and single selection")
    FF_tab_close("__FF Smoke Tabs")
    FF_tab_open("__FF Smoke Tabs")
    ET_frame_lab_record(report,FF_tab_active("__FF Smoke Tabs") == b,"Remember last selected tab")
    FF_modal_open(uid_c,0)
    ET_frame_lab_record(report,FF_modal_top() == c and FF_keyboard_blocked() and FF_pointer_blocked(),"Modal ownership and input block")
    FF_modal_close(uid_c)
    ET_frame_lab_record(report,FF_frame_at(registry.focus) == b,"Restore focus after modal")

    // Hidden content must release focus and popups without discarding values.
    var inp = ET_frame_lab_input(b)
    var drop = dropdown_create([0,0,0,0],b.bgc,b.bga,b.fgc,b.fga,[{str:"Test"}],noone,true)
    b.cmpnt_cfg.varr = [[inp],[drop]]
    inp.state = true
    drop.state = true
    registry.component_focus = inp
    registry.menu_override = true
    frame_minimize(b)
    ET_frame_lab_record(report,b.ttl_cfg.mbtn and !inp.state and !drop.state and registry.component_focus == noone and !registry.menu_override,"Minimize releases hidden interactions")
    frame_minimize(b)
    ET_frame_lab_record(report,!b.ttl_cfg.mbtn and b.cmpnt_cfg.varr[0][0] == inp,"Restore minimized frame preserves component")

    // Test registry transitions directly, not by synthesizing OS input.
    var saved_capture = [registry.pointer_captured,registry.pointer_capture,registry.pointer_capture_ui,registry.pointer_owner,registry.pointer_blocked,registry.pointer_component]
    registry.pointer_captured = true
    registry.pointer_capture = b
    registry.pointer_capture_ui = true
    registry.pointer_owner = b
    FF_frame_close(uid_b)
    FF_frame_open(uid_b,true)
    ET_frame_lab_record(report,registry.pointer_captured and registry.pointer_capture == noone and registry.pointer_owner == noone and FF_pointer_blocked(),"Close/reopen cancels gesture and blocks release")
    registry.pointer_captured = saved_capture[0]
    registry.pointer_capture = saved_capture[1]
    registry.pointer_capture_ui = saved_capture[2]
    registry.pointer_owner = saved_capture[3]
    registry.pointer_blocked = saved_capture[4]
    registry.pointer_component = saved_capture[5]
    FF_frame_close(uid_b)

    // A shared component must survive until its final registered owner is removed.
    var cmp = cmp_list_create([0,0,0,0],a.bgc,a.bga,a.fgc,a.fga,noone,true)
    var list = cmp.cmp_list
    var grid_cmp = slot_grid_create([0,0,0,0],a.bgc,a.bga,a.fgc,a.fga,2,2,"",noone,true)
    var grid = grid_cmp.grid
    var pending_cmp = slot_grid_create([0,0,0,0],a.bgc,a.bga,a.fgc,a.fga,1,1,"",noone,true)
    var pending_grid = pending_cmp.grid
    cmp.cmp_list_toAdd = pending_cmp
    a.cmpnt_cfg.varr = [[cmp]]
    b.cmpnt_cfg.varr = [[cmp,grid_cmp]]
    FF_frame_remove(uid_a,false)
    FF_frame_flush_disposals()
    ET_frame_lab_record(report,!a.registered and FF_frame_get(uid_a) == noone and FF_owns_list(list),"Unregister frame; preserve shared native list")
    ET_frame_lab_record(report,FF_owns_grid(pending_grid),"Preserve pending child under shared owner")
    FF_frame_remove(uid_b,false)
    FF_frame_remove(uid_c,false)
    FF_frame_flush_disposals()
    ET_frame_lab_record(report,!FF_owns_list(list) and !FF_owns_grid(grid),"Release final native list and grid")
    ET_frame_lab_record(report,!FF_owns_grid(pending_grid),"Release pending child with final owner")
    if(FF_input_frame_live(prior)) FF_input_focus_frame(prior)
    var lab = FF_frame_get("__FF Lab")
    var str = "API checks: " + string(report.passed) + "/" + string(report.total)
    if(lab != noone) lab.cmpnt_cfg.varr[4][0].str = str
    show_debug_message("[FF-03] " + str)
    if(array_length(report.failed) > 0) {
        show_debug_message("[FF-03] Failed checks:")
        for(var i = 0; i < array_length(report.failed); i++) show_debug_message("  - " + report.failed[i])
    }
}

#endregion
