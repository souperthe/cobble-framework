function scr_pizza_throw_projectile()
{
    
    var throwDirection = scr_pizza_throw_aim()
    var throwX = lengthdir_x(throwSpeed, throwDirection)
    var throwY = lengthdir_y(throwSpeed, throwDirection)
    
    velocityX -= throwX * 0.6
    velocityY -= throwY * 0.6
    
    var throwProjectile = instance_create_depth(x, y, depth + 1, obj_pizzaface_projectile)
    throwProjectile.velocityX = throwX
    throwProjectile.velocityY = throwY
    throwProjectile.scaleX = (throwX < 0) ? 1 : -1
    throwProjectile.killedFromX = x
    throwProjectile.killedFromY = y

    return true
} 

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_throw_lob()
{
    if !scr_pizza_lob_allowed()
        return false
    
    var plan = scr_pizza_lob_plan()
    
    if is_undefined(plan)
        plan = lobPlan
    
    lobPlan = undefined
    
    if is_undefined(plan)
        return false
    
    var flightTicks = plan.flightTicks
    var throwX = (plan.landX - x) / flightTicks
    var throwY = (plan.landY - y - lobGravity * flightTicks * flightTicks * 0.5) / flightTicks
    
    var lobObject = array_random(lobObjects)
    var baddie = instance_create_depth(x, y, depth + 1, lobObject)
    
    baddie.escape = false
    baddie.escapeStun = false
    baddie.velocityX = throwX
    baddie.velocityY = throwY
    baddie.lobVelocityX = throwX
    baddie.lobTargetY = plan.landY
    baddie.lobArmHeight = lobArmHeight
    baddie.lobArmed = false
    baddie.lobLanded = false
    baddie.lobStunTimer = plan.stunTicks
    baddie.moveAndCollide = false
    baddie.scaleX = 1
    
    if throwX < 0
        baddie.scaleX = -1
    
    baddie.stateCurrent = BaddieStates.PIZZAFACELOB
    baddie.sprite_index = baddie.spriteStun
    
    array_push(lobbed, baddie)
    
    scr_effect_create("bangeffect", x, y)
    obj_camera.shake(4, 0.4)
    return true
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_lob_allowed()
{
    for (var index = array_length(lobbed) - 1; index >= 0; index--)
    {
        if !instance_exists(lobbed[index])
            array_delete(lobbed, index, 1)
        
        continue
    }
    
    return array_length(lobbed) < lobMaxAlive
}

/// @return {Struct|Undefined}
/// @self obj_pizzaface
function scr_pizza_lob_plan()
{
    var side = scr_pizza_player_side()
    var playerSpeed = abs(playerVelocityX)
    var flightsLength = array_length(lobFlightTicks)
    
    for (var attempt = 0; attempt < flightsLength; attempt++)
    {
        var flightTicks = lobFlightTicks[attempt]
        var leadFull = clamp(playerSpeed * (flightTicks + lobStunTicks + lobStunSafety) + lobLeadMargin, lobLeadMin, lobLeadMax)
        
        for (var lead = leadFull; lead >= lobLeadMin; lead -= lobLeadStep)
        {
            var landX = playerTarget.x + side * lead
            var landY = scr_pizza_grid_floor_below(landX, playerTarget.y)
            
            if is_undefined(landY)
                continue
            
            if abs(landY - playerTarget.y) > lobHeightTolerance
                continue
            
            var stunTicks = scr_pizza_lob_stun_ticks(lead, flightTicks, playerSpeed)
            
            if stunTicks < 0
                continue
            
            return {
                landX : landX,
                landY : landY,
                flightTicks : flightTicks,
                stunTicks : stunTicks
            }
        }
        
        continue
    }
    
    return undefined
}

/// @param {Real} lead
/// @param {Real} flightTicks
/// @param {Real} playerSpeed
/// @return {Real}
/// @self obj_pizzaface
function scr_pizza_lob_stun_ticks(lead, flightTicks, playerSpeed)
{
    if playerSpeed < 1
        return lobStunTicks
    
    var spareTicks = lead / playerSpeed - flightTicks - lobStunSafety
    
    if spareTicks < lobStunMin
        return -1
    
    return min(lobStunTicks, floor(spareTicks))
}