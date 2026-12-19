/// @self obj_pizzaface
function scr_pizza_throw_init()
{
    throwDelayFirst = 150
    throwDelayMin = 160
    throwDelayMax = 250
    throwSpeedBase = 25
    throwSpeedOverPlayer = 12
    throwSpeed = throwSpeedBase
    throwFastSpeed = 10
    throwFastSpeedFull = 20
    throwFastRate = 0.5
    throwWindup = 20
    throwLeadMax = 40
    throwRangeMin = 160
    throwRangeMax = 900
    throwEnabled = true
    throwAfterPhase = 45
    throwColor = c_red
    throwPitch = 1
    throwWindupSound = sfx_pizzaface_throw_windup
    throwFlashes = 0
    throwFlashPitchStep = 0.08
    
    lobChance = 0.4
    lobObjects = [obj_baddie_forknight, obj_baddie_minijohn]
    lobMaxAlive = 3
    lobStunTicks = 40
    lobStunMin = 10
    lobStunSafety = 12
    lobFlightTicks = [42, 54, 66]
    lobLeadMin = 180
    lobLeadMax = 900
    lobLeadMargin = 96
    lobLeadStep = 48
    lobArmHeight = 96
    lobHeightTolerance = 160
    lobGravity = 0.5
    lobColor = c_orange
    lobPitch = 0.85
    lobbed = []
    lobPlan = undefined
    
    throwTime = throwDelayFirst
    throwWinding = 0
    
    throws = [scr_pizza_throw_projectile, scr_pizza_throw_lob]
    throwPicked = scr_pizza_throw_projectile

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
    var playerSpeed = point_distance(0, 0, playerVelocityX, playerVelocityY)
    
    throwSpeed = max(throwSpeedBase, playerSpeed + throwSpeedOverPlayer)
    
    if !throwEnabled
        return;
    
    if throwWinding > 0
    {
        scr_pizza_throw_winding()
        return;
    }
    
    if scr_pizza_off_screen(x, y)
        return;
    
    var playerFast = clamp((playerSpeed - throwFastSpeed) / (throwFastSpeedFull - throwFastSpeed), 0, 1)
    
    throwTime -= 1 + playerFast * throwFastRate
    
    if throwTime > 0
        return;
    
    scr_pizza_throw_pick()
    throwWinding = throwWindup
    throwFlashes = 0
    return
}

/// @self obj_pizzaface
function scr_pizza_throw_pick()
{
    throwPicked = scr_pizza_throw_projectile
    throwColor = c_red
    throwPitch = 1
    throwWindupSound = sfx_pizzaface_throw_windup
    
    if random(1) >= lobChance
        return;
    
    if !scr_pizza_lob_allowed()
        return;
    
    var plan = scr_pizza_lob_plan()
    
    if is_undefined(plan)
        return;
    
    lobPlan = plan
    throwPicked = scr_pizza_throw_lob
    throwColor = lobColor
    throwPitch = lobPitch
    throwWindupSound = sfx_pizzaface_throw_windup_lob
    return
}

/// @self obj_pizzaface
function scr_pizza_throw_winding()
{
    throwWinding--
    
    var flashFrame = throwWinding div 3
    var flashOn = flashFrame mod 2 == 0
    var flashStarted = flashOn && ((throwWinding + 1) div 3 != flashFrame || throwWinding == throwWindup - 1)
    
    if flashStarted
    {
        super_sound_oneshot_emitter(emitter, throwWindupSound, 1 + throwFlashPitchStep * throwFlashes)
        throwFlashes++
    }
    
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
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_throw, throwPitch * random_pitch())
    return
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_throw_release()
{
    if throwPicked()
    {
        scr_pizza_thrown()
        return true;
    }
    
    throwPitch = 1
    
    var throwsShuffled = array_shuffle(throws)
    var throwsLength = array_length(throwsShuffled)
    
    for (var index = 0; index < throwsLength; index++)
    {
        var throwCallback = throwsShuffled[index]
        
        if throwCallback == throwPicked
            continue
        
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