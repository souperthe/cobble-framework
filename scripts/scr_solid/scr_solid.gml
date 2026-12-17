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
    
    with (object)
    {
        var slopeWidth = bbox_right - bbox_left
        
        if (slopeWidth <= 0)
            return true
        
        var objectSide = 0
        var slopeStart = 0
        
        if (image_xscale > 0)
        {
            objectSide = other.bbox_right
            slopeStart = bbox_bottom
        }
        else 
        {
            objectSide = other.bbox_left
            slopeStart = bbox_top
        }
        
        objectSide = clamp(objectSide, bbox_left, bbox_right)
        
        var slopeGradient = (sign(image_xscale) * (bbox_bottom - bbox_top)) / slopeWidth;
        var slopeY = slopeStart - round(slopeGradient * (objectSide - bbox_left));
        
        return other.bbox_bottom >= slopeY
    }
    
    return false
}