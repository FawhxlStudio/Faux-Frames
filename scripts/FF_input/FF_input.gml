function kb_hold_iter() {
	
	// NOTE: Doesn'true work right in GMS1; but is fine in GMS2.
	if(keyboard_check(vk_nokey)
	    or keyboard_check_released(vk_anykey)) {
		
	    global.ff.FF.key_held = vk_nokey
	    global.ff.FF.key_heldi = noone
		
	} else if(keyboard_check_pressed(vk_anykey)
	    and global.ff.FF.key_held != keyboard_key) {
		
	    global.ff.FF.key_held = keyboard_key
	    global.ff.FF.key_heldi = 0
		
	} else {
		
	    /* DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG DBUG
	    if(global.ff.FF.caps_lock)
	        if(global.ff.FF.key_shift) global.ff.FF.key_held = string_lower(global.ff.FF.key_held)
	        else global.ff.FF.key_held = string_upper(global.ff.FF.key_held)
	    else if(global.ff.FF.key_shift) global.ff.FF.key_held = string_upper(global.ff.FF.key_held)
	    else global.ff.FF.key_held = string_lower(global.ff.FF.key_held)
	    */
		
	    var doKey = false
	    if(global.ff.FF.key_heldi < room_speed*1.5) {
	        if(global.ff.FF.key_heldi > round(room_speed/2)
	            and global.ff.FF.key_heldi%round(room_speed/4) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*2.5) {
	        if(global.ff.FF.key_heldi%round(room_speed/6) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*3) {
	        if(global.ff.FF.key_heldi%round(room_speed/8) == 0)
	            doKey = true
	    } else if(global.ff.FF.key_heldi < room_speed*4.5) {
	        if(global.ff.FF.key_heldi%round(room_speed/16) == 0)
	            doKey = true
	    } else doKey = true
		
	    global.ff.FF.key_heldi += 1
		
	    if(doKey) {
			
	        switch(global.ff.FF.key_held) {
				
	            case vk_backspace: {
					
	                keyboard_string = string_copy(keyboard_string,1,string_length(keyboard_string)-1)
					
	                break
					
	            }
				
	            default: {
					
	                if(string_char_at(keyboard_string,string_length(keyboard_string)) == chr(global.ff.FF.key_held)) {
						
	                    if(global.ff.FF.key_shift) keyboard_string += string_trim2(string_char_at(keyboard_string,string_length(keyboard_string)),true,true,true)
	                    else keyboard_string += string_lower(string_trim2(string_char_at(keyboard_string,string_length(keyboard_string)),true,true,true))
						
	                }
					
	                break
					
	            }
				
	        }
			
	    }
    
		return noone
	
	}

}
