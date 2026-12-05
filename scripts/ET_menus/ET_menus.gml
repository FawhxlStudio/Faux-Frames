function init_map() {
	
	return noone
	
}

/*
 *
 *  Licensing:
 *
 *      M.FF. - Faux Frames v0.90; Third-party modular GUI system for GMS2
 *      Copyright (C) 2022 Fawhxldawg
 *      
 *      This program is free software: you can redistribute it and/or modify
 *      it under the terms of the GNU General Public License as published
 *      by the Free Software Foundation, either version 3 of the License, or
 *      (at your option) any later version.
 *      
 *      This program is distributed in the hope that it will be useful,
 *      but WITHOUT ANY WARRANTY; without even the implied warranty of
 *      MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *      GNU General Public License for more details.
 *      
 *      You should have received a copy of the GNU General Public License
 *      along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 */

function FF_init_frames() {
    
	#region Menus Init
        
        #region Main Menu
            
            // Make Frame; Static
            var gfi = gui_frame_create(M.FF.runtime_width*.34,M.FF.runtime_height*.5,M.ET.UID.main_menu)
            
            // Shorten Accessors
            var frame = M.FF.frame.map_list[|gfi]
            var cmp_cfg = frame[$"cmpnt_cfg"]
            
            // Config Frame
            frame[$"bg"] = true
            frame[$"fg"] = true
            frame[$"mode"] = FF_content.cmpnt
            frame[$"autodrag"] = true
            frame[$"autosize"] = true
            frame[$"hvalign"][0] = fa_left
            frame[$"hvalign"][1] = fa_bottom
            
            #region Config Components
                
                // Init
                cmp_cfg[$"marginx"] = M.FF.margin.BG
                cmp_cfg[$"marginy"] = M.FF.margin.BG
                cmp_cfg[$"varr"] = [[],[],[],[],[],[],[]] // Have no clue why I have to do this here now, GMEdit issue.
                
                #region Init H PCTs
                    
                    // Init
                    // Margin Height & PCT
                    var mar_h = (array_height_2d(cmp_cfg[$"varr"])+1)*cmp_cfg[$"marginy"] // Total Height of Margins
                    var mar_h_pct = mar_h/frame[$"h"]                                   // Percent of Height Margins Use
                    
                    // Init Remaining Height PCT
                    var varr_h = array_height_2d(cmp_cfg[$"varr"])     // No. of Rows
                    var rem_h_pct = 1-mar_h_pct                     // Remaining H PCT
                    
                    // Component Height PCTs
                    // Comp Counts
                    var spcr_cnt = 2                                        // No. of Spacer Components
                    var btn_cnt = 5                                         // No. of Button Components
                    var spcr_h_pct = rem_h_pct*0.05                         // Ea. Spacer Gets 5% Remaining H
                    rem_h_pct -= spcr_h_pct*spcr_cnt                        // Remove H Used by Spacers from Remaining
                    var btn_h_pct = rem_h_pct/btn_cnt                       // Divide remaining height for buttons
                    
                #endregion
                
                // Header 1
                cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                var cmp = cmp_cfg[$"varr"][0][0]
                cmp[$"w_pct"] = 1
                cmp[$"h_pct"] = spcr_h_pct
                cmp[$"str"] = M.ET.main.game.name + " " + M.ET.main.game.ver
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                
                // Header 2
                cmp_cfg[$"varr"][1][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                cmp = cmp_cfg[$"varr"][1][0]
                cmp[$"w_pct"] = 1
                cmp[$"h_pct"] = spcr_h_pct
                cmp[$"str"] = "Main Menu"
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                
                // Menu buttons
                cmp_cfg[$"varr"][2][0] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"New Game",FF_action.new_game,true)
                cmp = cmp_cfg[$"varr"][2][0]
                cmp[$"w_pct"] = .5
                cmp[$"h_pct"] = btn_h_pct
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                cmp_cfg[$"varr"][3][0] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Save",FF_action.save,false)
                cmp = cmp_cfg[$"varr"][3][0]
                cmp[$"w_pct"] = .5
                cmp[$"h_pct"] = btn_h_pct
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                cmp_cfg[$"varr"][4][0] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Load",FF_action.load,false)
                cmp = cmp_cfg[$"varr"][4][0]
                cmp[$"w_pct"] = .5
                cmp[$"h_pct"] = btn_h_pct
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                cmp_cfg[$"varr"][5][0] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Settings",FF_action.settings,true)
                cmp_cfg[$"varr"][5][0].theme_recovery=true
                cmp = cmp_cfg[$"varr"][5][0]
                cmp[$"w_pct"] = .5
                cmp[$"h_pct"] = btn_h_pct
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                cmp_cfg[$"varr"][6][0] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Exit",FF_action.ex,true)
                cmp = cmp_cfg[$"varr"][6][0]
                cmp[$"w_pct"] = .5
                cmp[$"h_pct"] = btn_h_pct
                cmp[$"hvalign"][0] = fa_middle
                cmp[$"hvalign"][1] = fa_center
                
            #endregion
            
            // Menu Starts Active
            frame[$"active"] = true
            
        #endregion
        
        #region Settings Menu
            
            #region Video Tab
                
                // Make Frame; Tabbed; Dynamic; First
                var gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_video)
                
                // Shorten Accessors
                var frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                var cmp_cfg = frame[$"cmpnt_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.cmpnt
                frame[$"drag"] = true
                frame[$"title"] = true
                frame[$"autosize"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                
                #region Config Components
                    
                    // Init
                    cmp_cfg[$"varr"] = [[],[],[],[],[],[]]
                    cmp_cfg[$"hvalign"] = [fa_middle,fa_center]
                    
                    // Display/Resolution Header
                    cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][0][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_middle
                    cmp[$"str"] = "Display Mode & Resolution"
                    
                    // Display Picker; Resolution Dropdown
                    cmp_cfg[$"varr"][1][0] = picker_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],display_mode_arr(),noone,true)
                    cmp = cmp_cfg[$"varr"][1][0]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][1][1] = dropdown_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],resolution_arr(),FF_action.rwh,true)
                    cmp = cmp_cfg[$"varr"][1][1]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp[$"opt_cfg"][$"val"] = 1     // Set to default resolution 1024x768
                    
                    // Custom Resolution Fields
                    cmp_cfg[$"varr"][2][0] = input_field_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Window Width:",FF_input.posnum,FF_action.set_rw,false)
                    cmp = cmp_cfg[$"varr"][2][0]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    var npt = cmp_cfg[$"varr"][2][0][$"inp_cfg"]
                    npt[$"limit"] = 4
                    cmp_cfg[$"varr"][2][1] = input_field_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Window Height:",FF_input.posnum,FF_action.set_rh,false)
                    cmp = cmp_cfg[$"varr"][2][1]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    npt = cmp_cfg[$"varr"][2][1][$"inp_cfg"]
                    npt[$"limit"] = 4
                    
                    // Vsync and Custom Resolution Toggles
                    cmp_cfg[$"varr"][3][0] = toggle_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"VSync",M.FF.runtime_vertical_sync,[[FF_action.none],FF_action.vsync],true)
                    cmp = cmp_cfg[$"varr"][3][0]
                    cmp[$"w_pct"] = .075
                    cmp[$"h_pct"] = .075
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][3][1] = toggle_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Custom Resolution",false,
                                                [[FF_action.tog_inpf,FF_action.none,FF_action.none,FF_action.win,FF_action.win],cmp_cfg[$"varr"][2][0],cmp_cfg[$"varr"][2][1],
                                                cmp_cfg[$"varr"][1][0],cmp_cfg[$"varr"][1][1]],true)
                    cmp = cmp_cfg[$"varr"][3][1]
                    cmp[$"w_pct"] = .075
                    cmp[$"h_pct"] = .075
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    
                    // Graphics Header
                    cmp_cfg[$"varr"][4][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][4][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"str"] = "Graphics"
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_middle
                    
                    // Graphics Drowdown; Apply Button
                    cmp_cfg[$"varr"][5][0] = dropdown_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],gfx_arr(),FF_action.aa,true)
                    cmp = cmp_cfg[$"varr"][5][0]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][5][1] = button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Apply",FF_action.gfx_apply,true)
                    cmp = cmp_cfg[$"varr"][5][1]
                    cmp[$"w_pct"] = .45
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    
                #endregion
                
                // Enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
            #region Audio Tab
                
                // Frame; Dynamic; Tabbed
                gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_audio)
                
                // Shorten Accessors
                frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                var cmp_cfg = frame[$"cmpnt_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.cmpnt
                frame[$"drag"] = true
                frame[$"title"] = true
                frame[$"autosize"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                
                #region Config Components
                    
                    // Init
                    cmp_cfg[$"varr"] = [[],[],[],[],[]] // Have no clue why I have to do this here now, GMEdit issue.
                    cmp_cfg[$"hvalign"] = [fa_middle,fa_center]
                    
                    // Volume Header
                    cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][0][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_bottom
                    cmp[$"str"] = "Volume Controls"
                    
                    // Volume Sliders
                    cmp_cfg[$"varr"][1][0] = slider_create([0,0,0,0],frame[$"bgc"],frame[$"bga"],frame[$"fgc"],frame[$"fga"],M.ET.main.vol_master.str,
                        M.ET.main.vol_master.sym,M.ET.main.vol_master.val,M.ET.main.vol_master.val_mn,M.ET.main.vol_master.val_mx,FF_action.vol_master,true)
                    cmp = cmp_cfg[$"varr"][1][0]
                    cmp[$"w_pct"] = .75
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][2][0] = slider_create([0,0,0,0],frame[$"bgc"],frame[$"bga"],frame[$"fgc"],frame[$"fga"],M.ET.main.vol_sfx.str,
                        M.ET.main.vol_sfx.sym,M.ET.main.vol_sfx.val,M.ET.main.vol_sfx.val_mn,M.ET.main.vol_sfx.val_mx,FF_action.vol_sfx,true)
                    cmp = cmp_cfg[$"varr"][2][0]
                    cmp[$"w_pct"] = .75
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][3][0] = slider_create([0,0,0,0],frame[$"bgc"],frame[$"bga"],frame[$"fgc"],frame[$"fga"],M.ET.main.vol_music.str,
                        M.ET.main.vol_music.sym,M.ET.main.vol_music.val,M.ET.main.vol_music.val_mn,M.ET.main.vol_music.val_mx,FF_action.vol_music,true)
                    cmp = cmp_cfg[$"varr"][3][0]
                    cmp[$"w_pct"] = .75
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][4][0] = slider_create([0,0,0,0],frame[$"bgc"],frame[$"bga"],frame[$"fgc"],frame[$"fga"],M.ET.main.vol_voice.str,
                        M.ET.main.vol_voice.sym,M.ET.main.vol_voice.val,M.ET.main.vol_voice.val_mn,M.ET.main.vol_voice.val_mx,FF_action.vol_voice,true)
                    cmp = cmp_cfg[$"varr"][4][0]
                    cmp[$"w_pct"] = .75
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    
                #endregion
                
                // Enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
            #region Game Tab
                
                // Frame; Dynamic; Tabbed
                gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_game)
                
                // Shorten Accessors
                frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                var cmp_cfg = frame[$"cmpnt_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.cmpnt
                frame[$"drag"] = true
                frame[$"title"] = true
                frame[$"autosize"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                
                #region Config Components
                    
                    // Init
                    cmp_cfg[$"varr"] = [[],[]]
                    
                    // Gameplay header
                    cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][0][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_top
                    cmp[$"str"] = "Gameplay Modifiers"
                    
                    // Difficulty Mult Slider
                    cmp_cfg[$"varr"][1][0] = slider_create([0,0,0,0],frame[$"bgc"],frame[$"bga"],frame[$"fgc"],frame[$"fga"],M.ET.main.difficulty_scale.str,
                        M.ET.main.difficulty_scale.sym,M.ET.main.difficulty_scale.val,M.ET.main.difficulty_scale.val_mn,M.ET.main.difficulty_scale.val_mx,FF_action.difficulty_scale,true)
                    cmp = cmp_cfg[$"varr"][1][0]
                    cmp[$"w_pct"] = .75
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_bottom
                    
                #endregion
                
                // Enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
            #region Controls 1 Tab
                
                // Frame; Tabbed; Dynamic
                gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_control1)
                
                // Shorten Accessors
                frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                var cmp_cfg = frame[$"cmpnt_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.cmpnt
                frame[$"drag"] = true
                frame[$"title"] = true
                frame[$"autosize"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                
                #region Config Components
                    
                    // Init
                    cmp_cfg[$"varr"] = [[],[],[],[],[],[],[],[],[],[],[],[],[]]
                    cmp_cfg[$"hvalign"] = [fa_middle,fa_center]
                    
                    // Reassign Header
                    cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][0][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_bottom
                    cmp[$"str"] = "Reassign Controls"
                    
                    // Movement Sub Header
                    cmp_cfg[$"varr"][1][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.bar_line,noone,true)
                    cmp = cmp_cfg[$"varr"][1][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp[$"str"] = "Movement"
                    
                    #region Movement Bind Buttons and Labels
                        
                        // First Row
                        cmp_cfg[$"varr"][2][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.up.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][2][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][2][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.up,true)
                        cmp = cmp_cfg[$"varr"][2][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][2][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.left.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][2][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][2][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.left,true)
                        cmp = cmp_cfg[$"varr"][2][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][3][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.down.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][3][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][3][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.down,true)
                        cmp = cmp_cfg[$"varr"][3][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][3][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.right.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][3][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][3][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.right,true)
                        cmp = cmp_cfg[$"varr"][3][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][4][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.jump.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][4][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][4][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.jump,true)
                        cmp = cmp_cfg[$"varr"][4][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][4][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.crouch.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][4][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][4][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.crouch,true)
                        cmp = cmp_cfg[$"varr"][4][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][5][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.sprint.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][5][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][5][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.sprint,true)
                        cmp = cmp_cfg[$"varr"][5][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][5][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][5][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][5][3] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][5][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        
                    #endregion
                    
                    // Interaction Sub Header
                    cmp_cfg[$"varr"][6][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.bar_line,noone,true)
                    cmp = cmp_cfg[$"varr"][6][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp[$"str"] = "Interaction"
                    
                    #region Interaction Bind Buttons and Labels
                    
                        // First Row
                        cmp_cfg[$"varr"][7][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.use.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][7][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][7][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.use,true)
                        cmp = cmp_cfg[$"varr"][7][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][7][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.confirm.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][7][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][7][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.confirm,true)
                        cmp = cmp_cfg[$"varr"][7][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][8][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.cancel.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][8][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][8][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.cancel,true)
                        cmp = cmp_cfg[$"varr"][8][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        // White Space Components (Empty Labels)
                        cmp_cfg[$"varr"][8][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][8][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][8][3] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][8][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        
                    #endregion
                        
                    // Menu Sub Header
                    cmp_cfg[$"varr"][9][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.bar_line,noone,true)
                    cmp = cmp_cfg[$"varr"][9][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp[$"str"] = "Menu"
                        
                    #region Menu Bind Buttons and Labels
                        
                        // First Row
                        cmp_cfg[$"varr"][10][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.menu.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][10][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][10][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.menu,true)
                        cmp = cmp_cfg[$"varr"][10][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][10][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.inv.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][10][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][10][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.inv,true)
                        cmp = cmp_cfg[$"varr"][10][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][11][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.char.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][11][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][11][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.char,true)
                        cmp = cmp_cfg[$"varr"][11][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][11][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.map.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][11][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][11][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.map,true)
                        cmp = cmp_cfg[$"varr"][11][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        // White Space Components (Empty Labels)
                        cmp_cfg[$"varr"][12][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][12][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][12][1] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][12][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        
                    // White Space Components (Empty Labels)
                        cmp_cfg[$"varr"][12][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][12][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][12][3] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],"",[fa_middle,fa_center])
                        cmp = cmp_cfg[$"varr"][12][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        
                    #endregion
                    
                #endregion
                
                // Enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
            #region Controls 2 Tab
                
                // Framel Tabbed; Dynamic
                gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_control2)
                
                // Shorten Accessors
                frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                var cmp_cfg = frame[$"cmpnt_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.cmpnt
                frame[$"drag"] = true
                frame[$"title"] = true
                frame[$"autosize"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                
                #region Config Components
                    
                    cmp_cfg[$"varr"] = [[],[],[],[],[],[],[],[],[],[]]
                    cmp_cfg[$"hvalign"] = [fa_middle,fa_center]
                    
                    // Reassign cont'd Header
                    cmp_cfg[$"varr"][0][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.line,noone,true)
                    cmp = cmp_cfg[$"varr"][0][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .01
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_left
                    cmp[$"hvalign"][1] = fa_bottom
                    cmp_cfg[$"varr"][0][0][$"str"] = "Reassign Controls (Continued)"
                    
                    // Combat/Other Sub Header
                    cmp_cfg[$"varr"][1][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.bar_line,noone,true)
                    cmp = cmp_cfg[$"varr"][1][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][1][0][$"str"] = "Combat/Other"
                    
                    #region Combat/Other Bind Buttons and Labels
                        
                        // First Row
                        cmp_cfg[$"varr"][2][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.reload.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][2][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][2][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.reload,true)
                        cmp = cmp_cfg[$"varr"][2][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][2][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.light.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][2][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][2][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.light,true)
                        cmp = cmp_cfg[$"varr"][2][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][3][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.drop.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][3][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][3][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.drop,true)
                        cmp = cmp_cfg[$"varr"][3][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][3][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.tthrow.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][3][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][3][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.tthrow,true)
                        cmp = cmp_cfg[$"varr"][3][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][4][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.melee.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][4][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][4][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.melee,true)
                        cmp = cmp_cfg[$"varr"][4][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][4][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.primary.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][4][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][4][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.primary,true)
                        cmp = cmp_cfg[$"varr"][4][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][5][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.alternate.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][5][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][5][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.alternate,true)
                        cmp = cmp_cfg[$"varr"][5][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][5][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.aim.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][5][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][5][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.aim,true)
                        cmp = cmp_cfg[$"varr"][5][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Next Row
                        cmp_cfg[$"varr"][6][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.zoom_in.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][6][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][6][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.zoom_in,true)
                        cmp = cmp_cfg[$"varr"][6][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][6][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.zoom_out.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][6][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][6][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.zoom_out,true)
                        cmp = cmp_cfg[$"varr"][6][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                        // Last Row
                        cmp_cfg[$"varr"][7][0] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.next.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][7][0]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][7][1] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.next,true)
                        cmp = cmp_cfg[$"varr"][7][1]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][7][2] = label_create([0,0,0,0],frame[$"fgc"],frame[$"fga"],M.ET.command.prev.str + " : ",[fa_right,fa_center])
                        cmp = cmp_cfg[$"varr"][7][2]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp_cfg[$"varr"][7][3] = bind_button_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],M.ET.command.prev,true)
                        cmp = cmp_cfg[$"varr"][7][3]
                        cmp[$"w_pct"] = .2
                        cmp[$"h_pct"] = .1
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                    #endregion
                    
                    // Other Settings Header
                    cmp_cfg[$"varr"][8][0] = horiz_space_create([0,0,0,0],frame[$"fgc"],frame[$"bga"],frame[$"fgc"],frame[$"bga"],frame[$"w"]*.8,M.FF.margin.STR_H*2,FF_spacer.bar_line,noone,true)
                    cmp = cmp_cfg[$"varr"][8][0]
                    cmp[$"w_pct"] = .975
                    cmp[$"h_pct"] = .1
                    cmp[$"hvalign"] = []
                    cmp[$"hvalign"][0] = fa_middle
                    cmp[$"hvalign"][1] = fa_center
                    cmp_cfg[$"varr"][8][0][$"str"] = "Other Control Settings"
                    
                    #region Crouch/Sprint Toggle Toggles
                        
                        // Single Row
                        cmp_cfg[$"varr"][9][0] = toggle_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Toggle Crouch",M.ET.command.crouch.toggle,[[FF_action.none],FF_action.tog_crouch],true)
                        cmp = cmp_cfg[$"varr"][9][0]
                        cmp[$"w_pct"] = .075
                        cmp[$"h_pct"] = .075
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        cmp_cfg[$"varr"][9][1] = toggle_create([0,0,0,0],invert_array(frame[$"bgc"]),frame[$"bga"],invert_array(frame[$"fgc"]),frame[$"fga"],"Toggle Sprint",M.ET.command.sprint.toggle,[[FF_action.none],FF_action.tog_sprint],true)
                        cmp = cmp_cfg[$"varr"][9][1]
                        cmp[$"w_pct"] = .075
                        cmp[$"h_pct"] = .075
                        cmp[$"hvalign"] = []
                        cmp[$"hvalign"][0] = fa_middle
                        cmp[$"hvalign"][1] = fa_center
                        
                    #endregion
                    
                #endregion
                
                // enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
            #region Console Tab
                
                // Frame; Dynamic; Tabbed
                var gfi = gui_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,M.ET.UID.stg_console)
                
                // Shorten Accessors
                var frame = M.FF.frame.map_list[|gfi]
                var tab_cfg = frame[$"tg_cfg"]
                
                // Config Frame
                frame[$"bg"] = true
                frame[$"fg"] = true
                frame[$"focus"] = true
                frame[$"mode"] = FF_content.con
                frame[$"drag"] = true
                frame[$"resize"] = true
                frame[$"title"] = true
                frame[$"scroll"] = true
                frame[$"output"] = true
                frame[$"input"] = true
                frame[$"tab_group"] = true
                tab_cfg[$"uid"] = M.ET.UID.tg_stg
                tab_cfg[$"hide_uid"] = true
                
                // Enable Title Buttons
                enable_title_buttons(frame)
                
            #endregion
            
        #endregion
        
    #endregion
    
    #region Init Runtime Console
        
        // Frame; Static Top Middle
        var gfi = gui_frame_create(M.FF.runtime_width,M.FF.margin.RH2,M.ET.UID.rt_console)
        M.ET.runtime_console = M.FF.frame.map_list[|gfi]
        
        // Config Frame
        M.ET.runtime_console[$"bg"] = true
        M.ET.runtime_console[$"fg"] = true
        M.ET.runtime_console[$"focus"] = true
        M.ET.runtime_console[$"focus_lock"] = true
        M.ET.runtime_console.layer = FF_layer.overlay
        M.ET.runtime_console[$"mode"] = FF_content.con
        M.ET.runtime_console[$"resize"] = true
        M.ET.runtime_console[$"resize_w"] = false
        M.ET.runtime_console[$"autodrag"] = true
        M.ET.runtime_console[$"scroll"] = true
        M.ET.runtime_console[$"output"] = true
        M.ET.runtime_console[$"input"] = true
        M.ET.runtime_console[$"out_cfg"] = {}
        M.ET.runtime_console[$"out_cfg"][$"arr"] = [""]
        M.ET.runtime_console[$"hvalign"][0] = fa_middle
        M.ET.runtime_console[$"hvalign"][1] = fa_top
        M.ET.runtime_console[$"marginy"] = 0
        M.ET.runtime_console[$"marginx"] = 0
        FF_theme_meta_console(M.ET.runtime_console);
        
    #endregion
    
    // Shared theme prefab; existing template controls remain unchanged.
    var _theme_frame=FF_frame_create(M.FF.runtime_width*.75,M.FF.runtime_height*.75,"UI");
    _theme_frame.bg=true; _theme_frame.fg=true; _theme_frame.focus=true;
    _theme_frame.mode=FF_content.cmpnt; _theme_frame.drag=true; _theme_frame.title=true;
    _theme_frame.tg_cfg.hide_uid=true;
    FF_tab_join(_theme_frame.uid,M.ET.UID.tg_stg);
    enable_title_buttons(_theme_frame);
    FF_theme_ui_build(_theme_frame,true);
    var _video=FF_frame_get(M.ET.UID.stg_video);
    if(is_struct(_video)) {
        var _rows=_video.cmpnt_cfg.varr;
        array_push(_rows,[FF_theme_ui_label("Efficient UI:",0.27),FF_theme_display_button()]);
        _video.cmpnt_cfg.varr=_rows;
    }

    // Finally (To update the global tab_group_active variable which is a map of arrays)
    update_tabs()
	
}
