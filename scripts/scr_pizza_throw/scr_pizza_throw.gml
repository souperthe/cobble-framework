/// @self obj_pizzaface
function scr_pizza_throw_init()
{
    throwDelayFirst = 150
    throwDelayMin = 160
    throwDelayMax = 250
    throwSpeed = 25
    throwWindup = 20
    throwLeadMax = 40
    throwRangeMin = 160
    throwRangeMax = 900
    throwEnabled = true
    throwAfterPhase = 45
    throwColor = c_red
    
    throwTime = throwDelayFirst
    throwWinding = 0
    
    throws = [scr_pizza_throw_projectile]

    return
}

/// @return {Real} direction
/// @self obj_pizzaface
function scr_pizza_throw_aim(fromX = x, fromY = y)
{
    var offsetX = playerTarget.x - fromX
    var offsetY = playerTarget.y - fromY

    var quadA = sqr(playerVelocityX) + sqr(playerVelocityY) - sqr(throwSpeed)
    var quadB = 2 * (offsetX * playerVelocityX + offsetY * playerVelocityY)
    var quadC = sqr(offsetX) + sqr(offsetY)
    var leadTime = throwLeadMax
    
    if abs(quadA) < 0.0001
    {
        if quadB < 0
            leadTime = -quadC / quadB
    }
    else
    {
        var discriminant = sqr(quadB) - 4 * quadA * quadC
        
        if discriminant >= 0
        {
            var root = sqrt(discriminant)
            var time1 = (-quadB - root) / (2 * quadA)
            var time2 = (-quadB + root) / (2 * quadA)
            var timeBest = infinity
            
            if time1 > 0
                timeBest = time1
            
            if time2 > 0
                timeBest = min(timeBest, time2)
            
            if timeBest != infinity
                leadTime = timeBest
        }
    }
    
    leadTime = min(leadTime, throwLeadMax)
    
    var aimX = playerTarget.x + playerVelocityX * leadTime
    var aimY = playerTarget.y + playerVelocityY * leadTime
    
    return point_direction(fromX, fromY, aimX, aimY)
}

/// @self obj_pizzaface
function scr_pizza_throw_update()
{
    if !throwEnabled
        return;
    
    if throwWinding > 0
    {
        scr_pizza_throw_winding()
        return;
    }
    
    if scr_pizza_off_screen(x, y)
        return;
    
    throwTime--
    
    if throwTime > 0
        return;
    
    throwWinding = throwWindup
    super_sound_oneshot_emitter(emitter, sfx_superjumpprep, 1.35)
    return
}

/// @self obj_pizzaface
function scr_pizza_throw_winding()
{
    throwWinding--
    
    var flashFrame = throwWinding div 3
    var flashOn = flashFrame mod 2 == 0
    
    if phaseOutTimer <= 0
        image_blend = flashOn ? throwColor : c_white
    
    if throwWinding > 0
        return;
    
    if phaseOutTimer <= 0
        image_blend = c_white
    
    throwTime = irandom_range(throwDelayMin, throwDelayMax)
    
    scr_pizza_throw_release()
    return
}

/// @self obj_pizzaface
function scr_pizza_thrown()
{
    super_sound_oneshot_emitter(emitter, sfx_swing, 0.7 * random_pitch())
    return
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_throw_release()
{
    var throwsShuffled = array_shuffle(throws)
    var throwsLength = array_length(throwsShuffled)
    
    for (var index = 0; index < throwsLength; index++)
    {
        var throwCallback = throwsShuffled[index]
        
        if throwCallback()
        { 
            scr_pizza_thrown()
            return true;
        }
        
        continue
    }
    
    return false
}

/// @self obj_pizzaface
function scr_pizza_throw_cancel()
{
    throwWinding = 0
    image_blend = c_white
    return
}