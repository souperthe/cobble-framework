/// @self object
/// @param {Real} positionX
/// @param {Real} positionY
/// @returns {bool}
function scr_solid(positionX, positionY)
{
    static instanceList = global.instanceList
    static collidedMap = scr_get_collided_map()
    static collidables = [obj_slope]
    static collidablesWithPlatforms = [obj_slope, obj_platform]
    
    if place_meeting(positionX, positionY, obj_solid)
        return true
    
    var oldPositionX = x
    var oldPositionY = y
    var checkedCollidables = (positionY > oldPositionY) ? collidablesWithPlatforms : collidables
    
    x = positionX
    y = positionY
    
    var collisions = instance_place_list(x, y, checkedCollidables, instanceList, false)
    var collided = false
    
    for (var index = 0; index < collisions; index++)
    {
        var collidedInstance = ds_list_find_value(instanceList, index)
        var collidedFunction = collidedMap[$ string(collidedInstance.object_index)]
        
        if (is_undefined(collidedFunction) || collidedFunction(collidedInstance, oldPositionX, oldPositionY))
        {
            collided = true
            break
        }
    }
    
    if (collisions > 0)
        ds_list_clear(instanceList)
    
    x = oldPositionX
    y = oldPositionY
    
    return collided
}

function scr_get_collided_map()
{
    var collidedMap = {}
    
    collidedMap[$ string(obj_platform)] = scr_collided_platform
    collidedMap[$ string(obj_slope)] = scr_collided_slope
    collidedMap[$ string(obj_ramp)] = scr_collided_slope
    
    return collidedMap;
}

/// @self object
/// @param {Asset.GMObject} object
/// @param {Real} oldX
/// @param {Real} oldY
/// @returns {bool}
function scr_collided_platform(object, oldX, oldY)
{
    return !place_meeting(x, oldY, object)
}

/// @self object
/// @param {Asset.GMObject} object
/// @param {Real} oldX
/// @param {Real} oldY
/// @returns {bool}
function scr_collided_slope(object, oldX, oldY)
{
    var slopeLeft = object.bbox_left
    var slopeRight = object.bbox_right
    var slopeTop = object.bbox_top
    var slopeBottom = object.bbox_bottom
    var slopeWidth = slopeRight - slopeLeft
    
    if (slopeWidth <= 0)
        return true
    
    var objectSide = 0
    var slopeStart = 0
    
    if (object.image_xscale > 0)
    {
        objectSide = bbox_right
        slopeStart = slopeBottom
    }
    else 
    {
        objectSide = bbox_left
        slopeStart = slopeTop
    }
    
    objectSide = clamp(objectSide, slopeLeft, slopeRight)
    
    var slopeGradient = (sign(object.image_xscale) * (slopeBottom - slopeTop)) / slopeWidth;
    var slopeY = slopeStart - round(slopeGradient * (objectSide - slopeLeft));
    
    return bbox_bottom >= slopeY
}