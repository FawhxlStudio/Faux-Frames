/// @description Initialize Faux-Frames runtime ownership

// Initialize the reusable UI state independently of any host game.
global.ff = id

#region Keys

    #macro FFk global.FF_keys
    FFk = {
            
        none: "none",
        xx: "xx",                 // X/Y
        yy: "yy",
        xy: "xy",
        grid: "grid",
        rowi: "rowi",
        rows: "rows",
        columni: "columni",
        columns: "columns",
        w: "w",                  // W/H
        w_pct: "w_pct",
        w_mult: "w_mult",
        w_mn: "w_mn",
        w_mx: "w_mx",
        wo: "wo",
        h: "h",
        h_pct: "h_pct",
        h_mult: "h_mult",
        h_mn: "h_mn",
        h_mx: "h_mx",
        ho: "ho",
        sz: "sz",                 // Size
        rsz: "rsz",                // Radius Size
        line_w: "line_w",
        offx: "offx",               // Offset
        offy: "offy",
        val: "val",                // Value
        val_arr: "val_arr",
        val_mn: "val_mn",
        val_mx: "val_mx",
        val_map: "val_map",
        free: "free",
        used: "used",
        total: "total",
        bg: "bg",                 // BG/FG Colors and Alphas
        fg: "fg",
        bga: "bga",
        fga: "fga",
        bgc: "bgc",                // Colors in this are arrays of 4 since we use draw_color
        fgc: "fgc",
        bgc_o: "bgc_o",                // Colors in this are arrays of 4 since we use draw_color
        fgc_o: "fgc_o",
        str: "str",                // String
        str_arr: "str_arr",
        sym: "sym",                // Symbol
        desc: "desc",               // Description
        hvalign: "hvalign",            // Horiz/Vertial fa align array
        num_dec: "num_dec",            // Number's Decimal Place
        marginx: "marginx",            // Margin/Spacing
        marginy: "marginy",
        sep: "sep",
        uid: "uid",                // General Keys
        hide_uid: "hide_uid",
        active: "active",
        action: "action",
        state: "state",
        limit: "limit",
        time: "time",
        mode: "mode",
        type: "type",
        fill: "fill",
        arr: "arr",
        arri: "arri",
        varr: "varr",               // Variable Array (n-dim/multi dim)
        scrollx: "scrollx",
        scrollx_mn: "scrollx_mn",
        scrollx_mx: "scrollx_mx",
        scrolly: "scrolly",
        scrolly_mn: "scrolly_mn",
        scrolly_mx: "scrolly_mx",
        scroll: "scroll",             // Frame Control Keys (T/F)
        drag: "drag",
        drag_override: "drag_override",      // Button Override (Incase a button is clicked on and we dont want to drag frame)
        autodrag: "autodrag",
        init_autodrag: "init_autodrag",
        focus: "focus",
        focus_lock: "focus_lock",         // If Frame is Active Focus is locked on it, whether or not it needs focus
        resize: "resize",
        resize_w: "resize_w",
        resize_h: "resize_h",
        autosize: "autosize",
        title: "title",              // Title Bar
        ttl_cfg: "ttl_cfg",
        xbtn: "xbtn",
        pbtn: "pbtn",
        mbtn: "mbtn",
        tab_group: "tab_group",          // Tab Group Keys
        tg_cfg: "tg_cfg",
        output: "output",             // Output Keys
        out_cfg: "out_cfg",
        input: "input",              // Input Keys
        inp_cfg: "inp_cfg",
        carot_cfg: "carot_cfg",
        con_cfg: "con_cfg",            // Console Keys
        cmpnt_cfg: "cmpnt_cfg",          // Component Keys
        cmpnt_type: "cmpnt_type",
        opt_cfg: "opt_cfg",            // Option Keys
        cell_cfg: "cell_cfg",           // Cell/Menu Keys (i.e. Dropdown Menu)
        menu_cfg: "menu_cfg",
        spacer_cfg: "spacer_cfg",         // Spacer Keys
        bound: "bound",
        override: "override",
        fname: "fname",            // Char Keys
        lname: "lname",
        gender: "gender",
        col_hair: "col_hair",
        col_eye: "col_eye",
        col_skin: "col_skin",
        col_und: "col_und",
        att_cfg: "att_cfg",
        end_cfg: "end_cfg",
        str_cfg: "str_cfg",
        dex_cfg: "dex_cfg",
        int_cfg: "int_cfg",
        cha_cfg: "cha_cfg",
        fat_cfg: "fat_cfg",
        stat_cfg: "stat_cfg",
        hea_cfg: "hea_cfg",
        man_cfg: "man_cfg",
        sta_cfg: "sta_cfg",
        hun_cfg: "hun_cfg",
        thi_cfg: "thi_cfg",
        sle_cfg: "sle_cfg",
        spe_cfg: "spe_cfg",
        rate: "rate",
        rate_type: "rate_type",
        mod_varr: "mod_varr",
        pct: "pct",
        need_pct: "need_pct",
        condition_pct: "condition_pct",
        ref: "ref",
        scl_w: "scl_w",
        scl_h: "scl_h",
        scl: "scl",
        grid_nums: "grid_nums",
        owner: "owner",
        parent: "parent",
        cmp_list: "cmp_list",
        cmp_list_toAdd: "cmp_list_toAdd",
        surf_id: "surf_id",
        surf_wh: "surf_wh",
        surf_xy: "surf_xy",
        cmp_w: "cmp_w",
        cmp_h: "cmp_h",
        force_bounds: "force_bounds",
        content_ho: "content_ho",
        color: "color",
        load: "load",
        map_xy: "map_xy",
        del_btn: "del_btn",
        i: "i",
        read: "read",
        write: "write",
        select_rng: "select_rng",
        selected: "selected",
        list_2d: "list_2d",
        overwrite: "overwrite",
        carot_end: "carot_end"
            
    }

