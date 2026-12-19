

/// @self obj_pizzaface
function scr_pizza_grid_init()
{
    gridCell = 32
    gridRebuildTicks = 180
    grid = -1
    gridRoom = -1
    gridPath = path_add()
    gridRebuildTimer = gridRebuildTicks
    gridBuiltTime = 0
    
    pathPoints = []
    pathIndex = 0
    pathTimer = 0
    pathSpeed = 0
    pathRepathTicks = 10
    
    
    bodyHalf = 10
    
    following = false
    detourLength = 0
    
    losBlocked = false
    losBlockedTicks = 0
    
    breakList = ds_list_create()
    return;
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_grid_cell_blocked(positionX, positionY)
{
    if grid == -1
        return false
    
    var cellX = floor(positionX / gridCell)
    var cellY = floor(positionY / gridCell)
    
    if cellX < 0
        return false;
    
    if cellY < 0
        return false;
    
    if cellX >= ceil(room_width / gridCell)
        return false;
    
    if cellY >= ceil(room_height / gridCell)
        return false;
    
    return mp_grid_get_cell(grid, cellX, cellY) == -1
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_grid_body_blocked(positionX, positionY)
{
    var bodyDirections = [
        [positionX - bodyHalf, positionY - bodyHalf],
        [positionX + bodyHalf, positionY - bodyHalf],
        [positionX - bodyHalf, positionY + bodyHalf],
        [positionX + bodyHalf, positionY + bodyHalf]
    ]
    var bodyDirectionsLength = array_length(bodyDirections)
    
    for (var bodyIndex = 0; bodyIndex < bodyDirectionsLength; bodyIndex++)
    {
        var bodyEntry = bodyDirections[bodyIndex]
        var bodyPositionX = bodyEntry[0]
        var bodyPositionY = bodyEntry[1]
        
        if scr_pizza_grid_cell_blocked(bodyPositionX, bodyPositionY)
            return true;
        
        continue
    }
    
    return false
}

/// @return {Array|Undefined}
/// @self obj_pizzaface
function scr_pizza_grid_nearest_open(positionX, positionY)
{
    if !scr_pizza_grid_cell_blocked(positionX, positionY)
        return [positionX, positionY];
    
    for (var radius = 1; radius <= 3; radius++)
    {
        for (var offsetY = -radius; offsetY <= radius; offsetY++)
        {
            for (var offsetX = -radius; offsetX <= radius; offsetX++)
            {
                var absoluteOffsetX = abs(offsetX)
                var absoluteOffsetY = abs(offsetY)
                
                if max(absoluteOffsetX, absoluteOffsetY) != radius
                    continue;
                
                var openX = positionX + offsetX * gridCell
                var openY = positionY + offsetY * gridCell
                
                if !scr_pizza_grid_cell_blocked(openX, openY)
                    return [openX, openY]
                
                continue
            }
            
            continue
        }
        
        continue
    }
    
    return undefined
}


/// @param {Asset.GMObject} objectIndex
function scr_pizza_grid_passable(objectIndex)
{
    static breakable = [obj_destructible, obj_metalblock, obj_ratblock]
    static breakableLength = array_length(breakable)
    
    for (var index = 0; index < array_length(breakable); index++)
    {
        var breakableObject = breakable[index]
        
        if objectIndex == breakableObject
            return true
        
        if object_is_ancestor(objectIndex, breakableObject)
            return true
        
        continue
    }
    
    return false
}

/// @param {Id.Instance} instance
/// @return {Bool}
function scr_pizza_grid_minipillar_open(instance)
{
    if instance.object_index != obj_minipillar
        return false
    
    return instance.reverse != global.panic
}

/// @param {Real} positionX
/// @param {Real} positionY
/// @return {Real|Undefined}
/// @self obj_pizzaface
function scr_pizza_grid_floor_below(positionX, positionY)
{
    if grid == -1
        return undefined
    
    if positionX < 0 || positionX >= room_width
        return undefined
    
    if scr_pizza_grid_cell_blocked(positionX, positionY)
        return undefined
    
    var feet = playerTarget.bbox_bottom - playerTarget.y
    var cellX = floor(positionX / gridCell)
    var cellY = floor(positionY / gridCell)
    var cellsY = ceil(room_height / gridCell)
    
    for (var step = 0; step < 12 && cellY + step < cellsY; step++)
    {
        if mp_grid_get_cell(grid, cellX, cellY + step) == -1
            return (cellY + step) * gridCell - feet - 1
        
        continue
    }
    
    return undefined
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_grid_line_clear(fromX, fromY, toX, toY)
{
    var distance = point_distance(fromX, fromY, toX, toY)
    var steps = ceil(distance / 8)
    
    for (var step = 1; step <= steps; step++)
    {
        var amount = step / steps
        var stepX = lerp(fromX, toX, amount)
        var stepY = lerp(fromY, toY, amount)
        
        if scr_pizza_grid_body_blocked(stepX, stepY)
            return false
    }
    
    return true
}

/// @self obj_pizzaface
function scr_pizza_grid_build()
{
    if grid != -1
        mp_grid_destroy(grid)
    
    var areaX = ceil(room_width / gridCell)
    var areaY = ceil(room_height / gridCell)
    var cellsX = max(1, areaX) 
    var cellsY = max(1, areaY)
    
    grid = mp_grid_create(0, 0, cellsX, cellsY, gridCell, gridCell)
    gridRoom = room
    gridBuiltTime = current_time
    pathPoints = []
    
    with obj_solid
    {
        if scr_pizza_grid_passable(object_index)
            continue;
        
        if scr_pizza_grid_minipillar_open(id)
            continue;
        
        if bbox_right <= bbox_left || bbox_bottom <= bbox_top
            continue;
        
        scr_pizza_grid_add(other.grid, other.gridCell, CellType.SOLID, id)
        continue
    }
    
    with obj_slope
        scr_pizza_grid_add(other.grid, other.gridCell, CellType.SLOPE, id)
    
    scr_pizza_grid_add_streamed()
    return
}


/// @self obj_pizzaface
function scr_pizza_grid_add_streamed()
{
    if !instance_exists(obj_streaming)
        return;
    
    if obj_streaming.streamRoom != room
        return;
    
    var sleeping = obj_streaming.streamSleeping
    var sleepingLength = array_length(sleeping)
    
    for (var index = 0; index < sleepingLength; index++)
    {
        var entry = sleeping[index]
        var objectIndex = entry.objectIndex
        
        if instance_exists(entry.instance)
            continue
        
        if entry.right <= entry.left || entry.bottom <= entry.top
            continue
        var type = undefined
        
        if objectIndex == obj_slope || object_is_ancestor(objectIndex, obj_slope)
            type = CellType.SLOPE
        else if (objectIndex == obj_solid || object_is_ancestor(objectIndex, obj_solid)) && !scr_pizza_grid_passable(objectIndex)
            type = CellType.SOLID
        
        if type == undefined
            continue
        
        var proxy = {
            bbox_left : entry.left,
            bbox_top : entry.top,
            bbox_right : entry.right,
            bbox_bottom : entry.bottom,
            image_xscale : entry.scaleX
        }
        
        scr_pizza_grid_add(grid, gridCell, type, proxy)
        continue
    }
    
    return
}

/// @self obj_pizzaface
function scr_pizza_debug_draw()
{
    if !variable_global_exists("pizzaDebug") || !global.pizzaDebug
        return;
    
    if grid == -1
        return;
    
    var camera = view_camera[0]
    var viewLeft = camera_get_view_x(camera)
    var viewTop = camera_get_view_y(camera)
    var viewRight = viewLeft + camera_get_view_width(camera)
    var viewBottom = viewTop + camera_get_view_height(camera)
    
    var cellLeft = max(0, floor(viewLeft / gridCell))
    var cellTop = max(0, floor(viewTop / gridCell))
    var cellRight = min(ceil(room_width / gridCell) - 1, floor(viewRight / gridCell))
    var cellBottom = min(ceil(room_height / gridCell) - 1, floor(viewBottom / gridCell))
    
    draw_set_alpha(0.35)
    draw_set_color(c_red)
    
    for (var cellX = cellLeft; cellX <= cellRight; cellX++)
    {
        for (var cellY = cellTop; cellY <= cellBottom; cellY++)
        {
            if mp_grid_get_cell(grid, cellX, cellY) != -1
                continue
            
            var left = cellX * gridCell
            var top = cellY * gridCell
            draw_rectangle(left, top, left + gridCell - 1, top + gridCell - 1, false)
            continue
        }
        
        continue
    }
    
    draw_set_alpha(1)
    draw_set_color(c_yellow)
    
    var pointCount = array_length(pathPoints) div 2
    
    for (var index = 0; index < pointCount - 1; index++)
        draw_line_width(pathPoints[index * 2], pathPoints[index * 2 + 1], pathPoints[index * 2 + 2], pathPoints[index * 2 + 3], 2)
    
    draw_set_color(c_lime)
    draw_rectangle(x - bodyHalf, y - bodyHalf, x + bodyHalf, y + bodyHalf, true)
    
    draw_set_color(c_white)
    draw_set_halign(fa_center)
    draw_set_valign(fa_bottom)
    draw_text(x, y - 90, string("state {0}  los {1}  following {2}  timer {3}", state, losBlockedTicks, following, stateTimer))
    draw_set_halign(fa_left)
    draw_set_valign(fa_top)
    return
}


/// @param {Real} positionX
/// @param {Real} positionY
/// @param {Real} half
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_grid_box_blocked(positionX, positionY, half)
{
    var steps = max(2, ceil(half * 2 / (gridCell * 0.5)))
    
    for (var stepY = 0; stepY <= steps; stepY++)
    {
        for (var stepX = 0; stepX <= steps; stepX++)
        {
            if stepX != 0 && stepX != steps && stepY != 0 && stepY != steps
                continue
            
            var checkX = positionX - half + half * 2 * stepX / steps
            var checkY = positionY - half + half * 2 * stepY / steps
            
            if scr_pizza_grid_cell_blocked(checkX, checkY)
                return true
            
            continue
        }
        
        continue
    }
    
    return false
}