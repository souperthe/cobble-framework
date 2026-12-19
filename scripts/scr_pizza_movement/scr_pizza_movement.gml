/// @self obj_pizzaface
function scr_pizza_chase_following(pointCount, speedTarget)
{
    var lookAhead = 0
    
    while pathIndex < pointCount - 1 && lookAhead < 6 && scr_pizza_grid_line_clear(x, y, pathPoints[(pathIndex + 1) * 2], pathPoints[(pathIndex + 1) * 2 + 1])
    {
        pathIndex++
        lookAhead++
    }
    
    if pathIndex < pointCount - 1 && point_distance(x, y, pathPoints[pathIndex * 2], pathPoints[pathIndex * 2 + 1]) < gridCell
        pathIndex++
    
    var carrotX = pathPoints[pathIndex * 2]
    var carrotY = pathPoints[pathIndex * 2 + 1]
    var budget = pathLookahead - point_distance(x, y, carrotX, carrotY)
    
    for (var index = pathIndex; index < pointCount - 1 && budget > 0; index++)
    {
        var nextX = pathPoints[(index + 1) * 2]
        var nextY = pathPoints[(index + 1) * 2 + 1]
        var segment = point_distance(carrotX, carrotY, nextX, nextY)
    
        if segment > budget
        {
            carrotX += (nextX - carrotX) / segment * budget
            carrotY += (nextY - carrotY) / segment * budget
            break
        }
    
        carrotX = nextX
        carrotY = nextY
        budget -= segment
    }
    
    if !scr_pizza_grid_line_clear(x, y, carrotX, carrotY)
    {
        carrotX = pathPoints[pathIndex * 2]
        carrotY = pathPoints[pathIndex * 2 + 1]
    }
    
    pathSpeed = lerp(max(pathSpeed, speedCurrent * 0.5), speedTarget, pathAccelerate)
    
    var carrotDistance = max(point_distance(x, y, carrotX, carrotY), 1)
    var pathTurn = scr_pizza_grid_cell_blocked(x, y) ? pathSteerInWall : pathSteer
    
    velocityX = lerp(velocityX, (carrotX - x) / carrotDistance * pathSpeed, pathTurn)
    velocityY = lerp(velocityY, (carrotY - y) / carrotDistance * pathSpeed, pathTurn)
    x += velocityX
    y += velocityY
    return;
}

/// @self obj_pizzaface
function scr_pizza_chase_lost(targetX, targetY, targetDistance, speedTarget)
{
    var directionX = (targetX - x) / max(targetDistance, 1)
    var directionY = (targetY - y) / max(targetDistance, 1)
    var playerPace = clamp(point_distance(0, 0, playerVelocityX, playerVelocityY) / 20, 0, 1)
    var steer = (speedTarget < speedCurrent) ? steerBrake : lerp(steerAccelerate, steerFast, playerPace * aggression)

    velocityX = lerp(velocityX, directionX * speedTarget, steer)
    velocityY = lerp(velocityY, directionY * speedTarget, steer)

    var startsInWall = scr_pizza_grid_cell_blocked(x, y)

    if !startsInWall
    {
        if scr_pizza_grid_cell_blocked(x + velocityX, y)
            velocityX = 0

        if scr_pizza_grid_cell_blocked(x, y + velocityY)
            velocityY = 0

        if scr_pizza_grid_cell_blocked(x + velocityX, y + velocityY)
        {
            velocityX = 0
            velocityY = 0
        }
    }

    x += velocityX
    y += velocityY
    pathSpeed = point_distance(0, 0, velocityX, velocityY)
    return
}

/// @self obj_pizzaface
function scr_pizza_chase()
{
    
    var targetX = playerTarget.x
    var targetY = playerTarget.y
    var targetDistance = point_distance(x, y, targetX, targetY)
    
    following = false
    
    var pointCount = 0
    var lineClearResult = scr_pizza_grid_line_clear(x, y, targetX, targetY)
    
    if !lineClearResult
    {
        scr_pizza_path_update()
        pointCount = array_length(pathPoints) div 2

        if pathIndex >= pointCount && pointCount > 0
        {
            pathTimer = 0
            scr_pizza_path_update()
            pointCount = array_length(pathPoints) div 2
        }

        following = pointCount >= 1 && pathIndex < pointCount
    }
    else
    {
        pathTimer = 0
    }
    
    var distance = targetDistance
    
    if following
        distance = scr_pizza_path_length()
    
    detourLength = following ? distance : 0
    
    losBlocked = !lineClearResult
    
    if distance > rubberLeash && scr_pizza_off_screen(x, y)
    {
        if scr_pizza_rubber_jump(targetX, targetY, pointCount)
            distance = following ? scr_pizza_path_length() : point_distance(x, y, targetX, targetY)
    }
    
    var speedTarget = scr_pizza_rubber_speed(distance)
    
    if following
    {
        scr_pizza_chase_following(pointCount, speedTarget)
    }
    else
    {
        scr_pizza_chase_lost(targetX, targetY, targetDistance, speedTarget)
    }
    
    scr_pizza_break_blocks()

    return targetDistance
}

/// @self obj_pizzaface
function scr_pizza_break_blocks()
{
    static breakable = [obj_destructible, obj_metalblock, obj_ratblock]
    
    var count = instance_place_list(x, y, breakable, breakList, false)
    
    for (var index = 0; index < count; index++)
    {
        var block = breakList[| index]
        
        if block.object_index == obj_hungryjohn
            continue;
        
        if object_is_ancestor(block.object_index, obj_hungryjohn)
            continue;
        
        instance_destroy(block)
        continue
    }
    
    ds_list_clear(breakList)
    return;
}

/// @self obj_pizzaface
function scr_pizza_track_player()
{
    var playerFallSpeed = playerTarget.velocityY
    
    if playerTarget.grounded
        playerFallSpeed = 0
    
    playerVelocityX = lerp(playerVelocityX, playerTarget.velocityX, 0.2)
    playerVelocityY = lerp(playerVelocityY, playerFallSpeed, 0.2)
    return;
}

/// @self obj_pizzaface
function scr_pizza_aggression_update()
{
    aggressionTicks++
    aggression = min(aggressionMax, aggressionTicks / aggressionRampTicks)
    return;
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_player_frozen()
{
    if array_contains(playerStatesFreeze, playerTarget.stateCurrentEnum)
        return true;
    
    if instance_exists(obj_room_warp)
        return true;
    
    return false
}

/// @self obj_pizzaface
function scr_pizza_coast_to_stop()
{
    velocityX *= 0.9
    velocityY *= 0.9
    
    var nextX = x + velocityX
    var nextY = y + velocityY
    
    if scr_pizza_grid_cell_blocked(nextX, nextY)
    {
        velocityX = 0
        velocityY = 0
    }
    
    x += velocityX
    y += velocityY
    speedCurrent = point_distance(0, 0, velocityX, velocityY)
    return;
}


/// @return {Real}
/// @self obj_pizzaface
function scr_pizza_player_side()
{
    if abs(playerVelocityX) > 1
        return sign(playerVelocityX)
    
    if playerTarget.scaleX == 0
        return 1
    
    return sign(playerTarget.scaleX)
}