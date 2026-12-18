/// @self obj_pizzaface
function scr_pizza_path_update()
{
    pathTimer--
    
    if pathTimer > 0
        return;
    
    pathTimer = pathRepathTicks
    pathPoints = []
    
    if grid == -1
        return
    
    gridRebuildTimer--
    
    if gridRebuildTimer <= 0
    {
        gridRebuildTimer = gridRebuildTicks
        scr_pizza_grid_build()
    }
    
    var pathStart = scr_pizza_grid_nearest_open(x, y)
    var pathTarget = scr_pizza_grid_nearest_open(playerTarget.x, playerTarget.y)
    
    if pathStart == undefined
        return;
    
    if pathTarget == undefined
        return
    
    if !scr_pizza_path_find(pathStart, pathTarget)
        return;
    
    var pathCount = path_get_number(gridPath)
    
    if pathCount <= 0
        return;
    
    for (var index = 0; index < pathCount; index++)
    {
        var pointX = path_get_point_x(gridPath, index)
        var pointY = path_get_point_y(gridPath, index)
        
        array_push(pathPoints, pointX)
        array_push(pathPoints, pointY)
        continue
    }
    
    var pathPointX = pathPoints[0]
    var pathPointY = pathPoints[1]
    var cellHalf = gridCell / 2
    
    pathIndex = min(1, pathCount - 1);
    
    if point_distance(x, y, pathPointX, pathPointY) > cellHalf
        pathIndex = 0
    
    return;
}

/// @return {Real}
/// @self obj_pizzaface
function scr_pizza_path_length()
{
    var pointCount = array_length(pathPoints) div 2
    
    if !following || pathIndex >= pointCount
        return point_distance(x, y, playerTarget.x, playerTarget.y)
    
    var length = point_distance(x, y, pathPoints[pathIndex * 2], pathPoints[pathIndex * 2 + 1])
    
    for (var index = pathIndex; index < pointCount - 1; index++)
        length += point_distance(pathPoints[index * 2], pathPoints[index * 2 + 1], pathPoints[index * 2 + 2], pathPoints[index * 2 + 3])
    
    return length
}

/// @param {Array<Real>} pathStart
/// @param {Array<Real>} pathTarget
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_path_find(pathStart, pathTarget)
{
    if mp_grid_path(grid, gridPath, pathStart[0], pathStart[1], pathTarget[0], pathTarget[1], true)
        return true;

    var gridAge = gridRebuildTicks - gridRebuildTimer

    if gridAge < 30
        return false;

    gridRebuildTimer = gridRebuildTicks
    scr_pizza_grid_build()

    return mp_grid_path(grid, gridPath, pathStart[0], pathStart[1], pathTarget[0], pathTarget[1], true)
}
