///@self obj_pizzaface
function scr_pizza_rubber_jump(targetX, targetY, pointCount)
{
    var jumpX = x
    var jumpY = y
    var jumped = false

    if following
    {
        for (var index = pathIndex; index < pointCount; index++)
        {
            var pointX = pathPoints[index * 2]
            var pointY = pathPoints[index * 2 + 1]

            if point_distance(pointX, pointY, targetX, targetY) > rubberLeashJump
                continue

            if scr_pizza_off_screen(pointX, pointY)
            {
                jumpX = pointX
                jumpY = pointY
                pathIndex = index
                jumped = true
            }

            break
        }
    }
    else
    {
        var leashDirection = point_direction(targetX, targetY, x, y)
        jumpX = targetX + lengthdir_x(rubberLeashJump, leashDirection)
        jumpY = targetY + lengthdir_y(rubberLeashJump, leashDirection)
        jumped = scr_pizza_off_screen(jumpX, jumpY) && !scr_pizza_grid_cell_blocked(jumpX, jumpY)
    }

    if jumped
    {
        x = jumpX
        y = jumpY
    }
    
    return jumped
}


/// @return {Real} 
/// @self obj_pizzaface
function scr_pizza_rubber_speed(distance)
{
    var rubber = clamp((distance - rubberNear) / (rubberFar - rubberNear), 0, 1)
    var speedTarget = lerp(speedMin, speedMax, rubber)
    
    if distance > rubberFar
        speedTarget += (distance - rubberFar) * catchupRate
    
    var playerSpeed = point_distance(0, 0, playerVelocityX, playerVelocityY)
    var pace = clamp((distance - rubberNear) / rubberNear, 0, 1)
    speedTarget += playerSpeed * rubberMatch * max(rubberMatchMin, aggression) * pace
    
    return min(speedTarget, lerp(catchupMax, catchupMaxFull, aggression))
}