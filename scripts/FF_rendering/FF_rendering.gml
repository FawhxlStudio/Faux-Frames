// Draw primary and secondary content together per layer, so a lower popup or
// scrollbar cannot paint over a higher layer. Cursor/debug remain global overlays.
function FF_draw_layers(after_layer = noone) {
    var registry = global.ff.FF.frame
    registry.overlay_open = false
    for(var i = FF_layer.background; i <= FF_layer.modal; i++) {
        if(registry.draw_break) break
        draw_gui_frames(i)
        if(registry.draw_break) break
        draw_gui_frames2(i)
        if(!registry.draw_break and FF_has_callback(after_layer)) after_layer(i)
    }
    registry.drawing_frame = noone
    if(!registry.draw_break) registry.menu_override = registry.overlay_open or registry.component_focus != noone
}

function draw_gui_frames(_layer = FF_layer.normal) {

	if(global.ff.FF.debug) trace("Begin Draw Frames 1")


	for(var i = 0; i < ds_list_size(global.ff.FF.frame.map_list); i++) {
    
	    if(global.ff.FF.debug_frames) trace("Begin " + global.ff.FF.frame.map_list[|i][$"uid"])
    
	    // Init
	    var e = global.ff.FF.frame.map_list[|i]
	        
	    // Skip Inactive Frames
	    if(!e[$"active"] or FF_frame_layer(e) != _layer) continue
	    global.ff.FF.frame.drawing_frame = e
        FF_theme_apply_frame(e)
    
    
        if(_layer == FF_layer.modal and e.modal_dim > 0) {
            draw_set_alpha(clamp(e.modal_dim,0,1))
            FF_theme_rect(0,0,global.ff.FF.runtime_width,global.ff.FF.runtime_height,
                c_black,c_black,c_black,c_black,false)
            draw_set_alpha(1)
        }

	    #region Init CFG Vars
        
	        var ttl = e[$"ttl_cfg"]         // Title
	        var tg = e[$"tg_cfg"]           // Tag Group
	        var con = e[$"con_cfg"]         // Console
	        var out = con[$"out_cfg"]         // Output
        if(e[$"mode"] == FF_content.con and !is_struct(out)) {
            if(!is_struct(e[$"out_cfg"])) e[$"out_cfg"] = {arr:[""]}
            out = e[$"out_cfg"]
        }
	        var npt = con[$"inp_cfg"]        // Input
	        var crt = npt[$"carot_cfg"]     // Carot
	        var cmpn = e[$"cmpnt_cfg"]      // Component
        
	    #endregion
    
	    #region Mouse Control Logic; First so changes can be applied before drawing
        
	        var inside_frame = FF_input_hit(e,global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0],global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1])
        var runtime = global.ff.FF
        // Retain gesture ownership through the release pass so a drag cannot
        // release-click a button under the cursor.
        if((!runtime.MBL and !runtime.MBLR) or !FF_frame_pointer_here() or ttl.pbtn) {
            e.resize_gesture = false
            e.drag_gesture = false
        }
        if(ttl.mbtn) e.resize_gesture = false
        if(FF_frame_pointer_here() and (inside_frame or e.resize_gesture or e.drag_gesture)) {
            
	            
            
	            #region Focused
                
	                if(global.ff.FF.frame.focus == i or !e[$"focus"]) {
                    
	                    #region Drag and Resize
                        
	                        
	                        // Capture a resize only on its accepted press. Ordinary dragging
                        // becomes a gesture once movement actually starts; a click
                        // on a title or control without motion is not a drag.
                        if(inside_frame and FF_pointer_input("MBLP") and e.resize and !ttl.mbtn
                            and !ttl.pbtn and !e.drag_override and runtime.key_control)
                            e.resize_gesture = true

                        if(runtime.MBL and !runtime.MBLP) {
                            if(e.resize_gesture) {
                                FF_size_drag(e,runtime.mouse_x_delta,runtime.mouse_y_delta)
                            } else if(e.drag_gesture or (inside_frame and !ttl.pbtn and !e.drag_override
                                and e.drag and !(e.resize and !ttl.mbtn and runtime.key_control))) {
                                if(runtime.mouse_x_delta != 0 or runtime.mouse_y_delta != 0) {
                                    e.drag_gesture = true
                                    FF_layout_drag(e,runtime.mouse_x_delta,runtime.mouse_y_delta)
                                }
                            }
                        }

	                    #endregion
                    
	                    #region Scroll
                        
	                        if(e[$"scroll"]) {
                            
	                            if(FF_pointer_input("MWU")) {
                                
	                                // Scroll wheel up; +Shift for faster
	                                if(global.ff.FF.key_shift) con[$"offy"] += global.ff.FF.scroll_spd*2
	                                else con[$"offy"] += global.ff.FF.scroll_spd
                                
	                            } else if(FF_pointer_input("MWD")) {
                                
	                                // Scroll wheel down; +Shift for faster
	                                if(global.ff.FF.key_shift) con[$"offy"] -= global.ff.FF.scroll_spd*2
	                                else con[$"offy"] -= global.ff.FF.scroll_spd
                                
	                            }
                            
	                        }
                        
	                    #endregion
                    
	                }
                
	            #endregion
            
	        }
        
	    #endregion
    
	    #region General Inits/ Updatees
        
	        // Positioning was resolved before input routing. Reapply after drag/resize.
        FF_layout_apply(e)

        #region Console Updates
            
	            con[$"xy"][0] = e[$"xy"][0] + con[$"marginx"]       // Updatee
	            con[$"xy"][1] = e[$"xy"][1] + con[$"marginy"]       // Updatee
	            if(e[$"title"]) con[$"xy"][1] += ttl[$"h"]          // Updatee
	            if(e[$"tab_group"]) con[$"xy"][1] += tg[$"h"]       // Updatee
	            con[$"xy"][2] = e[$"xy"][2] - con[$"marginx"]       // Updatee
	            con[$"xy"][3] = e[$"xy"][3] - con[$"marginy"]       // Updatee
	            con[$"w"] = con[$"xy"][2] - con[$"xy"][0]           // Updatee
	            con[$"h"] = con[$"xy"][3] - con[$"xy"][1]           // Updatee
	            con[$"xx"] = lerp(con[$"xy"][0],con[$"xy"][2],0.5)  // Updatee
	            con[$"yy"] = lerp(con[$"xy"][1],con[$"xy"][3],0.5)  // Updatee
            
	        #endregion
        
	        #region Update Label&Tabs Coordinates; Also used by content adjustments
            
	            // Title Updatees
	            ttl[$"xy"][0] = (e[$"xy"][0])                           // Updatee
	            ttl[$"xy"][1] = (e[$"xy"][1])                           // Updatee
	            ttl[$"xy"][2] = (e[$"xy"][2])                           // Updatee
	            ttl[$"xy"][3] = ((e[$"xy"][1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	            ttl[$"w"] = ttl[$"xy"][2]-ttl[$"xy"][0]                 // Updatee
	            ttl[$"h"] = ttl[$"xy"][3]-ttl[$"xy"][1]                 // Updatee
	            ttl[$"xx"] = lerp(ttl[$"xy"][0],ttl[$"xy"][2],0.5)      // Updatee
	            ttl[$"yy"] = lerp(ttl[$"xy"][1],ttl[$"xy"][3],0.5)      // Updatee
            
	            // Tab Updatees
	            tg[$"xy"][0] = (e[$"xy"][0])                            // Updatee
	            tg[$"xy"][1] = (ttl[$"xy"][3])                          // Updatee
	            tg[$"xy"][2] = (e[$"xy"][2])                            // Updatee
	            tg[$"xy"][3] = ((tg[$"xy"][1])+(global.ff.FF.margin.STR_H*1.5))           // Updatee
	            tg[$"w"] = tg[$"xy"][2]-tg[$"xy"][0]                    // Updatee
	            tg[$"h"] = tg[$"xy"][3]-tg[$"xy"][1]                    // Updatee
	            tg[$"xx"] = lerp(tg[$"xy"][0],tg[$"xy"][2],0.5)         // Updatee
	            tg[$"yy"] = lerp(tg[$"xy"][1],tg[$"xy"][3],0.5)         // Updatee
            
	            // Used later in label_active drawing incase tab_group_active width is greater than label_active
	            var t_min_w = 0
            
	        #endregion
        
	        #region Additional Console Inits
            
	            if(e[$"mode"] == FF_content.con) {
                
	                // Update Input Coordinates;
	                npt[$"xy"][0] = e[$"xy"][0]
	                npt[$"xy"][1] = e[$"xy"][3]-(global.ff.FF.margin.STR_H*1.5)
	                npt[$"xy"][2] = e[$"xy"][2]
	                npt[$"xy"][3] = e[$"xy"][3]
                
	                // Carot
	                crt[$"xy"][0] = (npt[$"xy"][0]+(global.ff.FF.margin.SM+2))+string_width(npt[$"str"])
	                crt[$"xy"][1] = npt[$"xy"][1]+global.ff.FF.margin.SM
	                crt[$"xy"][2] = (npt[$"xy"][0]+(global.ff.FF.margin.STR_H))+string_width(npt[$"str"])
	                crt[$"xy"][3] = npt[$"xy"][3]-global.ff.FF.margin.SM
	                var incy = npt[$"xy"][1]+((npt[$"xy"][3]-npt[$"xy"][1])/2)
                
	            }
            
	        #endregion
        
	        // Init General Content Positioning Vars
	        var content_h = 0
	        if(e[$"title"]) content_h += ttl[$"xy"][3]-ttl[$"xy"][1]
	        if(e[$"tab_group"]) content_h += tg[$"xy"][3]-tg[$"xy"][1]
        
	    #endregion
    
	    #region BG; Drawn first so it is on bottom
        
	        if(e[$"bg"]) { // Draw unless bg disabled
            
	            // Init y1 (if title or tabs are active)
	            var y1 = e[$"xy"][1]
	            if(e[$"title"]) y1 = ttl[$"xy"][3]
	            if(e[$"tab_group"]) y1 = tg[$"xy"][3]
            
	            // Init y2 (if autosizing use old content_h)
	            var y2 = e[$"xy"][3]
	            if(!e[$"resize"] and e[$"autosize"]) y2 = e[$"xy"][1] + FF_layout_visible_height(e)
            
	            // Draw Background
	            draw_set_alpha(e[$"bga"])
	            FF_theme_rect(e[$"xy"][0],y1,e[$"xy"][2],y2,
	                e[$"bgc"][0],e[$"bgc"][1],e[$"bgc"][2],e[$"bgc"][3],false)
            
	            // If title or tabs draw black background under them (to prevent transparency)
	            if(e[$"title"] or e[$"tab_group"]) {
                // Editor body recovery must not change the underlay of other tabs.
                var _raw_alpha=e[$"theme_recovery_raw_bga"];
                if(is_real(_raw_alpha)) draw_set_alpha(_raw_alpha);
	                FF_theme_rect(e[$"xy"][0],e[$"xy"][1],e[$"xy"][2],y1,
	                    global.ff.FF.color.black.rgb,global.ff.FF.color.black.rgb,global.ff.FF.color.black.rgb,global.ff.FF.color.black.rgb,false)
            }
            
	        }
        
	    #endregion
		
	    switch(e[$"mode"]) { 
        
	        case FF_content.con: {
            
	            if(global.ff.FF.debug_frames) trace("Begin Content (Console)")
            
	            #region Console Mode
                
	                #region String Output; // Skip if mbtn_minimized so offset y isn'true changed
                
	                    if(e[$"output"] and !ttl[$"mbtn"]) {
                        
	                        // Init
	                        var a
	                        if(global.ff.FF.frame.focus == i or !e[$"focus"]) a = con[$"fga"]
	                        else a = con[$"fga"]/2
	                        draw_set_halign(con[$"hvalign"][0])
	                        draw_set_valign(con[$"hvalign"][1])
                        
	                        var arri_h1 = 0 // to hold the first string's height
	                        #region Instance Console
                                
	                                for(var arri = 0; arri < array_length_1d(out[$"arr"]); arri++) {
                                    
	                                    //  get height of current string
	                                    var arri_h = string_height_ext(out[$"arr"][arri],con[$"sep"],con[$"w"])
	                                    if(arri == 0) arri_h1 = arri_h // Save the height of first string in array for use later in clamping yoffset
                                    
	                                    // Draw a string from the array while it would still be inside the frame.
	                                    if(e[$"xy"][1]+con[$"offy"]+content_h > (e[$"xy"][1])
	                                        and e[$"xy"][1]+con[$"offy"]+content_h+arri_h < (e[$"xy"][3]))
	                                        FF_theme_text_ext(con[$"xy"][0]+con[$"offx"],(e[$"xy"][1]+con[$"offy"])+content_h,
	                                            out[$"arr"][arri],con[$"sep"],con[$"w"],con[$"fgc"][0],
	                                            con[$"fgc"][1],con[$"fgc"][2],con[$"fgc"][3],a)
                                    
	                                    // Add last string height to the total height
	                                    content_h += arri_h
                                    
	                                    // Scroll Clamping; using the strings total height, frame height, first and last string heights..
	                                    // We can keep the beginning of the text and end of the text with in the frame while scrolling
	                                    if(arri == array_length_1d(out[$"arr"])-1 and e[$"scroll"])
	                                        con[$"offy"] = clamp(con[$"offy"],-(content_h-(arri_h+global.ff.FF.margin.STR_H)),e[$"h"]-(arri_h1+global.ff.FF.margin.STR_H))
                                    
	                                }
                                
	                            #endregion
                        
	                    }
                    
	                #endregion
                
	                #region String inp_str
                    
	                    if(e[$"input"] and !ttl[$"mbtn"]) {
                        
	                        // BG
	                        draw_set_alpha(e[$"bga"])
	                        FF_theme_rect(npt[$"xy"][0],npt[$"xy"][1],npt[$"xy"][2],npt[$"xy"][3],
	                            con[$"bgc"][0],con[$"bgc"][1],con[$"bgc"][2],con[$"bgc"][3],false)
                        
	                        // FG
	                        if(global.ff.FF.frame.focus == i or !e[$"focus"]) draw_set_alpha(con[$"fga"])
	                        else draw_set_alpha(con[$"fga"]/2)
	                        draw_line_color(npt[$"xy"][0],npt[$"xy"][1],npt[$"xy"][2],npt[$"xy"][1],
	                            con[$"fgc"][0],con[$"fgc"][1])
                        
	                        #region Input Logic
                            
	                            if(global.ff.FF.frame.focus == i and global.ff.FF.frame.component_focus == noone) {
                            // Trim whitespace
	                            keyboard_string = string_trim2(keyboard_string,true,true,false)
                            
	                            // Trim inp_str if bigger than frame
	                            while (crt[$"xy"][2] >= npt[$"xy"][2]-global.ff.FF.margin.SM) {
                                
	                                // Trim from Input and update inp_str again
	                                keyboard_string = string_copy(keyboard_string,0,string_length(keyboard_string)-1)
	                                npt[$"str"] = keyboard_string
                                
	                                // Reupdate Carot POS
	                                crt[$"xy"][0] = (npt[$"xy"][0]+(global.ff.FF.margin.SM+2))+string_width(npt[$"str"])
	                                crt[$"xy"][2] = (npt[$"xy"][0]+(global.ff.FF.margin.STR_H))+string_width(npt[$"str"])
                                
	                            }
                            
	                            // Update Input
	                            if(global.ff.FF.frame.focus == i) npt[$"str"] = keyboard_string
                            
	                            // Enter Input
	                            if(global.ff.FF.key_enter_p and npt[$"str"] != "" and global.ff.FF.frame.focus == i) {
                                
	                                var outi = 0
	                                outi = array_length_1d(out[$"arr"])
	                                npt[$"arr"][npt[$"arri"]] = string_trim2(npt[$"str"],true,true,true)
                                
	                                var str = ""
	                                if(npt[$"time"]) {
	                                    var hrs = floor(global.ff.FF.runtime_minute/60)
	                                    var mns = global.ff.FF.runtime_minute%60
	                                    var scs = global.ff.FF.runtime_second%60
	                                    if(hrs < 10) str += "[0"+string(hrs)+":"
	                                    else str += "["+string(hrs)+":"
	                                    if(mns < 10) str += "0"
	                                    str += string(mns)+":"
	                                    if(scs < 10) str += "0"
	                                    str += string(scs)+"] "
	                                }
	                                str += " > " + string_trim2(npt[$"arr"][npt[$"arri"]],true,true,true)
                                
	                                if(outi > 0 and out[$"arr"][outi-1] == "") out[$"arr"][outi-1] = str
                                else out[$"arr"][outi] = str

                                npt[$"arri"] += 1
	                                keyboard_string = ""
                                
	                                #region Y Offset reset
                                    
	                                    if((e[$"xy"][1]+con[$"offy"])+content_h > npt[$"xy"][1]-global.ff.FF.margin.STR_H*1.5) {
	                                        // Input Field (Bottom)
	                                        con[$"offy"] = ((npt[$"xy"][1]-e[$"xy"][1])-(global.ff.FF.margin.STR_H*1.5))-content_h
	                                    } else if((e[$"tab_group"] and (e[$"xy"][1]+con[$"offy"])+content_h < tg[$"xy"][3])) {
	                                        // Tabs (Top)
	                                        con[$"offy"] = ((tg[$"xy"][3]-tg[$"xy"][1])+(global.ff.FF.margin.STR_H*1.5))-content_h
	                                    } else if((e[$"title"] and (e[$"xy"][1]+con[$"offy"])+content_h < ttl[$"xy"][3])) {
	                                        // Title (Top)
	                                        con[$"offy"] = ((ttl[$"xy"][3]-ttl[$"xy"][1])+(global.ff.FF.margin.STR_H*1.5))-content_h
	                                    } else if((e[$"xy"][1]+con[$"offy"])+content_h < e[$"xy"][1]) {
	                                        // None (Top)
	                                        con[$"offy"] = (e[$"xy"][1]+(global.ff.FF.margin.STR_H*1.5))-content_h
	                                    }
                                    
	                                #endregion
                                
	                            }
                            
	                            }
	                        #endregion
                        
	                        // Carot
	                        if((global.ff.FF.frame.focus == i or !e[$"focus"]) and global.ff.FF.runtime_frame <= room_speed/2) {
	                            draw_set_alpha(e[$"fga"])
	                            FF_theme_rect(crt[$"xy"][0],crt[$"xy"][1],crt[$"xy"][2],crt[$"xy"][3],
	                                con[$"fgc"][0],con[$"fgc"][1],con[$"fgc"][2],con[$"fgc"][3],false)
	                        }
                        
	                        // Text
	                        var a
	                        if(global.ff.FF.frame.focus == i or !e[$"focus"]) a = e[$"fga"]
	                        else a = e[$"fga"]/2
	                        draw_set_halign(fa_left)
	                        draw_set_valign(fa_middle)
	                        FF_theme_text(npt[$"xy"][0]+global.ff.FF.margin.SM,incy,npt[$"str"],
	                            con[$"fgc"][0],con[$"fgc"][1],con[$"fgc"][2],con[$"fgc"][3],a)
                            
	                    }
                    
	                #endregion
                
	            #endregion
            
	            if(global.ff.FF.debug_frames) trace("End Content (Console)")
            
	            break
            
	        }
        
	        case FF_content.cmpnt: {
            
	            if(global.ff.FF.debug_frames) trace("Begin Content (Component)")
            
	            var in_cmp = false
	            if(cmpn[$"varr"] != noone and !ttl[$"mbtn"]) {
                
	                var ret_arr = draw_components(e,[content_h,i,in_cmp])
					
				    // ABORT ABORT ABORT ABORT ABORT
				    if(global.ff.FF.frame.draw_break) break
				    // ABORT ABORT ABORT ABORT ABORT
					
	                // Unpack
	                e[$"content_ho"] = ret_arr[0]
	                i = ret_arr[1]
	                in_cmp = ret_arr[2]
                    
	                if(!e[$"resize"] and e[$"autosize"]) {
                    
	                    // Preserve design dimensions; only the visible extent follows measurement.
	                    if(!e.size_cfg.enabled and !e.title)
	                        e.w = clamp(e.w,min(global.ff.FF.margin.RW8,global.ff.FF.runtime_width),global.ff.FF.runtime_width)
	                    e.xy[2] = e.xy[0] + e.w
	                    e.xy[3] = e.xy[1] + FF_layout_visible_height(e)
                    
	                }
                
	                /* Legacy
	                // Resize Frame?
	                if(!e[$"resize"] and e[$"autosize"]) {
                    
	                    // Init Width to Set
	                    if(e[$"title"]) e[$"w"] = clamp(e[$"w"],ttl[$"w_mn"],global.ff.FF.runtime_width)
	                    else e[$"w"] = clamp(e[$"w"],global.ff.FF.margin.RW8,global.ff.FF.runtime_width)
                    
	                    // Apply New Height + Width
	                    e[$"xy"][3] = content_h + cmpn[$"marginy"]
	                    e[$"xy"][2] = e[$"xy"][0] + e[$"w"]
	                    e[$"h"] = e[$"xy"][3] - e[$"xy"][1]
                    
	                }
	                */
                
	                if(in_cmp or !FF_pointer_input("MBL")) e[$"drag_override"] = in_cmp
                
	            }
            
	            if(global.ff.FF.debug_frames) trace("End Content (Component)")
            
	            break
            
	        }
        
	    }
    
	    // ABORT ABORT ABORT ABORT ABORT
	    if(global.ff.FF.frame.draw_break) break
	    // ABORT ABORT ABORT ABORT ABORT
    
	    #region Tabs; Change frames
        
	        if(e[$"tab_group"] and !ttl[$"mbtn"]) {
            
	            var tar = global.ff.FF.frame.tab_array_map[$string(tg[$"uid"])]
                var strict_tab_press = (tg[$"require_press"] == true)
                if(strict_tab_press and (global.ff.FF.MBLP or !global.ff.FF.MBL and !global.ff.FF.MBLR)) tg.press_uid = noone
	            var sz = 0
                if(is_array(tar)) sz = array_length(tar)
	            var tw = (tg[$"xy"][2]-tg[$"xy"][0])/max(1,sz)
	            var totw = 0
	            var in_t = false
                var over_tab = false
            
	            for(var tari = 0; tari < sz; tari++) {
                
	                var uid = tar[tari]
	                var tmx = tg[$"xy"][0]+(((tg[$"xy"][0]+tw)-tg[$"xy"][0])/2)
	                var tmy = tg[$"xy"][1]+((tg[$"xy"][3]-tg[$"xy"][1])/2)
	                var xy = [tg[$"xy"][0]+totw,tg[$"xy"][1],tg[$"xy"][0]+tw+totw,tg[$"xy"][3]]
	                in_t = FF_frame_pointer_here() and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xy[0] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xy[2] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xy[1] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xy[3]
	                if(in_t) {
                    if(strict_tab_press and FF_pointer_input("MBLP")) tg.press_uid = uid
                    over_tab = true
                    e.drag_override = true
                }
                
	                if(e[$"uid"] != uid) { // Unselected Tab
                    
	                    // BG
	                    draw_set_alpha(ttl[$"bga"])
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"]) {
                        
	                        if(in_t and FF_pointer_input("MBL")) {
                            
	                            if(array_equals(ttl[$"bgc"],ttl[$"bgc_o"]))
	                                ttl[$"bgc"] = FF_theme_pressed_colors(ttl[$"bgc"])
                            
	                        } else {
                            
	                            if(!array_equals(ttl[$"bgc"],ttl[$"bgc_o"]))
	                                ttl[$"bgc"] = array_dupe(ttl[$"bgc"],ttl[$"bgc_o"])
                            
	                        }
                        
	                    } else draw_set_alpha(ttl[$"bga"]/2)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],ttl[$"bgc"][0],
	                        ttl[$"bgc"][1],ttl[$"bgc"][2],ttl[$"bgc"][3],false)
                    
	                    // FG
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"]) draw_set_alpha(ttl[$"fga"])
	                    else draw_set_alpha(ttl[$"fga"]/2)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],ttl[$"fgc"][0],
	                        ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],true)
                    
	                    // Text
	                    var a
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"]) a = ttl[$"fga"]
	                    else a = ttl[$"fga"]/2
	                    draw_set_halign(fa_middle)
	                    draw_set_valign(fa_center)
	                    FF_theme_recovery_tab_text(e,uid,tmx+totw,tmy,ttl.bgc,ttl.fgc,a)
                    
	                    if(in_t and FF_pointer_input("MBLR") and global.ff.FF.runtime_frame_delay == 0
                        and (!strict_tab_press or tg.press_uid == uid)) {

                            FF_tab_request(tg.uid,uid)
                        
	                    }
                    
	                } else { // Selected Tab
                    
	                    // BG
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"])
	                        draw_set_alpha(ttl[$"bga"])
	                    else draw_set_alpha(ttl[$"bga"]/2)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],ttl[$"fgc"][0],
	                        ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
                    
	                    // FG
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"]) draw_set_alpha(ttl[$"fga"])
	                    else draw_set_alpha(ttl[$"fga"]/2)
	                    FF_theme_rect(xy[0],xy[1],xy[2],xy[3],ttl[$"fgc"][0],
	                        ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],true)
                    
	                    // Text
	                    var a
	                    if(global.ff.FF.frame.focus == i or !e[$"focus"]) a = ttl[$"fga"]
	                    else a = ttl[$"fga"]/2
	                    draw_set_halign(fa_middle)
	                    draw_set_valign(fa_center)
	                    FF_theme_recovery_tab_text(e,uid,tmx+totw,tmy,ttl.fgc,ttl.bgc,a)
                    
	                }
                
	                // Update Vars
	                totw += tw
	                t_min_w += string_width(string(uid))*2+(global.ff.FF.margin.SM*2)
                
	            }
            
	            // Un-invert bgc if haven't already
	            if(!array_equals(ttl[$"bgc"],ttl[$"bgc_o"]))
	                ttl[$"bgc"] = array_dupe(ttl[$"bgc"],ttl[$"bgc_o"])
            
	            // Update drag_override; Unless mouse is being clicked
	            // Avoids dragging again after moving out if mouse is still clicked
	            if(over_tab) e.drag_override = true
                else if(e.mode != FF_content.cmpnt and !FF_pointer_input("MBL")) e.drag_override = false
            
	        }
        
	    #endregion
    
	    if(global.ff.FF.frame.draw_break) break

	    #region Title; Drawn last so it always on top
        
	        if(e[$"title"]) {
                var _recovery_title=FF_theme_recovery_title_begin(e,ttl);
            
	            // Init Button coordinates
	            // Exit Button
	            var xbtn_xy
	            xbtn_xy[0] = ttl[$"xy"][2]-global.ff.FF.margin.SM // Coordinates are backwards since button is right-aligned
	            xbtn_xy[1] = ttl[$"xy"][3]-global.ff.FF.margin.SM // i.e. Drawing Bottom-Right to Top-Left
	            xbtn_xy[2] = xbtn_xy[0]-global.ff.FF.margin.STR_H
	            xbtn_xy[3] = ttl[$"xy"][1]+global.ff.FF.margin.SM
	            var xbtnx = xbtn_xy[2]+((xbtn_xy[0]-xbtn_xy[2])/2)
	            var xbtny = xbtn_xy[3]+((xbtn_xy[1]-xbtn_xy[3])/2)
            
	            // Pin Button
	            var pbtn_xy
	            pbtn_xy[0] = xbtn_xy[2]-global.ff.FF.margin.SM // Coordinates are backwards since button is right-aligned
	            pbtn_xy[1] = xbtn_xy[1] // i.e. Drawing Bottom-Right to Top-Left
	            pbtn_xy[2] = pbtn_xy[0]-global.ff.FF.margin.STR_H
	            pbtn_xy[3] = xbtn_xy[3]
	            var pbtnx = pbtn_xy[2]+((pbtn_xy[0]-pbtn_xy[2])/2)
	            var pbtny = pbtn_xy[3]+((pbtn_xy[1]-pbtn_xy[3])/2)
            
	            // Minimize Button
	            var mbtn_xy
	            mbtn_xy[0] = pbtn_xy[2]-global.ff.FF.margin.SM // Coordinates are backwards since button is right-aligned
	            mbtn_xy[1] = pbtn_xy[1] // i.e. Drawing Bottom-Right to Top-Left
	            mbtn_xy[2] = mbtn_xy[0]-global.ff.FF.margin.STR_H
	            mbtn_xy[3] = pbtn_xy[3]
	            var mbtnx = mbtn_xy[2]+((mbtn_xy[0]-mbtn_xy[2])/2)
	            var mbtny = (mbtn_xy[3]+((mbtn_xy[1]-mbtn_xy[3])/2))-global.ff.FF.margin.SM
	            var btns_w = (xbtn_xy[0]-mbtn_xy[2])+(global.ff.FF.margin.SM*2) // Get total of buttons width to add to lbl_mn_w
	            ttl[$"w_mn"] = string_width(ttl[$"uid"])+btns_w+global.ff.FF.margin.SM // Update lbl_mn_w
	            if(e[$"tab_group"]) ttl[$"w_mn"] += string_width(" " + tg[$"uid"])
            
	            // BG
	            draw_set_alpha(ttl[$"bga"])
	            FF_theme_rect(ttl[$"xy"][0],ttl[$"xy"][1],ttl[$"xy"][2],ttl[$"xy"][3],
	                ttl[$"bgc"][0],ttl[$"bgc"][1],ttl[$"bgc"][2],ttl[$"bgc"][3],false)
            
	            // FG
	            if(global.ff.FF.frame.focus == i or !e[$"focus"]) draw_set_alpha(ttl[$"fga"])
	            else draw_set_alpha(ttl[$"fga"]/2)
	            draw_line_color(ttl[$"xy"][0],ttl[$"xy"][3],ttl[$"xy"][2],ttl[$"xy"][3],
	                ttl[$"fgc"][3],ttl[$"fgc"][2])
            
	            // Label
	            var l_str_x = ttl[$"xy"][0]+global.ff.FF.margin.SM
	            var l_str_y = ttl[$"xy"][1]+((ttl[$"xy"][3]-ttl[$"xy"][1])/2)
	            draw_set_halign(fa_left)
	            draw_set_valign(fa_center)
	            var a
	            if(global.ff.FF.frame.focus == i or !e[$"focus"]) a = FF_theme_focus_alpha(ttl.str_cfg,"fgc",ttl.bga)
	            else a = FF_theme_focus_alpha(ttl.str_cfg,"fgc",ttl.bga)/2
	            if(e[$"tab_group"] and !tg[$"hide_uid"]) FF_theme_text(l_str_x,l_str_y,ttl[$"uid"] + " " + tg[$"uid"],
	                ttl[$"str_cfg"][$"fgc"][0],ttl[$"str_cfg"][$"fgc"][1],ttl[$"str_cfg"][$"fgc"][2],ttl[$"str_cfg"][$"fgc"][3],a)
	            else FF_theme_text(l_str_x,l_str_y,ttl[$"uid"],ttl[$"str_cfg"][$"fgc"][0],ttl[$"str_cfg"][$"fgc"][1],
	                ttl[$"str_cfg"][$"fgc"][2],ttl[$"str_cfg"][$"fgc"][3],a)
            
	            #region Label Buttons
                
	                // We don'true draw any buttons at all if none of them are enabled
	                if(e[$"xbtn"] or e[$"pbtn"] or e[$"mbtn"]) {
                    
	                    #region X Button
                        
	                        // Mouse In Logic
	                        if(FF_frame_pointer_here() and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > xbtn_xy[2] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < xbtn_xy[0]
	                            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > xbtn_xy[3] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < xbtn_xy[1]
	                            and (global.ff.FF.frame.focus == i or !e[$"focus"])
	                            and e[$"xbtn"]) {
                            
	                            // Highlight/Fill
	                            draw_set_alpha(ttl[$"fga"])
	                            if(FF_pointer_input("MBL")) {
                                
	                                if(array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = FF_theme_pressed_colors(ttl[$"fgc"])
                                
	                            } else {
                                
	                                if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                                
	                            }
	                            FF_theme_rect(xbtn_xy[0],xbtn_xy[1],xbtn_xy[2],xbtn_xy[3],ttl[$"fgc"][0],
	                                ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
                            
	                            // Close out Frame
	                            if(FF_pointer_input("MBLR")) {
                                
	                                FF_theme_recovery_title_end(ttl,_recovery_title);
                                    FF_frame_close(e.uid)
	                                return noone
                                
	                            }
                            
	                        } else { // Mouse Out Logic
                            
	                            // Highlight/Fill
	                            if((global.ff.FF.frame.focus == i or !e[$"focus"]) and e[$"xbtn"]) {
                                
	                                draw_set_alpha(ttl[$"fga"])
                                
	                            } else {
                                
	                                draw_set_alpha(ttl[$"fga"]/2)
                                
	                                if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                                
	                            }
	                            FF_theme_rect(xbtn_xy[0],xbtn_xy[1],xbtn_xy[2],xbtn_xy[3],ttl[$"fgc"][0],
	                                ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
                            
	                        }
                        
	                        // Icon/Char
	                        var a
	                        if((global.ff.FF.frame.focus == i or !e[$"focus"]) and e[$"xbtn"]) a = ttl[$"fga"]
	                        else a = ttl[$"fga"]/2
	                        draw_set_halign(fa_middle)
	                        draw_set_valign(fa_center)
	                        FF_theme_text(xbtnx,xbtny,"x",ttl[$"bgc"][0],ttl[$"bgc"][1],
	                            ttl[$"bgc"][2],ttl[$"bgc"][3],a)
                        
	                        // Un-invert colors when done drawing this if haven't already
	                        if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                            ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                        
	                    #endregion
                    
	                    #region Pin Button
                        
	                        // Mouse In Logic
	                        if(FF_frame_pointer_here() and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > pbtn_xy[2] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < pbtn_xy[0]
	                            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > pbtn_xy[3] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < pbtn_xy[1]
	                            and (global.ff.FF.frame.focus == i or !e[$"focus"])
	                            and e[$"pbtn"]) {
                            
	                            // Highlight/Fill
	                            draw_set_alpha(ttl[$"fga"])
	                            if(FF_pointer_input("MBL")) {
                                
	                                if(!ttl[$"pbtn"]) draw_set_alpha(ttl[$"fga"]*.5)
                                
	                                if(array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = FF_theme_pressed_colors(ttl[$"fgc"])
                                
	                            } else {
                                
	                                if(!ttl[$"pbtn"]) draw_set_alpha(ttl[$"fga"]*.75)
                                
	                                if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                                
	                            }
	                            if(ttl[$"pbtn"]) FF_theme_rect(pbtn_xy[0],pbtn_xy[1],pbtn_xy[2],pbtn_xy[3],
	                                ttl[$"fgc"][0],ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
	                            else FF_theme_rect(pbtn_xy[0],pbtn_xy[1],pbtn_xy[2],pbtn_xy[3],
	                                ttl[$"fgc"][0],ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],true)
                            
	                            // Toggle on release
	                            if(FF_pointer_input("MBLR")) ttl[$"pbtn"] = !ttl[$"pbtn"]
                            
	                        } else { // Mouse out Logic
                            
	                            // Highlight/Fill
	                            if((global.ff.FF.frame.focus == i or !e[$"focus"]) and e[$"pbtn"]) draw_set_alpha(ttl[$"fga"])
	                            else draw_set_alpha(ttl[$"fga"]/2)
	                            if(ttl[$"pbtn"]) FF_theme_rect(pbtn_xy[0],pbtn_xy[1],pbtn_xy[2],pbtn_xy[3],
	                                ttl[$"fgc"][0],ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
	                            else FF_theme_rect(pbtn_xy[0],pbtn_xy[1],pbtn_xy[2],pbtn_xy[3],
	                                ttl[$"fgc"][0],ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],true)
                            
	                        }
                        
	                        // Un-invert colors when done drawing this if haven't already
	                        if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                            ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                        
	                    #endregion
                    
	                    #region Min Button
                        
	                        // Mouse In Logic
	                        if(FF_frame_pointer_here() and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > mbtn_xy[2] and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < mbtn_xy[0]
	                            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > mbtn_xy[3] and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < mbtn_xy[1]
	                            and (global.ff.FF.frame.focus == i or !e[$"focus"])
	                            and e[$"mbtn"]) {
                            
	                            // Highlight/Fill
	                            draw_set_alpha(ttl[$"fga"])
	                            if(FF_pointer_input("MBL")) {
                                
	                                if(array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = FF_theme_pressed_colors(ttl[$"fgc"])
                                
	                            } else {
                                
	                                if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                                    ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                                
	                            }
	                            FF_theme_rect(mbtn_xy[0],mbtn_xy[1],mbtn_xy[2],mbtn_xy[3],ttl[$"fgc"][0],
	                                ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
                            
	                            // Toggle Minimize
	                            if(FF_pointer_input("MBLR")) frame_minimize(e)
                            
	                        } else { // Mouse Out Logic
                            
	                            // Highlight/Fill
	                            if((global.ff.FF.frame.focus == i or !e[$"focus"]) and e[$"mbtn"]) draw_set_alpha(ttl[$"fga"])
	                            else draw_set_alpha(ttl[$"fga"]/2)
	                            FF_theme_rect(mbtn_xy[0],mbtn_xy[1],mbtn_xy[2],mbtn_xy[3],ttl[$"fgc"][0],
	                                ttl[$"fgc"][1],ttl[$"fgc"][2],ttl[$"fgc"][3],false)
                            
	                        }
                        
	                        // Icon/Char
	                        var a
	                        if((global.ff.FF.frame.focus == i or !e[$"focus"]) and e[$"mbtn"]) a = ttl[$"fga"]
	                        else a = ttl[$"fga"]/2
	                        draw_set_halign(fa_middle)
	                        draw_set_valign(fa_center)
	                        FF_theme_text(mbtnx,mbtny,"_",ttl[$"bgc"][0],ttl[$"bgc"][1],
	                            ttl[$"bgc"][2],ttl[$"bgc"][3],a)
                        
	                        // Un-invert colors when done drawing this if haven't already
	                        if(!array_equals(ttl[$"fgc"],ttl[$"fgc_o"]))
	                            ttl[$"fgc"] = array_dupe(ttl[$"fgc"],ttl[$"fgc_o"])
                        
	                    #endregion
                    
	                }
                
	            #endregion
            
            FF_theme_recovery_title_end(ttl,_recovery_title);
	        }
        
	        // Update Label Min Width if tab_group_active width is greater; Whether there is label_active or not
	        ttl[$"w_mn"] = max(ttl[$"w_mn"],t_min_w)
        
	    #endregion
    
	    #region Stretch Indicator
        
	        if((global.ff.FF.frame.focus == i or !e[$"focus"]) and global.ff.FF.key_control and !ttl[$"pbtn"] and e[$"resize"]) {
            
	            // Init Triangle X/Y; Bottom Right Corner
	            var xx1 = (e[$"xy"][2])-global.ff.FF.margin.SM
	            var yy1 = (e[$"xy"][3])-global.ff.FF.margin.SM
	            var xx2 = xx1-global.ff.FF.margin.BG
	            var yy2 = yy1
	            var xx3 = xx1
	            var yy3 = yy1-global.ff.FF.margin.BG
            
	            draw_set_alpha(e[$"fga"])
	            draw_set_color(e[$"fgc"][0])
	            draw_triangle(xx1,yy1,xx2,yy2,xx3,yy3,false)
            
	        }
        
	    #endregion
    
	    #region FG; Drawn Last so it is on top
        
	        if(e[$"fg"]) { // Draw unless fg disabled
            
	            if(global.ff.FF.frame.focus == i or !e[$"focus"]) draw_set_alpha(e[$"fga"])
	            else draw_set_alpha(e[$"fga"]/2)
	            FF_theme_rect(e[$"xy"][0],e[$"xy"][1],e[$"xy"][2],e[$"xy"][3],
	                e[$"fgc"][0],e[$"fgc"][1],e[$"fgc"][2],e[$"fgc"][3],true)
            
	        }
        
	    #endregion
    
	    if(global.ff.FF.debug_frames) trace("End " + global.ff.FF.frame.map_list[|i][$"uid"])
    
	}


	// ABORT ABORT ABORT ABORT ABORT
	if(global.ff.FF.frame.draw_break) return noone
	// ABORT ABORT ABORT ABORT ABORT

	if(global.ff.FF.debug) trace("End Draw Frames 1")

	return noone

}

function draw_components(e, var_arr) {

	// Params
	// Frame or Parent
	// Array of Vars passed/returned associated with component drawing, see below

	// Var Arr Init
	var content_h = var_arr[0]      // Out Total Height (con+cmps); Relevant to Frames
	var i = var_arr[1]              // i; index in global.ff.FF.frame.map_list for drawn frame; Relevant to Frames
	var in_cmp = var_arr[2]         // in_cmp; Whether or not mouse inside a component; to override certain controls

	// Parent Inits
	var re_sz = e[$"resize"]            // re_sz; Whether frame/container will be resized to accomodate height
	var auto_sz = e[$"autosize"]
	var scroll = e[$"scroll"]           // scroll; Whether the frame/container is scrollable or not

	// Other Init
	var varr = e[$"cmpnt_cfg"][$"varr"]      // Anything using this should have all components in FFk.cmpnt_cfg in FFk.varr
	var marx = e[$"cmpnt_cfg"][$"marginx"]
	var mary = e[$"cmpnt_cfg"][$"marginy"]
	var hv   = e[$"cmpnt_cfg"][$"hvalign"]
    var space_evenly = e.cmpnt_cfg[$"space_evenly"] == true and !scroll and !re_sz and !auto_sz
    var row_group_size = 1
    if(space_evenly and is_real(e.cmpnt_cfg[$"row_group_size"]))
        row_group_size = max(1,floor(e.cmpnt_cfg.row_group_size))
    var column_group_size = 1
    if(space_evenly and is_real(e.cmpnt_cfg[$"column_group_size"]))
        column_group_size = max(1,floor(e.cmpnt_cfg.column_group_size))
	var x1 = (e[$"xy"][0] + marx) - global.ff.FF.surface_xy[0]
	var y1 = (e[$"xy"][1] + content_h + mary) - global.ff.FF.surface_xy[1]
	var x2 = (e[$"xy"][2] - marx) - global.ff.FF.surface_xy[0]
	var y2 = (e[$"xy"][3] - mary) - global.ff.FF.surface_xy[1]
	var ew = x2-x1
	var eh = y2-y1

	#region Draw Logic
    
	    // Init Y Loop
	    var varrh = array_height_2d(varr)
	    var remh = e[$"h"] - (space_evenly ? content_h : 0)
	    var realigny = false
	    var do_draw = false
	    var remh_div = 0
    
	    // Y Loop
	    for(var iy = 0; iy < varrh; iy++) {
        
	        // Init X Loop
	        var prvy = noone
	        var remw = e[$"w"]
        
	        // We want the tallest component as prvy
	        if(iy > 0) {
            
	            var arr_sz = array_length_2d(varr,iy-1)
	            prvy = varr[iy-1][0]
	            if(arr_sz > 1)
	                for(var iz = 1; iz < arr_sz; iz++)
	                    if(varr[iy-1][iz][$"h"] > prvy[$"h"])
	                        prvy = varr[iy-1][iz]
            
	        }
        
	        // Init Rest
	        var varrw = array_length_2d(varr,iy)
            var _center_pairs=space_evenly and e.cmpnt_cfg[$"center_label_pairs"]==true
                and (hv[0]==fa_center or hv[0]==fa_middle) and FF_layout_label_pair_row(varr[iy]);
	        var used_h = 0
	        var realignx = false
        
	        // X Loop
	        for(var ix = 0; ix < varrw; ix++) {
            
	            // Init
	            var prvx = noone
	            var used_w = 0
	            if(ix > 0) prvx = varr[iy][ix-1]
	            var cmp = varr[iy][ix]
	            if(cmp = noone) continue
            
	            // If from frame, check focus stuff (i being index in global.ff.FF.frame.map_list)
	            if(i != noone) {
                
	                #region Set Override
                    
	                    if(!FF_pointer_here() or (global.ff.FF.frame.pointer_component != noone and global.ff.FF.frame.pointer_component != cmp)
	                        or (e[$"focus"] and global.ff.FF.frame.focus != i)) cmp[$"override"] = true
	                    else cmp[$"override"] = false
                    
	                #endregion
                
	                #region Component Alpha w/ Frame during Focus mode
                    
	                    if(e[$"focus"] and global.ff.FF.frame.focus != i) {
                        
	                        cmp[$"bga"] = e[$"bga"]/2
	                        cmp[$"fga"] = e[$"fga"]/2
                        
	                    } else if(e[$"focus"] and global.ff.FF.frame.focus == i) {
                        
	                        cmp[$"bga"] = e[$"bga"]
	                        cmp[$"fga"] = e[$"fga"]
                        
	                    }
                    
	                #endregion
                
	            }
            
	            // Optional shared theme-editor row track; resolve before clipping and drawing.
            if(do_draw and e.cmpnt_cfg[$"theme_aligned_fill"]==true)
                FF_theme_layout_item(varr,iy,ix,x1,y1,x2,y2);

            #region Out of Frame/Container Skip (When Drawing/Not autosizing)
                
	                if(do_draw and !auto_sz) {
                    
	                    // In surface..
	                    if(global.ff.FF.surface_xy != [0,0]) {
                        
	                        if(cmp[$"xy"][1] > e[$"xy"][3]-global.ff.FF.surface_xy[1]
	                            or cmp[$"xy"][3] < e[$"xy"][1]-global.ff.FF.surface_xy[1]) continue
                        
	                    // Not in surface..
	                    } else {
                        
	                        if(cmp[$"xy"][1] > e[$"xy"][3]
	                            or cmp[$"xy"][3] < e[$"xy"][1]) continue
                        
	                    }
                    
	                }
                
	            #endregion
				
				// ABORT ABORT ABORT ABORT ABORT
				if(global.ff.FF.frame.draw_break) return noone
				// ABORT ABORT ABORT ABORT ABORT
				
	            // "Stages" because we have to setup different things each stage
	            #region Component Stages (Three Stages, Init/Realign/Draw)
            
	                if(!realignx and !realigny and !do_draw) {
                    
	                    #region Init Component Positions/Bounds
                        
	                        switch(cmp[$"cmpnt_type"]) {
                            
	                            #region Button
                                
	                                case FF_component.btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Button..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Scroll?
	                                    if(scroll and prvy == noone)
	                                        cmp[$"xy"][1] += e[$"scrolly"]
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Bind Button
                                
	                                case FF_component.bnd_btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Bind Button..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Entry Button
                                
	                                case FF_component.ent_btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Entry Button..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Scroll?
	                                    if(scroll and prvy == noone)
	                                        cmp[$"xy"][1] += e[$"scrolly"]
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Slider
                                
	                                case FF_component.sldr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Slider..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // String Adjust
	                                    var h_adj = 0
	                                    if(cmp[$"str"] != noone and cmp[$"str"] != "") {
                                        
	                                        h_adj = round(global.ff.FF.margin.STR_H*1.34)
	                                        cmp[$"xy"][1] += h_adj
                                        
	                                    }
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0]+((e[$"w"]/varrw)*(ix))+(marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h+content_h+mary+string_height("|")
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary+string_height("|"))
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-(mary+h_adj)
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]-h_adj
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Picker
                                
	                                case FF_component.pckr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Picker..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h+content_h+mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Color Picker
                                
	                                case FF_component.col_pckr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Color Picker..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    var w_dlt = 0
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                    
	                                    if(ix > 0) {
                                        
	                                        var prv = varr[iy][ix-1]
	                                        if(prv[$"cmpnt_type"] == FF_component.lbl
	                                            and prv[$"bound"][2] != noone) {
                                            
	                                            var x1o = cmp[$"xy"][0]
	                                            cmp[$"xy"][0] = prv[$"bound"][2] + marx
	                                            w_dlt = abs(x1o-cmp[$"xy"][0])
                                            
	                                        }
                                        
                                        
	                                    }
                                    
	                                    cmp[$"xy"][1] = con_tot_h+content_h+mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w + w_dlt
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Iterator
                                
	                                case FF_component.iter: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Iterator..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    var w_dlt = 0
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                    
	                                    if(ix > 0) {
                                        
	                                        var prv = varr[iy][ix-1]
	                                        if(prv[$"cmpnt_type"] == FF_component.lbl
	                                            and prv[$"bound"][2] != noone) {
                                            
	                                            var x1o = cmp[$"xy"][0]
	                                            cmp[$"xy"][0] = prv[$"bound"][2] + marx
	                                            w_dlt = abs(x1o-cmp[$"xy"][0])
                                            
	                                        }
                                        
                                        
	                                    }
                                    
	                                    cmp[$"xy"][1] = con_tot_h+content_h+mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w + w_dlt
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Toggle
                                
	                                case FF_component.togl: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Toggle..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    var slot_square = cmp[$"square_in_slot"] == true
                                    var slot_w = max(1,round(cmp.w_pct*ew))
                                    var slot_side = max(1,min(slot_w,round(cmp.h_pct*eh)))
                                    var avg_pct = (cmp[$"w_pct"]+cmp[$"h_pct"])/2
	                                    var avg_wh = (eh+ew)/2
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + (slot_square ? slot_side : round(avg_pct*avg_wh))
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (slot_square ? slot_side : round(avg_pct*avg_wh))
                                    
	                                    cmp[$"w"] = cmp[$"xy"][2]-cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3]-cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
                                    
	                                    var h = cmp[$"xy"][3] - cmp[$"xy"][1]
	                                    var x_adj = ((((e[$"w"]/varrw)*(ix+1))-(e[$"w"]/(2*varrw)))-(h/2))-(string_width(cmp[$"str"])/2)
	                                    cmp[$"xy"][0] = e[$"xy"][0] + x_adj
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + h
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
                                    
	                                    // Set Right Bound (For Text Wrapping)
	                                    cmp[$"bound"] = []
	                                    if(ix+1 < varrw) {
	                                        var cmp2 = varr[iy][ix+1]
	                                        var x_adj2 = (((((e[$"w"]/varrw)*(ix+2))-(e[$"w"]/(2*varrw)))-(h/2))-(string_width(cmp2[$"str"])/2))-global.ff.FF.margin.SM
	                                        cmp[$"bound"][2] = e[$"xy"][0] + x_adj2
	                                    } else cmp[$"bound"][2] = e[$"xy"][2] - global.ff.FF.margin.SM
	                                    */
                                    
	                                    // Space for Text
	                                    var txt_adj = 0
	                                    if(!slot_square and cmp[$"str"] != noone and cmp[$"str"] != "")
	                                        txt_adj = (cmp[$"w"]*2)
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][0]+(slot_square ? slot_w : cmp.w)+marx+txt_adj
                                    if(slot_square) {
                                        var slot_dx = round((slot_w-slot_side)/2)
                                        cmp.xy[0] += slot_dx
                                        cmp.xy[2] += slot_dx
                                    }
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Dropdown
                                
	                                case FF_component.drop: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Dropdown..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Horizontal Spacer
                                
	                                case FF_component.horiz_spcr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Horizontal Spacer..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]        // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]+round(global.ff.FF.margin.STR_H*0.25)        // If not first on Y-Axis..
                                    
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh) + round(global.ff.FF.margin.STR_H*0.25)
                                    
	                                    cmp[$"w"] = cmp[$"xy"][2]-cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3]-cmp[$"xy"][1]
                                    
	                                    /*
	                                    cmp[$"w_mx"] = e[$"w"]
	                                    cmp[$"w"] = cmp[$"w_mx"]*cmp[$"w_mult"]
                                    
	                                    var midx = e[$"xy"][0]+((e[$"xy"][2]-e[$"xy"][0])/2)
                                    
	                                    cmp[$"xy"][0] = midx - (cmp[$"w"]/2)
	                                    cmp[$"xy"][1] = content_h + mary
	                                    cmp[$"xy"][2] = midx + (cmp[$"w"]/2)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + mary*2
	                                    if(cmp[$"type"] == FF_spacer.bar_fill
	                                        or cmp[$"type"] == FF_spacer.bar_line)
	                                        used_h = max(used_h,mary*3)
	                                    else used_h = max(used_h,mary*2)
                                    
	                                    cmp[$"h"] = cmp[$"xy"][3]-cmp[$"xy"][1]
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]-round(global.ff.FF.margin.STR_H*0.25)
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Vertical Spacer
                                
	                                case FF_component.vert_spcr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Vertical Spacer..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    // Update width relative to frame size based on initial setting
	                                    cmp[$"h_mx"] = e[$"h"]
	                                    cmp[$"h"] = cmp[$"h_mx"]*cmp[$"h_mult"]
                                    
	                                    // Init x1
	                                    if(prvx == noone) cmp[$"xy"][0] = e[$"xy"][0] + marx
	                                    else if(prvx != noone and !is_undefined(prvx[$"bound"]))
	                                        cmp[$"xy"][0] = prvx[$"bound"][2]
	                                    else cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                    
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"] - mary
	                                    used_h = max(used_h,cmp[$"xy"][3]-cmp[$"xy"][1])
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Input field
                                
	                                case FF_component.inpf: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Input Field..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // String Adjust
	                                    var h_adj = 0
	                                    if(cmp[$"str"] != noone and cmp[$"str"] != "") {
                                        
	                                        h_adj = round(global.ff.FF.margin.STR_H*1.34)
	                                        cmp[$"xy"][1] += h_adj
                                        
	                                    }
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + global.ff.FF.margin.STR_H*1.5
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = (con_tot_h + content_h + mary) + cmp[$"offy"]
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp_w
	                                    cmp[$"xy"][3] = (cmp[$"xy"][1] + global.ff.FF.margin.STR_H+(global.ff.FF.margin.SM*2))
	                                    used_h = max(used_h,((cmp[$"xy"][3]-cmp[$"xy"][1])+mary)+cmp[$"offy"])
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-(mary+h_adj)
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]-h_adj
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Multi-Line Field
                                
	                                case FF_component.multf: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Multi-Line Field/Area..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    // Init x1
	                                    if(prvx == noone) cmp[$"xy"][0] = e[$"xy"][0] + marx
	                                    else if(prvx != noone and !is_undefined(prvx[$"bound"]))
	                                        cmp[$"xy"][0] = prvx[$"bound"][2]
	                                    else cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                    
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"] - mary
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Label
                                
	                                case FF_component.lbl: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Label..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Text Width 
	                                    cmp[$"h"] = cmp[$"xy"][3]-cmp[$"xy"][1]
                                    cmp[$"w_mx"] = cmp[$"xy"][2]-cmp[$"xy"][0]
	                                    cmp[$"w"] = string_width_ext(cmp[$"str"],global.ff.FF.margin.STR_H,cmp[$"w_mx"])
                                    
	                                    /* Legacy
	                                    cmp[$"w_mx"] = (e[$"w"]-(marx*2))/varrw
	                                    cmp[$"w"] = string_width_ext(cmp[$"str"],global.ff.FF.margin.STR_H,cmp[$"w_mx"])
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w_mx"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + (mary*2)
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Vertical Bar
                                
	                                case FF_component.vbar: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Vertical Bar..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    /* Legacy
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw) - ((cmp[$"w"]))
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + (cmp[$"w"])
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"]
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Preview
                                
	                                case FF_component.preview: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Preview..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // String Adjust
	                                    var h_adj = 0
	                                    if(cmp[$"str"] != noone and cmp[$"str"] != "") {
                                        
	                                        h_adj = round(global.ff.FF.margin.STR_H*1.34)
	                                        cmp[$"xy"][1] += h_adj
                                        
	                                    }
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    var total_w = (e[$"w"]/varrw)
	                                    var alotted_w = total_w-marx*2
                                    
	                                    // Start Left
	                                    cmp[$"xy"][0] = (e[$"xy"][0]+marx) + (total_w*ix)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
                                    
	                                    // Adjust X/Y
	                                    // X
	                                    if(cmp[$"hvalign"][0] == fa_middle)
	                                        cmp[$"xy"][0] += round((alotted_w-cmp[$"w"])/2)
	                                    if(cmp[$"hvalign"][0] == fa_right)
	                                        cmp[$"xy"][0] += round((alotted_w-cmp[$"w"]))
	                                    // Y N/A
                                    
	                                    // Add Width/Height
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"]
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-(mary+h_adj)
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]-h_adj
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Slot Grid
                                
	                                case FF_component.slot_grid: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Slot Grid..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // String Adjust
	                                    var h_adj = 0
	                                    if(cmp[$"str"] != noone and cmp[$"str"] != "") {
                                        
	                                        h_adj = round(global.ff.FF.margin.STR_H*1.34)
	                                        cmp[$"xy"][1] += h_adj
                                        
	                                    }
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    // Default X/Y
	                                    cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
                                    
	                                    // Bound Via Left
                                    
	                                    if(ix > 0) {
                                        
	                                        var cmp_prv = varr[iy][ix-1]
	                                        cmp[$"xy"][0] = cmp_prv[$"bound"][2]
                                        
	                                    }
                                    
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"]
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-(mary+h_adj)
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]-h_adj
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Component List
                                
	                                case FF_component.cmp_list: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Component List..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    // Init x1
	                                    if(prvx == noone) cmp[$"xy"][0] = e[$"xy"][0] + marx
	                                    else if(prvx != noone and !is_undefined(prvx[$"bound"]))
	                                        cmp[$"xy"][0] = prvx[$"bound"][2]
	                                    else cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                        
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"] - mary
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Container
                                
	                                case FF_component.contain: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Setup Container..")
                                    
	                                    // Init x1/y1
	                                    if(prvx == noone) cmp[$"xy"][0] = x1               // If first on X-Axis..
	                                    else cmp[$"xy"][0] = prvx[$"bound"][2]          // If not first on X-Axis..
	                                    if(prvy == noone) cmp[$"xy"][1] = y1               // If first on Y-Axis..
	                                    else cmp[$"xy"][1] = prvy[$"bound"][3]          // If not first on Y-Axis..
                                    
	                                    // Init x2/y
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + round(cmp[$"w_pct"]*ew)
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + round(cmp[$"h_pct"]*eh)
                                    
	                                    // Set Width/Height
	                                    cmp[$"w"] = cmp[$"xy"][2] - cmp[$"xy"][0]
	                                    cmp[$"h"] = cmp[$"xy"][3] - cmp[$"xy"][1]
                                    
	                                    /* Legacy
	                                    // Init x1
	                                    if(prvx == noone) cmp[$"xy"][0] = e[$"xy"][0] + marx
	                                    else if(prvx != noone and !is_undefined(prvx[$"bound"]))
	                                        cmp[$"xy"][0] = prvx[$"bound"][2]
	                                    else cmp[$"xy"][0] = e[$"xy"][0] + ((e[$"w"]/varrw)*(ix)) + (marx*varrw)
                                    
	                                    cmp[$"xy"][1] = con_tot_h + content_h + mary
	                                    cmp[$"xy"][2] = cmp[$"xy"][0] + cmp[$"w"]
	                                    cmp[$"xy"][3] = cmp[$"xy"][1] + cmp[$"h"] - mary
	                                    used_h = max(used_h,(cmp[$"xy"][3]-cmp[$"xy"][1])+mary)
	                                    */
                                    
	                                    // Bounds
	                                    cmp[$"bound"] = []
	                                    if(prvx == noone) cmp[$"bound"][0] = cmp[$"xy"][0]-marx
	                                    else cmp[$"bound"][0] = cmp[$"xy"][0]
	                                    if(prvy == noone) cmp[$"bound"][1] = cmp[$"xy"][1]-mary
	                                    else cmp[$"bound"][1] = cmp[$"xy"][1]
	                                    cmp[$"bound"][2] = cmp[$"xy"][2]+marx
	                                    cmp[$"bound"][3] = cmp[$"xy"][3]+mary
                                    
	                                    // Tally Used
	                                    used_h = max(used_h,(cmp[$"bound"][3]-cmp[$"bound"][1]))
	                                    used_w += (cmp[$"bound"][2]-cmp[$"bound"][0])
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                        }
                        
	                    #endregion
                    
	                    // ABORT ABORT ABORT ABORT ABORT
	                    if(global.ff.FF.frame.draw_break) return [content_h,i,in_cmp]
	                    // ABORT ABORT ABORT ABORT ABORT
                    
	                    // Subtract width used from remaining (per component)
	                    remw -= used_w
                    
	                } else if(realignx and !realigny and !do_draw) {
                    
	                    if(global.ff.FF.debug_components) trace("Realign x..")
                    
	                    // TODO: ADD LEFT/RIGHT/BOTTOM/TOP ALIGNMENTS
	                    #region Realign Row w/ Tallest on row & reamining width
                        
	                        // X Realign
                            if(_center_pairs and ix==0) FF_layout_label_pairs(varr,iy,x1,x2,marx);
	                        if(!_center_pairs and remw > 0) {
                            
	                            if(hv[0] == fa_middle
	                                or hv[0] == fa_center) {
                                
	                                // Incomplete groups (e.g. three standalone footer buttons)
                                    // must not be paired with their neighbor.
                                    var _row_group=varrw mod column_group_size==0 ? column_group_size : 1;
	                                var addx = space_evenly ? 2*round(remw*ceil((ix+1)/_row_group)/(ceil(varrw/_row_group)+1)) : floor((remw/varrw)*(ix+(ix+1)))
	                                cmp[$"xy"][0] += ceil(addx*0.5)
	                                cmp[$"xy"][2] += floor(addx*0.5)
	                                cmp[$"bound"][0] += ceil(addx*0.5)
	                                cmp[$"bound"][2] += floor(addx*0.5)
                                
	                            }
                            
	                        }
                        
	                        // Y Realign
	                        var adj_h = used_h-(cmp[$"bound"][3]-cmp[$"bound"][1])
	                        if(adj_h > 0) {
                            
	                            if(hv[1] == fa_middle
	                                or hv[1] == fa_center) {
                                
	                                var addy = adj_h*0.5
	                                cmp[$"xy"][1] += ceil(addy)
	                                cmp[$"xy"][3] += floor(addy)
	                                cmp[$"bound"][1] += ceil(addy)
	                                cmp[$"bound"][3] += floor(addy)
                                
	                            }
                            
	                        }
                        
	                    #endregion
                    
	                    if(global.ff.FF.debug_components) trace("Success!")
                    
	                } else if(realigny and !do_draw) {
                    
	                    if(global.ff.FF.debug_components) trace("Realign y..")
                    
	                    #region Distribute Remaining H
                        
	                        if(hv[1] == fa_middle
	                            or hv[1] == fa_center) {
                            
	                            var addy = space_evenly ? round(remh_div*ceil((iy+1)/row_group_size)) : remh_div
                                cmp[$"xy"][1] += addy
                                cmp[$"xy"][3] += addy
                                cmp[$"bound"][1] += addy
                                cmp[$"bound"][3] += addy
                            
	                        }
                            
	                    #endregion
                    
	                    if(global.ff.FF.debug_components) trace("Success!")
                    
	                } else if(do_draw) {
                        FF_theme_apply_node(cmp,FF_theme_component_role(cmp.cmpnt_type));
                        if(i!=noone and e.focus) {
                            var _dim=global.ff.FF.frame.focus==i ? 1 : 0.5;
                            var _editor=e.cmpnt_cfg[$"theme_aligned_fill"]==true;
                            cmp.bga=FF_theme_focus_alpha(cmp,"bgc",_editor ? (is_array(cmp[$"theme_original_bgc"]) ? cmp.theme_original_bgc[0] : 0.9) : e.bga)*_dim;
                            cmp.fga=FF_theme_focus_alpha(cmp,"fgc",_editor ? (is_array(cmp[$"theme_original_fgc"]) ? cmp.theme_original_fgc[0] : 1) : e.fga)*_dim;
                        }
                    
	                    #region Call Drawing Functions
                        
	                        switch(cmp[$"cmpnt_type"]) {
                            
	                            #region Button
                                
	                                case FF_component.btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Button..")
                                    
	                                    var old_font = draw_get_font()
	                                    if(!is_undefined(cmp[$"font"])) draw_set_font(cmp.font)
	                                    if(button_draw(cmp)) in_cmp = true
	                                    draw_set_font(old_font)
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Bind Button
                                
	                                case FF_component.bnd_btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Bind Button..")
                                    
	                                    if(bind_button_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Entry Button
                                
	                                case FF_component.ent_btn: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Entry Button..")
                                    
	                                    if(entry_button_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Slider
                                
	                                case FF_component.sldr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Slider..")
                                    
	                                    if(slider_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Picker
                                
	                                case FF_component.pckr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Picker..")
                                    
	                                    if(picker_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Color Picker
                                
	                                case FF_component.col_pckr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Color Picker..")
                                    
	                                    if(color_picker_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Iterator
                                
	                                case FF_component.iter: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Iterator..")
                                    
	                                    if(iterator_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Toggle
                                
	                                case FF_component.togl: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Toggle..")
                                    
	                                    if(toggle_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Dropdown
                                
	                                case FF_component.drop: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Dropdown..")
                                    
	                                    if(dropdown_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Horizontal Spacer
                                
	                                case FF_component.horiz_spcr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Horizontal Spacer..")
                                    
	                                    if(horiz_space_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Vertical Spacer
                                
	                                case FF_component.vert_spcr: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Vertical Spacer..")
                                    
	                                    if(vert_space_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Input field
                                
	                                case FF_component.inpf: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Input Field..")
                                    
	                                    if(input_field_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Multiline Field
                                
	                                case FF_component.multf: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Multi-Line Field/Area..")
                                    
	                                    if(multi_field_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Label
                                
	                                case FF_component.lbl: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Label..")
                                    
	                                    if(label_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Vertical Bar
                                
	                                case FF_component.vbar: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Vertical Bar..")
                                    
	                                    if(vert_bar_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Preview
                                
	                                case FF_component.preview: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Preview..")
                                    
	                                    if(preview_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Slot Grid
                                
	                                case FF_component.slot_grid: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Slot Grid..")
                                    
	                                    if(slot_grid_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Component List
                                
	                                case FF_component.cmp_list: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Component List..")
                                    
	                                    if(cmp_list_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                            #region Container
                                
	                                case FF_component.contain: {
                                    
	                                    if(global.ff.FF.debug_components) trace("Draw Container..")
                                    
	                                    if(container_draw(cmp))
	                                        in_cmp = true
                                    
	                                    #region Debug Bounds
                                        
	                                        if(global.ff.FF.debug_bounds) {
                                            
	                                            draw_set_alpha(.5)
	                                            draw_set_color(c_red)
	                                            draw_rectangle(cmp[$"bound"][0],cmp[$"bound"][1],cmp[$"bound"][2],cmp[$"bound"][3],false)
                                            
	                                        }
                                        
	                                    #endregion
                                    
	                                    if(global.ff.FF.debug_components) trace("Success!")
                                    
	                                    break
                                    
	                                }
                                
	                            #endregion
                            
	                        }
                        
	                    #endregion
                    
	                }
                
	            #endregion
            
	            #region Trigger different stages & reloop
                
	                // Reset X Loop for realigning w/ Remaining Width and Tallest
	                if(ix == varrw-1 and !realignx and !realigny and !do_draw) {
                    
	                    // Init and break to realignx stage
	                    realignx = true
	                    ix = -1
                
	                }
                
	                // Reset X+Y Loops for Realigning w/ remh or Drawing
	                if(iy == varrh-1 and ix == varrw-1 and !realigny and !do_draw
	                    and remh > 0 and (varrh > 1 or space_evenly) and !e[$"resize"] and !e[$"autosize"]) {
                    
	                    // Init realigny Stage
	                    realigny = true
	                    ix = -1
	                    iy = -1
                    
	                    // Finalize Content_h
	                    content_h += used_h
	                    remh -= used_h
                    
	                    // Init remh_div
	                    remh_div = remh
	                    if(space_evenly) remh_div = max(0,remh)/(ceil(varrh/row_group_size)+1)
                        else if(varrh > 1) remh_div = remh/(varrh)
	                    remh = 0
                    
	                    // Break to realigny stage
	                    break
                    
	                } else if(iy == varrh-1 and ix == varrw-1 and !do_draw) {
                    
	                    // Init and break to draw stage
	                    do_draw = true
	                    ix = -1
	                    iy = -1
                    
	                    break
                    
	                }
                
	            #endregion
            
	        }
        
	        // ABORT ABORT ABORT ABORT ABORT
	        if(global.ff.FF.frame.draw_break) return [content_h,i,in_cmp]
	        // ABORT ABORT ABORT ABORT ABORT
        
	        if(!realigny) {
            
	            content_h += used_h
	            remh -= used_h
            
	        }
        
	    }
    
	#endregion

	return [content_h,i,in_cmp]

}

// Opt-in paired rows: center the visible caption and control as a unit,
// rather than distributing the unused width of right-aligned label slots.
// All rows of the same column count use common caption tracks per column.
function FF_layout_label_pair_row(_row) {
    var _n=array_length(_row);
    if(_n<2 or _n mod 2!=0) return false;
    for(var ix=0;ix<_n;ix+=2) {
        if(!is_struct(_row[ix]) or !is_struct(_row[ix+1])) return false;
        if(_row[ix].cmpnt_type!=FF_component.lbl or _row[ix+1].cmpnt_type==FF_component.lbl) return false;
    }
    return true;
}

function FF_layout_label_pairs(_rows,_iy,_x1,_x2,_marx) {
    var _row=_rows[_iy],_n=array_length(_row),_groups=_n div 2;
    var _cell=max(1,(_x2-_x1)/_groups);
    var _gap=min(max(4,_marx),max(1,_cell*0.05));
    var _pad=min(_gap,max(0,_cell*0.04));
    for(var ix=0;ix<_n;ix+=2) {
        var _label=_row[ix],_control=_row[ix+1],_col=ix div 2;
        var _cw=max(1,_control.xy[2]-_control.xy[0]);
        // Measure captions in the same font used by the native label renderer.
        var _desired=1;
        for(var iy=0;iy<array_length(_rows);iy++) {
            var _other=_rows[iy];
            if(array_length(_other)==_n and FF_layout_label_pair_row(_other))
                _desired=max(_desired,string_width(_other[ix].str)+2);
        }
        var _lw=max(1,min(_desired,_cell-_cw-_gap-2*_pad));
        var _start=round(_x1+(_col+0.5)*_cell-(_lw+_gap+_cw)*0.5);
        var _end=_start+round(_lw);
        var _cx=round(_end+_gap),_dx=_cx-_control.xy[0];
        _label.xy[0]=_start; _label.xy[2]=_end;
        _label.bound[0]=_start; _label.bound[2]=_end;
        _label.w_mx=max(1,_end-_start);
        _label.w=min(_label.w_mx,string_width(_label.str));
        _control.xy[0]+=_dx; _control.xy[2]+=_dx;
        // Keep the interactive bounds local to the actual control, not the
        // obsolete percentage-width slot. Y coordinates remain untouched.
        _control.bound[0]=_control.xy[0]; _control.bound[2]=_control.xy[2];
    }
}

function draw_gui_frames2(_layer = FF_layer.normal) {

	if(global.ff.FF.debug) trace("Begin Draw Frames 2")

	var GFMO_update = false


	for(var i = 0; i < ds_list_size(global.ff.FF.frame.map_list); i++) {
    
	    var e = global.ff.FF.frame.map_list[|i]
	        
	    // Skip Inactive
	    if(!e[$"active"] or FF_frame_layer(e) != _layer) continue
	    global.ff.FF.frame.drawing_frame = e
        FF_theme_apply_frame(e)

	    #region Init CFG Vars
        
	        var ttl = e[$"ttl_cfg"]         // Title
	        var tg = e[$"tg_cfg"]           // Tag Group
	        var con = e[$"con_cfg"]         // Console
	        var out = con[$"out_cfg"]         // Output
	        var npt = con[$"inp_cfg"]        // Input
	        var crt = npt[$"carot_cfg"]     // Carot
	        var cmpn = e[$"cmpnt_cfg"]      // Component
        
	    #endregion
    
	    if(cmpn[$"varr"] != noone and !ttl[$"mbtn"]) {
        
	        // Init Varr Y
	        var varrh = array_height_2d(cmpn[$"varr"])
        
	        for(var iy = 0; iy < varrh; iy++) {
            
	            // Init Varr X
	            var varrw = array_length_2d(cmpn[$"varr"],iy)
            
	            for(var ix = 0; ix < varrw; ix++) {
                
	                // Init CMP
	                var cmp = cmpn[$"varr"][iy][ix]
                    if(is_struct(cmp)) FF_theme_apply_node(cmp,FF_theme_component_role(cmp.cmpnt_type));
	                if(cmp = noone) continue
                
	                switch(cmp[$"cmpnt_type"]) {
                    
	                    #region Dropdown Menu
                        
	                        // This is drawn later because the menu
	                        // will need to overlap components below it.
	                        case FF_component.drop: {
                            
	                            var menu = cmp[$"menu_cfg"]
	                            var cell = cmp[$"cell_cfg"]
	                            var opt = cmp[$"opt_cfg"]
                            
	                            // If dropbox state is active, draw and perform dropbox menu logic
	                            if(cmp[$"state"] and cmp[$"active"] and (FF_modal_top() == noone or FF_modal_top() == e)) {
                                
	                                GFMO_update = true
                                
	                                #region Menu Frame
                                    
	                                    // BG
	                                    draw_set_alpha(e.cmpnt_cfg[$"theme_aligned_fill"]==true ? FF_theme_focus_alpha(cmp,"bgc",cmp.bga) : e.bga)
	                                    if(!array_equals(cmp[$"bgc"],cmp[$"bgc_o"]))
	                                        FF_theme_rect(menu[$"xy"][0],menu[$"xy"][1],menu[$"xy"][2],menu[$"xy"][3],
	                                            cmp[$"bgc_o"][0],cmp[$"bgc_o"][1],cmp[$"bgc_o"][2],cmp[$"bgc_o"][3],false)
	                                    else FF_theme_rect(menu[$"xy"][0],menu[$"xy"][1],menu[$"xy"][2],menu[$"xy"][3],
	                                        cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
                                    
	                                    // FG
	                                    draw_set_alpha(e.cmpnt_cfg[$"theme_aligned_fill"]==true ? FF_theme_focus_alpha(cmp,"fgc",cmp.fga) : e.fga)
	                                    FF_theme_rect(menu[$"xy"][0],menu[$"xy"][1],menu[$"xy"][2],menu[$"xy"][3],
	                                        cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],true)
                                    
	                                #endregion
                                
	                                // Init Menu Stuff
	                                var c_cnt = round(menu[$"h"]/cell[$"h"])
	                                var scrolled = false // To make sure we only scroll one at a time.
                                var strict_press = cmp[$"require_press"] == true
                                if(strict_press and global.ff.FF.MBLP) cmp.option_press=noone
                                
	                                #region Draw Dropdown Menu & Logic
                                    // Keep option foreground corner order stable.
	                                    for(var iz = 0; iz < c_cnt; iz++) {
                                        
	                                        var cy = cell[$"h"]*iz
                                        
	                                        if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > menu[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < menu[$"xy"][2]+global.ff.FF.margin.SM
	                                            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > menu[$"xy"][1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < menu[$"xy"][3]+global.ff.FF.margin.SM) {
                                            
	                                            // Menu Scroll
	                                            if(FF_pointer_input("MWU") and !scrolled) {           // Up
                                                
	                                                opt[$"scrolly"] = clamp(opt[$"scrolly"]-1,0,array_length_1d(opt[$"arr"])-c_cnt)
	                                                scrolled = true
                                                
	                                            } else if(FF_pointer_input("MWD") and !scrolled) {    // Down
                                                
	                                                opt[$"scrolly"] = clamp(opt[$"scrolly"]+1,0,array_length_1d(opt[$"arr"])-c_cnt)
	                                                scrolled = true
                                                
	                                            }
                                            
	                                            if(global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > menu[$"xy"][1]+cy
                                                    and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < menu[$"xy"][1]+(cy+cell[$"h"])) { // In Menu Cell
                                                
	                                                draw_set_alpha(cmp[$"fga"]*(FF_pointer_input("MBL") ? 0.55 : 1))
	                                                FF_theme_rect(menu[$"xy"][0]+global.ff.FF.margin.SM,menu[$"xy"][1]+cy+global.ff.FF.margin.SM,menu[$"xy"][2]-global.ff.FF.margin.SM,
	                                                    menu[$"xy"][1]+(cy+cell[$"h"])-global.ff.FF.margin.SM,cmp[$"fgc"][0],cmp[$"fgc"][1], cmp[$"fgc"][2],cmp[$"fgc"][3],false)
                                                
	                                                if(strict_press and FF_pointer_input("MBLP")) cmp.option_press=opt[$"scrolly"]+iz
                                                if(FF_pointer_input("MBLR") and (!strict_press or cmp.option_press==opt[$"scrolly"]+iz)) {
                                                    opt[$"val"] = opt[$"scrolly"]+iz
	                                                    cmp[$"state"] = false
	                                                    FF_input_focus_frame(e)
	                                                    dropwdown_action(cmp)
                                                        if(global.ff.FF.frame.draw_break) return noone
                                                    
	                                                }
                                                
	                                            }
                                            
	                                        }
                                            
	                                        if(!(global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > menu[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < menu[$"xy"][2]+global.ff.FF.margin.SM
	                                            and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > menu[$"xy"][1]+cy and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < menu[$"xy"][1]+(cy+cell[$"h"]))) { // In Menu Cell
                                            
	                                            draw_set_alpha(cmp[$"fga"]*.75)
	                                            FF_theme_rect(menu[$"xy"][0]+global.ff.FF.margin.SM,menu[$"xy"][1]+cy+global.ff.FF.margin.SM,menu[$"xy"][2]-global.ff.FF.margin.SM,
	                                                menu[$"xy"][1]+(cy+cell[$"h"])-global.ff.FF.margin.SM,cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],false)
                                            
	                                        }
                                        
	                                        var txt = opt[$"arr"][opt[$"scrolly"]+iz].str
	                                        var txtx = menu[$"xy"][0]+((menu[$"xy"][2]-menu[$"xy"][0])/2)
	                                        var txty = menu[$"xy"][1]+cy+(cell[$"h"]/2)
	                                        draw_set_halign(fa_middle)
	                                        draw_set_valign(fa_center)
	                                        if(cmp[$"fit_text"] == true) {
                                            var scl=min(1,max(1,menu.w-2*global.ff.FF.margin.SM)/max(1,string_width(txt)),max(1,cell.h-2*global.ff.FF.margin.SM)/max(1,string_height(txt)))
                                            FF_theme_text_transformed(txtx,txty,txt,scl,scl,0,cmp.bgc[0],cmp.bgc[1],cmp.bgc[2],cmp.bgc[3],cmp.fga)
                                        } else FF_theme_text_ext(txtx,txty,txt,global.ff.FF.margin.STR_H,menu[$"w"],cmp[$"bgc"][0],
	                                            cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],cmp[$"fga"])
                                        
	                                    }
                                    
	                                    if(strict_press and global.ff.FF.MBLR) cmp.option_press=noone
                                    // Un-invert FGC, we're done drawing buttons.
	                                    if(!array_equals(cmp[$"fgc"],cmp[$"fgc_o"]))
	                                        cmp[$"fgc"] = array_dupe(cmp[$"fgc"],cmp[$"fgc_o"])
                                    
	                                #endregion
                                
	                            }
                            
	                            break
                            
	                        }
                        
	                    #endregion
                    
	                    #region Vert Bar (ToolTip)
                        
	                        case FF_component.vbar: {
                            
	                            // Draw Tool Tip if Inside Bar
	                            if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp[$"xy"][2]+global.ff.FF.margin.SM
	                                and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp[$"xy"][1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp[$"xy"][3]+global.ff.FF.margin.SM
	                                and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
                                    
	                                    draw_tool_tip(e,cmp[$"str_arr"])
                                    
	                            }
                            
	                            break
                            
	                        }
                        
	                    #endregion
                    
	                    #region Slot Grid (Scroll Bar)
                        
	                        case FF_component.slot_grid: {
                            
	                            #region Interaction/Hilight Logic
                                
	                                // Init
	                                var mar = 4
	                                var cols = ds_grid_width(cmp[$"grid"])
	                                var rows = ds_grid_height(cmp[$"grid"])
	                                var sw = cmp[$"w"]/cols
	                                var sh = cmp[$"h"]/rows
	                                if(cmp[$"scl_w"]) sh = sw
	                                if(cmp[$"scl_h"]) sw = sh
	                                var h_cnt = round(cmp[$"h"]/sh)
                                
	                                if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp[$"xy"][2]+global.ff.FF.margin.SM
	                                    and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp[$"xy"][1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp[$"xy"][3]+global.ff.FF.margin.SM
	                                    and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
                                    
	                                    if(cmp[$"scroll"]) {
                                        
	                                        #region Draw Scroll Bar
                                            
	                                            // Init
	                                            var sb_w = global.ff.FF.margin.BG
	                                            var sb_h = ceil(cmp[$"h"]*(h_cnt/rows))
	                                            var sbbg_xy = []
	                                            sbbg_xy[0] = cmp[$"xy"][2]
	                                            sbbg_xy[1] = cmp[$"xy"][1]
	                                            sbbg_xy[2] = sbbg_xy[0] + sb_w
	                                            sbbg_xy[3] = cmp[$"xy"][3]
	                                            var per = ceil((cmp[$"h"]-sb_h)/rows+1)
	                                            if(is_nan(per)) break   // If nothing to scroll, don'true draw scroll bar at all
	                                            var sbfg_xy = []
	                                            sbfg_xy[0] = cmp[$"xy"][2]
	                                            sbfg_xy[1] = cmp[$"xy"][1]+(per*abs(cmp[$"scrolly"]))
	                                            sbfg_xy[2] = sbfg_xy[0] + sb_w
	                                            sbfg_xy[3] = (sbfg_xy[1]) + sb_h
                                            
	                                            // Adjust for ending margins for sbfg
	                                            // (Incase scrollbar doesn'true reach or goes past the bg)
	                                            var adj = sbbg_xy[3]-sbfg_xy[3]
	                                            if(adj < per) sbfg_xy[3] += adj
                                            
	                                            // BG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbbg_xy[0],sbbg_xy[1],sbbg_xy[2],sbbg_xy[3],
	                                                cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
                                            
	                                            // Bar BG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbfg_xy[0],sbfg_xy[1],sbfg_xy[2],sbfg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],false)
                                            
	                                            // Bar FG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbfg_xy[0],sbfg_xy[1],sbfg_xy[2],sbfg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],true)
                                            
	                                            // FG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbbg_xy[0],sbbg_xy[1],sbbg_xy[2],sbbg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],true)
                                            
	                                        #endregion
                                        
	                                    }
                                    
	                                }
                                
	                            #endregion
                            
	                            break
                                
	                        }
                        
	                    #endregion
                    
	                    #region Component List (Scroll Bar)
                        
	                        case FF_component.cmp_list: {
                            
	                            #region Interaction/Hilight Logic
                                
	                                // Init
	                                var l_sz = ds_list_size(cmp[$"cmp_list"])
	                                if(FF_component_pointer_here(cmp) and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] > cmp[$"xy"][0]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_x-global.ff.FF.surface_xy[0] < cmp[$"xy"][2]+global.ff.FF.margin.SM
	                                    and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] > cmp[$"xy"][1]-global.ff.FF.margin.SM and global.ff.FF.mouse_gui_y-global.ff.FF.surface_xy[1] < cmp[$"xy"][3]+global.ff.FF.margin.SM
	                                    and cmp[$"active"] and !global.ff.FF.frame.menu_override and !cmp[$"override"]) {
                                    
	                                    if(cmp[$"scroll"]) {
                                        
	                                        #region Draw Scroll Bar
                                            
	                                            // Init
	                                            var h = cmp[$"xy"][3] - cmp[$"xy"][1]
	                                            var sb_w = global.ff.FF.margin.BG
	                                            var sb_h = round(h/l_sz)
	                                            var per = pct(cmp[$"scrolly"],cmp[$"scrolly_mn"],cmp[$"scrolly_mx"])
	                                            if(is_nan(per)) break   // If nothing to scroll, don'true draw scroll bar at all
                                            
	                                            // Scrollbar BG/FG XYs
	                                            var sbbg_xy = []
	                                            sbbg_xy[0] = cmp[$"xy"][2]
	                                            sbbg_xy[1] = cmp[$"xy"][1]
	                                            sbbg_xy[2] = sbbg_xy[0] + sb_w
	                                            sbbg_xy[3] = cmp[$"xy"][3]
	                                            var sbfg_xy = []
	                                            sbfg_xy[0] = cmp[$"xy"][2]
	                                            sbfg_xy[1] = (cmp[$"xy"][3]-(per*(h-sb_h)))-sb_h
	                                            sbfg_xy[2] = sbfg_xy[0] + sb_w
	                                            sbfg_xy[3] = (sbfg_xy[1]) + sb_h
                                            
	                                            // Adjust for ending margins for sbfg
	                                            // (Incase scrollbar doesn'true reach or goes past the bg)
	                                            var adj = sbbg_xy[3]-sbfg_xy[3]
	                                            if(adj < per) sbfg_xy[3] += adj
                                            
	                                            // Draw
	                                            // BG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbbg_xy[0],sbbg_xy[1],sbbg_xy[2],sbbg_xy[3],
	                                                cmp[$"bgc"][0],cmp[$"bgc"][1],cmp[$"bgc"][2],cmp[$"bgc"][3],false)
                                            
	                                            // Bar BG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbfg_xy[0],sbfg_xy[1],sbfg_xy[2],sbfg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],false)
                                            
	                                            // Bar FG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbfg_xy[0],sbfg_xy[1],sbfg_xy[2],sbfg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],true)
                                            
	                                            // FG
	                                            draw_set_alpha(1)
	                                            FF_theme_rect(sbbg_xy[0],sbbg_xy[1],sbbg_xy[2],sbbg_xy[3],
	                                                cmp[$"fgc"][0],cmp[$"fgc"][1],cmp[$"fgc"][2],cmp[$"fgc"][3],true)
                                            
	                                        #endregion
                                        
	                                    }
                                    
	                                }
                                
	                            #endregion
                            
	                            break
                                
	                        }
                        
	                    #endregion
                    
	                }
                
	            }
            
	        }
        
	    }

	}

	global.ff.FF.frame.overlay_open = global.ff.FF.frame.overlay_open or GFMO_update

	if(global.ff.FF.debug) trace("End Draw Frames 2")

}

function draw_tool_tip(e, str_arr) {
	
	// Params
    var _palette=FF_theme_surface_palette(e);
	
	// Init ToolTip Text
	var txt = string_complex_multiline(str_arr)
	var txtm = global.ff.FF.margin.MD           // Text Margin
	var txto = global.ff.FF.margin.MD*1.5       // Text Offset
	var txtx = global.ff.FF.mouse_gui_x + txtm
	var txty = global.ff.FF.mouse_gui_y + txtm
	var txtw = global.ff.FF.margin.RW4
	var txtwe = string_width_ext(txt,global.ff.FF.margin.STR_H,txtw)          // Text Width Ext
	var txthe = string_height_ext(txt,global.ff.FF.margin.STR_H,txtw)         // Text Height Ext
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	
	// ToolTip BG
	draw_set_alpha(_palette.bga)
	FF_theme_rect(global.ff.FF.mouse_gui_x+txto,global.ff.FF.mouse_gui_y+txto,txtx+txtwe+txtm+txto,txty+txthe+txtm+txto,
	    _palette.bgc[0],_palette.bgc[1],_palette.bgc[2],_palette.bgc[3],false)
	
	// ToolTip FG
	draw_set_alpha(_palette.fga)
	FF_theme_rect(global.ff.FF.mouse_gui_x+txto,global.ff.FF.mouse_gui_y+txto,txtx+txtwe+txtm+txto,txty+txthe+txtm+txto,
	    _palette.fgc[0],_palette.fgc[1],_palette.fgc[2],_palette.fgc[3],true)
	
	// Draw ToolTip Text
	var a = 1
    var _ink=FF_theme_surface_text(_palette.bgc,_palette.fgc)
	FF_theme_text_ext(txtx+txto,txty+txto,txt,global.ff.FF.margin.STR_H,txtw,
	    _ink[0],_ink[1],_ink[2],_ink[3],a)
	
	return noone
	
}
