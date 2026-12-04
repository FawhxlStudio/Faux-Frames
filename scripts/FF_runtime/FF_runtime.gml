// Native resources allocated by the library are tracked until released.
function FF_list_create() {
    var list = ds_list_create()
    global.ff.FF.owned_lists[$string(list)] = list
    return list
}

function FF_list_destroy(list) {
    var registry = global.ff.FF.owned_lists
    variable_struct_remove(registry, string(list))
    if(ds_exists(list, ds_type_list)) ds_list_destroy(list)
}

function FF_grid_create(columns, rows) {
    var grid = ds_grid_create(columns, rows)
    global.ff.FF.owned_grids[$string(grid)] = grid
    return grid
}

function FF_grid_destroy(grid) {
    var registry = global.ff.FF.owned_grids
    variable_struct_remove(registry, string(grid))
    if(ds_exists(grid, ds_type_grid)) ds_grid_destroy(grid)
}

function FF_release_surfaces() {
    var runtime = global.ff.FF
    var keys = variable_struct_get_names(runtime.surface_map)
    for(var i = 0; i < array_length(keys); i++) {
        var surf = runtime.surface_map[$keys[i]]
        if(surface_exists(surf)) surface_free(surf)
    }
    runtime.surface_map = {}
}

function FF_validate_focus() {
    var frame = global.ff.FF.frame
    var focus = frame.focus
    if(focus != noone) {
        var e = FF_frame_at(focus)
        if(e == noone or !e.active) frame.focus = noone
    }
}

function FF_release_resources() {
    var runtime = global.ff.FF
    FF_release_surfaces()
    var keys = variable_struct_get_names(runtime.owned_lists)
    for(var i = 0; i < array_length(keys); i++) {
        var list = runtime.owned_lists[$keys[i]]
        if(ds_exists(list, ds_type_list)) ds_list_destroy(list)
    }
    runtime.owned_lists = {}
    keys = variable_struct_get_names(runtime.owned_grids)
    for(var i = 0; i < array_length(keys); i++) {
        var grid = runtime.owned_grids[$keys[i]]
        if(ds_exists(grid, ds_type_grid)) ds_grid_destroy(grid)
    }
    runtime.owned_grids = {}
    if(runtime.frame.map_list != noone and ds_exists(runtime.frame.map_list, ds_type_list)) {
        for(var i = 0; i < ds_list_size(runtime.frame.map_list); i++) {
            var e = runtime.frame.map_list[|i]
            e.registered = false
            e.frame_index = noone
            e.active = false
        }
        ds_list_destroy(runtime.frame.map_list)
    }
    runtime.frame.by_uid = {}
    runtime.frame.map_list = noone
    runtime.frame.hold_list = []
    runtime.frame.focus = noone
    runtime.frame.component_focus = noone
    runtime.mouse_drag_list = noone
    runtime.mouse_drag_source = noone
    runtime.mouse_drag_destination = noone
    runtime.action_handlers = {}
    runtime.on_begin_step = noone
    runtime.on_begin_draw = noone
    runtime.on_draw_gui_before = noone
}

// Use only for dedicated callback fields, never for mixed enum/function IDs.
function FF_has_callback(callback) {
    if(is_undefined(callback)) return false
    if(is_method(callback)) return true
    if(callback == noone) return false
    return is_callable(callback)
}
