/// @description Release previous-frame UI surfaces, then draw optional host background
if(FF.debug) trace("Begin Draw")
FF_release_surfaces()
if(is_callable(FF.on_begin_draw)) FF.on_begin_draw()
