enum CellType {
    SOLID,
    SLOPE
}

/// @self obj_pizzaface
function scr_pizza_grid_init()
{
    gridCell = 32
    gridRebuildTicks = 180
    grid = -1
    gridRoom = -1
    gridPath = path_add()
    gridRebuildTimer = gridRebuildTicks
    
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
    pathPoints = []
    
    with obj_solid
    {
        if scr_pizza_grid_passable(object_index)
            continue;
        
        scr_pizza_grid_add(other.grid, other.gridCell, CellType.SOLID, id)
        continue
    }
    
    with obj_slope
        scr_pizza_grid_add(other.grid, other.gridCell, CellType.SLOPE, id)
    
    return
}