#endregion

#region Library identifiers

    enum FF_size_mode {
        legacy,
        fixed,
        relative,
        fill
    }

    enum FF_layer {
        background,
        hud,
        normal,
        overlay,
        modal
    }

    enum FF_content {
            
        none,
        con,
        cmpnt
            
    }

    enum FF_component {
            
        none,                 // None
        btn,                // Button
        sldr,               // Slider
        pckr,               // Picker
        col_pckr,           // Color Picker
        iter,               // Iterator
        togl,               // Toggle
        drop,               // Dropdown
        inpf,               // Input Field
        multf,              // Multi Field
        lbl,                // Label
        bnd_btn,            // Bind Button
        vbar,               // Vertical Bar
        hbar,               // Horizontal Bar
        preview,            // Preview "Mirror"
        slot_grid,          // Slot Grid
        cmp_list,           // Component List
        contain,            // Container
        ent_btn,            // Entry Button
        horiz_spcr,         // Horizonal Spacer
        vert_spcr
        // Vertical Spacer
            
    }

    enum FF_spacer {
            
        none,
        bar_fill,       // Filled Bar Spacer
        bar_line,       // Unfilled Bar Spacer
        line,           // Line Spacer (Text Optional)
        str_cmplx,      // Custom Complex String Spacer (Updates)
        str
        // Custom String Spacer
            
    }

    enum FF_input {
            
        none,
        alpha,
        num,
        posnum,
        negnum,
        alphanum
            
    }

#endregion

