debrisActive = []



debrisFunctionLoop = function(targetFunction)
{
    
    for (var index = 0; index < array_length(debrisActive); index++)
    {
        var debris = array_get(debrisActive, index)
        
        targetFunction(debris)
        continue
    }
    
    return
}

debrisStepAll = function()
{
    for (var index = array_length(debrisActive) - 1; index >= 0; index--)
        debrisStep(debrisActive[index], index)
    
    return
}

/// @param {Struct.Debris} debris
/// @param {Real} debrisIndex
debrisStep = function(debris, debrisIndex)
{
    debris.previousX = debris.x
    debris.previousY = debris.y
    debris.previousAngle = debris.angle
    
    if debris.velocityY < 20
        debris.velocityY += debris.grav
    
    debris.x += debris.velocityX
    debris.y += debris.velocityY
    debris.angle += (debris.velocityX / 2)
    
    if debris.animate
        debris.spriteFrame += debris.animateSpeed
    
    var outOfX = debris.x > (room_width + debris.spriteWidth) || debris.x < -debris.spriteWidth
    var outOfY = debris.y > (room_width + debris.spriteHeight) || debris.y < -debris.spriteHeight
    
    if (outOfX || outOfY)
    {
        array_delete(debrisActive, debrisIndex, 1)
    }
    return
}

/// @param {Struct.Debris} debris
debrisDraw = function(debris)
{
    var drawX = obj_pacer.tickLerp(debris.previousX, debris.x)
    var drawY = obj_pacer.tickLerp(debris.previousY, debris.y)
    var drawAngle = lerp(debris.previousAngle, debris.angle, obj_pacer.tickAlpha)
    
    draw_sprite_ext(debris.spriteIndex, debris.spriteFrame, drawX, drawY, 1, 1, drawAngle, c_white, 1)
    return
}
