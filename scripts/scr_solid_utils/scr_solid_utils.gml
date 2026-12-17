
/// @param {Real} xStep
/// @param {Real} yStep
/// @param {Real} maxSteps
/// @return {Real}
function try_solid(xStep, yStep, maxSteps)
{
    
    var freeStepCount = -1;
    
    for (var index = 1; index <= maxSteps; index++)
    {
        if (!scr_solid(x + (xStep * index), y + (yStep * index)))
        {
            freeStepCount = index
            break
        }
    }
    
    return freeStepCount
}


/// @self obj_player
/// @param {Real} maxClimbHeight
/// @param {Real} forwardCheckDistance
function ledge_bump(maxClimbHeight, forwardCheckDistance = 4)
{
    var xOld = x
    var yOld = y
    
    x += (scaleX * forwardCheckDistance)
    
    var climbOffset = try_solid(0, -1, maxClimbHeight)
    
    x = xOld;
    
    if climbOffset != -1
    {
        y -= climbOffset
        x += scaleX
        
        if (scr_solid(x, y))
        {
            x = xOld
            y = yOld
            return true
        }
        
        with (obj_camera)
            offsetY += climbOffset
        
        return false
    }
    
    return true
}


/// @self object
/// @returns {bool}
function scr_slope()
{
    y++
    
    var slope = instance_place(x, y, obj_slope)
    var onSlope = false
    
    if slope != noone
        onSlope = scr_collided_slope(slope, 0, 0)
    
    y--;
    return onSlope
}

/// @param {Real} xTarget
/// @param {Real} yTarget
/// @self obj_player
function scr_solid_slope(xTarget, yTarget)
{
    
    var xOld = x;
    var yOld = y;
    x = xTarget
    y = yTarget
    
    var slope = instance_place(x, y, obj_slope)
    
    if slope != noone
    {
        
        if scr_collided_slope(slope, 0, 0)
        {
            var slopeDirection = sign(slope.image_xscale)
            
            if slopeDirection != scaleX
            {
                x = xOld
                y = yOld
                return true
            }
        }
        
    }
    
    x = xOld
    y = yOld
    return false
}

/// @self obj_player
function find_ground()
{
    
    var yOld = y
    var checks = 0
    
    if scr_solid(x + scaleX, y)
        return
    
    while true
    {
        checks++
        
        if scr_solid(x + scaleX, y + 1)
        {
            if check_input("attack", true)
                y -= 11
            
            break
        }
        
        y++
        
        if checks > 40
        {
            y = yOld
            break
        }
        
    }
    return
}