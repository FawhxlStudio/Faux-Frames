function spawn_entity() {
	
	// Init
	var valid = true
	var toi = 0
	
	// To Return
	var xx = noone
	var yy = noone
	var uid = noone
	var scl = noone
	
	do {
		
	    // Init X/Y
	    xx = irandom_range(100,M.FF.runtime_width-100)
	    yy = irandom_range(100,M.FF.runtime_height-100)
	    uid = irandom_range(0,5)
	    scl = round2(random_range(.8,1.2),2)
		
	    // Make sure new entity isnt ontop/too close to another entity
	    for(var i = 0; i < array_length(M.FF.entity.map_list); i++) {
			
	        var e = M.FF.entity.map_list[i]
			
	        if(point_distance(e[$"xx"],e[$"yy"],xx,yy) <= 100)
	            valid = false
			
	    }
	    for(var i = 0; i < array_length(M.FF.entity.dynamic.map_list); i++) {
			
	        var e = M.FF.entity.dynamic.map_list[i]
			
	        if(point_distance(e[$"xx"],e[$"yy"],xx,yy) <= 100)
	            valid = false
			
	    }
		
	    if(!valid) toi += 1
		
	} until(valid or toi >= M.FF.main.to_lim)
	
	if(!valid) return noone
	return [xx,yy,uid,scl]
	
}

function drop_entity(p, e) {
	
	// Params
	
	// Drop T/B of Player
	if(chance(50)) {
    
	    if(chance(50)) e[$"yy"] = p[$"yy"]-(p[$"rsz"]*1.25)
	    else e[$"yy"] = p[$"yy"]+(p[$"rsz"]*1.25)
	    e[$"xx"] = irandom_range(p[$"xx"]-p[$"rsz"],p[$"xx"]+p[$"rsz"])
		
	// Drop L/R of Player
	} else {
		
	    if(chance(50)) e[$"xx"] = p[$"xx"]-(p[$"rsz"]*1.25)
	    else e[$"xx"] = p[$"xx"]+(p[$"rsz"]*1.25)
	    e[$"yy"] = irandom_range(p[$"yy"]-p[$"rsz"],p[$"yy"]+p[$"rsz"])
		
	}
	
	array_push(M.FF.entity.dynamic.map_list,e)
	
	return noone
	
}