#region Runtime

    FF = {

        #region Init core/defaults
                
            // Text
            line_break: "\n",
                
            // Debug
            debug: false,
            debug_frames: false,
            debug_components: false,
            debug_bounds: false,
            debug_text_input: false,
            debug_text_input_all: false,
            debug_slot_grid_types: false,
                
            // Runtime
            runtime_width: max(1,room_width),
            runtime_height: max(1,room_height),
            runtime_width_next: max(1,room_width),
            runtime_height_next: max(1,room_height),
            runtime_anti_alias: 0,
            runtime_vertical_sync: false,

            runtime_background_alpha: 1,
            runtime_background_color: c_black,
            runtime_foreground_alpha: 1,
            runtime_foreground_color: c_white,
            runtime_frame: 0,
            runtime_frame_delay: 0,
            runtime_second: 0,
            runtime_second_delay: 0,
            runtime_minute: 0,
            runtime_minute_delay: 0,
            runtime_hour: 0,
            runtime_hour_delay: 0,
                
            // Mouse
            mouse_gui_x: device_mouse_x_to_gui(0),
            mouse_gui_y: device_mouse_y_to_gui(0),
            mouse_x_old: device_mouse_x_to_gui(0),
            mouse_y_old: device_mouse_y_to_gui(0),
            mouse_x_delta: 0,
            mouse_y_delta: 0,
            // Buttons/Wheel (COMPRESSED) (NEEDS TO BE UPDATED IN BEGIN STEP)
            // MB Left
            MBL: mouse_check_button(mb_left),
            MBLP: mouse_check_button_pressed(mb_left),
            MBLR: mouse_check_button_released(mb_left),
            // MB Middle
            MBM: mouse_check_button(mb_middle),
            MBMP: mouse_check_button_pressed(mb_middle),
            MBMR: mouse_check_button_released(mb_middle),
            // MB Right
            MBR: mouse_check_button(mb_right),
            MBRP: mouse_check_button_pressed(mb_right),
            MBRR: mouse_check_button_released(mb_right),
            // Wheel
            MWU: mouse_wheel_up(),
            MWD: mouse_wheel_down(),
            // Mouse Drag
            mouse_drag_list: noone,
            mouse_drag_destination: noone,
            mouse_drag_source: noone,
                
            // Keyboard
            caps_lock: false,
            // Key Hold Iteration
            key_held: vk_nokey,
            key_held_i: noone,
            // Key Checks
            key_shift: keyboard_check(vk_shift),
            key_control: keyboard_check(vk_control),
            key_enter_p: keyboard_check_pressed(vk_enter),
            key_enter_r: keyboard_check(vk_enter),
            key_back: keyboard_check_pressed(vk_backspace),
            key_back_p: keyboard_check(vk_backspace),
            key_up: keyboard_check(vk_up),
            key_down: keyboard_check(vk_down),
            key_left: keyboard_check(vk_left),
            key_right: keyboard_check(vk_right),
            key_arrow_p: (keyboard_check_pressed(vk_up) or keyboard_check_pressed(vk_down) or keyboard_check_pressed(vk_left) or keyboard_check_pressed(vk_right)),
            key_insert_p: keyboard_check_pressed(vk_insert),
                
            // Surface
            surface_map: {},
            owned_lists: {},
            owned_grids: {},
            scroll_spd: 0,
            action_handlers: {},
            stack_pickup_multiplier: 3.0,
            on_begin_step: noone,
            on_begin_draw: noone,
            on_draw_gui_before: noone,
            surface_xy: [0,0],
                
        #endregion

        #region Defaults

            margin: {
                    
                // Basic
                SM:5,  // Small
                MD:10, // Medium
                BG:20, // Big
                LG:40, // Large
                HG:60, // Huge
                    
                // Window
                RW2:0,   // Runtime Width / 2
                RW4:0,   // Runtime Width / 4
                RW8:0,   // Runtime Width / 8
                RW16:0,  // Runtime Width / 16
                RH2:0,   // Runtime Height / 2
                RH4:0,   // Runtime Height / 4
                RH8:0,   // Runtime Height / 8
                RH16:0,  // Runtime Height / 16
                    
                // Text
                STR_H:string_height("|"),
                STR_W:string_width("_")
                    
            },

            color: {
                    
                #region White/Black
                        
                    black: { 
                            
                        str:"Black",
                        rgb:make_color_rgb(0,0,0)
                            
                    },
                        
                    white: {
                            
                        str:"White",
                        rgb:make_color_rgb(255,255,255)
                            
                    },
                        
                #endregion
                    
                #region Gray Scale
                        
                    gray: {
                            
                        darkest: {
                                
                            str:"Darkest Gray",
                            rgb:make_color_rgb(32,32,32)
                                
                        },
                            
                        darker: {
                                
                            str:"Darker Gray",
                            rgb:make_color_rgb(64,64,64)
                                
                        },
                            
                        dark: {
                                
                            str:"Dark Gray",
                            rgb:make_color_rgb(96,96,96)
                                
                        },
                            
                        str:"Gray",
                        rgb:make_color_rgb(128,128,128),
                            
                        light: {
                                
                            str:"Light Gray",
                            rgb:make_color_rgb(160,160,160)
                                
                        },
                            
                        lighter: {
                                
                            str:"Lighter Gray",
                            rgb:make_color_rgb(192,192,192)
                                
                        },
                            
                        lightest: {
                                
                            str:"Lightest Gray",
                            rgb:make_color_rgb(224,224,224)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Red Scale
                        
                    red: {
                            
                        dark: {
                                
                            str:"Dark Red",
                            rgb:make_color_rgb(160,0,0)
                                
                        },
                            
                        str:"Red",
                        rgb:make_color_rgb(210,0,0),
                            
                        light: {
                                
                            str:"Light Red",
                            rgb:make_color_rgb(255,128,128)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Red",
                            rgb:make_color_rgb(255,0,0)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Green Scale
                        
                    green: {
                            
                        forest: {
                                
                            str:"Forest Green",
                            rgb:make_color_rgb(0,64,0)
                                
                        },
                            
                        dark: {
                                
                            str:"Dark Green",
                            rgb:make_color_rgb(0,128,0)
                                
                        },
                            
                        str:"Green",
                        rgb:make_color_rgb(0,210,0),
                            
                        light: {
                                
                            str:"Light Green",
                            rgb:make_color_rgb(128,255,128)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Green",
                            rgb:make_color_rgb(0,255,0)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Blue Scale
                        
                    blue: {
                            
                        dark: {
                                
                            str:"Dark Blue",
                            rgb:make_color_rgb(0,0,128)
                                
                        },
                            
                        str:"Blue",
                        rgb:make_color_rgb(0,0,192),
                            
                        light: {
                                
                            str:"Light Blue",
                            rgb:make_color_rgb(128,128,255)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Blue",
                            rgb:make_color_rgb(0,0,255)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Yellow Scale
                        
                    yellow: {
                            
                        dark: {
                                
                            str:"Dark Yellow",
                            rgb:make_color_rgb(210,210,0)
                                
                        },
                            
                        str:"Yellow",
                        rgb:make_color_rgb(255,255,64),
                            
                        light: {
                                
                            str:"Light Yellow",
                            rgb:make_color_rgb(255,255,128)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Yellow",
                            rgb:make_color_rgb(255,255,0)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Purple Scale
                        
                    purple: {
                            
                        dark: {
                                
                            str:"Dark Purple",
                            rgb:make_color_rgb(128,0,128)
                                
                        },
                            
                        str:"Purple",
                        rgb:make_color_rgb(210,0,210),
                            
                        light: {
                                
                            str:"Light Purple",
                            rgb:make_color_rgb(255,128,255)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Purple",
                            rgb:make_color_rgb(255,0,255)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Cyan Scale
                        
                    cyan: {
                            
                        dark: {
                                
                            str:"Dark Cyan",
                            rgb:make_color_rgb(0,128,128)
                                
                        },
                            
                        str:"Cyan",
                        rgb:make_color_rgb(0,210,210),
                            
                        light: {
                                
                            str:"Light Cyan",
                            rgb:make_color_rgb(128,255,255)
                                
                        },
                            
                        neon: {
                                
                            str:"Neon Cyan",
                            rgb:make_color_rgb(0,255,255)
                                
                        }
                            
                    },
                        
                #endregion
                    
                #region Other Colors
                        
                    orange:  { 
                            
                        str:"Orange",
                        rgb:make_color_rgb(255,128,0)
                            
                    },
                        
                    ginger: {
                            
                        str:"Ginger",
                        rgb:make_color_rgb(210,88,12)
                            
                    },
                        
                    brown:  { 
                            
                        str:"Brown",
                        rgb:make_color_rgb(124,64,38)
                            
                    },
                        
                    pink:  { 
                            
                        str:"Pink",
                        rgb:make_color_rgb(255,160,212)
                            
                    },
                        
                    gold:  { 
                            
                        str:"Gold",
                        rgb:make_color_rgb(255,200,64)
                            
                    },
                        
                    silver:  { 
                            
                        str:"Silver",
                        rgb:make_color_rgb(196,202,206)
                            
                    },
                        
                    bronze:  { 
                            
                        str:"Bronze",
                        rgb:make_color_rgb(176,141,87)
                            
                    },
                        
                    copper_rust:  { 
                            
                        str:"Copper Rust",
                        rgb:make_color_rgb(95,206,162)
                            
                    },
                        
                    pale_skin: {
                            
                        str:"Pale Skin",
                        rgb:make_color_rgb(255,232,208)
                            
                    },
                        
                    light_skin: {
                            
                        str:"Light Skin",
                        rgb:make_color_rgb(255,212,182)
                            
                    },
                        
                    tan_skin: {
                            
                        str:"Tan Skin",
                        rgb:make_color_rgb(228,176,136)
                            
                    },
                        
                    dark_skin: {
                            
                        str:"Dark Skin",
                        rgb:make_color_rgb(168,120,86)
                            
                    },
                        
                    darker_skin: {
                            
                        str:"Darker Skin",
                        rgb:make_color_rgb(92,64,38)
                            
                    }
                        
                #endregion
                    
            },

        #endregion

        #region Frame Inits
                
            frame: {
                    
                map_list: ds_list_create(), // Back-to-front draw order
                by_uid: {},
                dispose_queue: [],
                pointer_owner: noone,
                pointer_capture: noone,
                pointer_captured: false,
                pointer_capture_ui: false,
                pointer_component: noone,
                pointer_blocked: false,
                drawing_frame: noone,
                modal_owner: noone,
                modal_base_focus: noone,
                overlay_open: false,
                layout_pass: 0,
                focus: noone,
                tab_array_map: {}, // Legacy UID array view
                tab_groups: {},
                tab_pending: noone,
                next_frame_serial: 0,
                menu_override: false,
                component_focus: noone,
                draw_break: true,
                hold_list: [],
                ingame_override: false
                    
            }
                
        #endregion

    }

    #region Initial GUI dimensions

        // Layout bounds are the actual GUI coordinate space, not an arbitrary
        // resolution or the physical size of a possibly scaled window.
        var gui_w = display_get_gui_width()
        var gui_h = display_get_gui_height()
        if(gui_w > 0 and gui_h > 0) {
            FF.runtime_width = gui_w
            FF.runtime_height = gui_h
        }
        FF.runtime_width_next = FF.runtime_width
        FF.runtime_height_next = FF.runtime_height

        // Window
        FF.scroll_spd = FF.margin.STR_H
        FF.margin.RW2 = round(FF.runtime_width/2)
        FF.margin.RW4 = round(FF.runtime_width/4)
        FF.margin.RW8 = round(FF.runtime_width/8)
        FF.margin.RW16 = round(FF.runtime_width/16)
        FF.margin.RH2 = round(FF.runtime_height/2)
        FF.margin.RH4 = round(FF.runtime_height/4)
        FF.margin.RH8 = round(FF.runtime_height/8)
        FF.margin.RH16 = round(FF.runtime_height/16)

    #endregion

#endregion

// Load the portable, application-local theme before creating host frames.
FF_theme_init();
