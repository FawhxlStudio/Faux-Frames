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
    runtime.frame.tab_groups = {}
    runtime.frame.tab_pending = noone
    runtime.frame.tab_array_map = {}
    runtime.frame.dispose_queue = []
    runtime.frame.pointer_owner = noone
    runtime.frame.pointer_capture = noone
    runtime.frame.pointer_captured = false
    runtime.frame.pointer_capture_ui = false
    runtime.frame.pointer_component = noone
    runtime.frame.pointer_blocked = false
    runtime.frame.drawing_frame = noone
    runtime.frame.modal_owner = noone
    runtime.frame.modal_base_focus = noone
    runtime.frame.overlay_open = false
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

#region Frame component ownership

// Only traverse UI containment, not host references, data bindings or callbacks.
function FF_component_tree_contains(nodes, node) {
    for(var i = 0; i < array_length(nodes); i++) {
        if(nodes[i] == node) return true
    }
    return false
}

function FF_component_tree_collect(node, nodes) {
    if(!is_struct(node)) return nodes
    if(FF_component_tree_contains(nodes,node)) return nodes
    array_push(nodes,node)

    var cfg = node[$"cmpnt_cfg"]
    if(is_struct(cfg)) {
        var rows = cfg[$"varr"]
        if(is_array(rows)) {
            for(var iy = 0; iy < array_length(rows); iy++) {
                var row = rows[iy]
                if(!is_array(row)) continue
                for(var ix = 0; ix < array_length(row); ix++) {
                    nodes = FF_component_tree_collect(row[ix],nodes)
                }
            }
        }
    }

    // A component list can contain children not yet mirrored into its layout.
    var list = node[$"cmp_list"]
    if(!is_undefined(list) and list != noone and !is_struct(list) and ds_exists(list,ds_type_list)) {
        for(var i = 0; i < ds_list_size(list); i++) {
            nodes = FF_component_tree_collect(list[|i],nodes)
        }
    }
    // A component can be queued for insertion but not yet present in its list.
    var pending = node[$"cmp_list_toAdd"]
    if(is_struct(pending)) nodes = FF_component_tree_collect(pending,nodes)
    return nodes
}

function FF_owns_list(list) {
    if(is_undefined(list) or list == noone or is_struct(list)) return false
    return variable_struct_exists(global.ff.FF.owned_lists,string(list)) and ds_exists(list,ds_type_list)
}

function FF_owns_grid(grid) {
    if(is_undefined(grid) or grid == noone or is_struct(grid)) return false
    return variable_struct_exists(global.ff.FF.owned_grids,string(grid)) and ds_exists(grid,ds_type_grid)
}

// Each component owns its factory-allocated native resources. Host data and
// sprites are borrowed; the cursor's payload remains owned by the runtime.
function FF_component_dispose_native(cmp) {
    var runtime = global.ff.FF
    var kind = cmp[$"cmpnt_type"]
    if(is_undefined(kind)) return noone

    if(runtime.frame.component_focus == cmp) {
        runtime.frame.component_focus = noone
        runtime.frame.menu_override = false
        keyboard_string = ""
    }

    switch(kind) {
        case FF_component.cmp_list: {
            var list = cmp[$"cmp_list"]
            if(FF_owns_list(list)) FF_list_destroy(list)
            cmp.cmp_list = noone
            break
        }
        case FF_component.multf: {
            var cfg = cmp[$"str_cfg"]
            if(is_struct(cfg)) {
                var list = cfg[$"list_2d"]
                if(FF_owns_list(list)) {
                    for(var i = 0; i < ds_list_size(list); i++) {
                        var line = list[|i]
                        if(FF_owns_list(line)) FF_list_destroy(line)
                    }
                    FF_list_destroy(list)
                }
                cfg.list_2d = noone
            }
            break
        }
        case FF_component.slot_grid: {
            var grid = cmp[$"grid"]
            if(FF_owns_grid(grid)) {
                for(var iy = 0; iy < ds_grid_height(grid); iy++) {
                    for(var ix = 0; ix < ds_grid_width(grid); ix++) {
                        var slot = grid[#ix,iy]
                        if(runtime.mouse_drag_source == slot) runtime.mouse_drag_source = noone
                        if(runtime.mouse_drag_destination == slot) runtime.mouse_drag_destination = noone
                    }
                }
                FF_grid_destroy(grid)
            }
            cmp.grid = noone
            break
        }
    }
    cmp.active = false
    cmp.disposed = true
    return noone
}

function FF_frame_flush_disposals() {
    var registry = global.ff.FF.frame
    if(array_length(registry.dispose_queue) == 0) return noone

    var pending = registry.dispose_queue
    registry.dispose_queue = []
    var live = []
    for(var i = 0; i < ds_list_size(registry.map_list); i++) {
        live = FF_component_tree_collect(registry.map_list[|i],live)
    }

    var retired = []
    for(var i = 0; i < array_length(pending); i++) {
        retired = FF_component_tree_collect(pending[i],retired)
    }

    // Children are disposed before their containers, once per shared reference.
    for(var i = array_length(retired)-1; i >= 0; i--) {
        var cmp = retired[i]
        if(!FF_component_tree_contains(live,cmp)) FF_component_dispose_native(cmp)
    }
    return noone
}

#endregion
