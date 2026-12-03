/// @description
if(FF.debug) trace("Begin Draw")
#region Begin Draw
    
    #region Free All Surfaces
        
        var keys = variable_struct_get_names(FF.surface_map)
        for(var i = 0; i < array_length(keys); i++) {
            var surf = FF.surface_map[$keys[i]]
            if(surface_exists(surf)) surface_free(surf)
        }
        FF.surface_map = {}
        
    #endregion
    
    #region Screen
        
        draw_screen()
        
    #endregion
    
#endregion