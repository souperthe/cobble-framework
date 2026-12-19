/// @self obj_pizzaface
function scr_pizza_reactions_init()
{
    thrownDodgeChance = 0.3
    thrownCatchChance = 0.2
    thrownDodgeChanceFull = 0.4
    thrownCatchChanceFull = 0.3
    thrownReactTicks = 14
    thrownHitRadius = 56
    thrownDodgeTicks = 8
    thrownDodgeSpeed = 16
    thrownDodgeTime = 10
    thrownCatchRange = 72
    thrownStunTicks = 100
    thrownKnockback = 10
    thrownHitFalloff = 0.7
    thrownHitChanceMin = 0.1
    parriedStunTicks = 120
    parriedKnockback = 12
    catchOrbitTicks = 24
    catchOrbitRadius = 84
    
    stunBodyHalf = 40
    stunPop = 6
    stunGravity = 0.5
    stunGravityMax = 16
    stunBounce = 0.55
    stunBounceMin = 2
    stunFriction = 0.85
    stunBumpSoundMin = 3
    recoverTicks = 90
    
    thrownSeen = {}
    thrownHits = 0
    catchBaddie = noone
    catchAngle = 0
    catchSpin = 1
    catchTicks = 0
    catchStartRadius = 0
    knockX = 0
    knockY = 0
    recoverFlash = false
    return;
}

/// @self obj_pizzaface
function scr_pizza_thrown_react()
{
    static reactStates = [
        PizzaStates.CHASE,
        PizzaStates.PHASEWINDUP,
        PizzaStates.SWARMWINDUP,
        PizzaStates.SWARM
    ]
    
    if !array_contains(reactStates, state)
        return;
    
    var thrown = []
    
    with obj_baddie
    {
        if stateCurrent != BaddieStates.THROWN
            continue
        
        array_push(thrown, id)
        continue
    }
    
    var thrownLength = array_length(thrown)
    
    if thrownLength == 0
    {
        if struct_names_count(thrownSeen) > 0
            thrownSeen = {}
        
        return;
    }
    
    for (var index = 0; index < thrownLength; index++)
    {
        if scr_pizza_thrown_check(thrown[index])
            break
        
        continue
    }
    
    return;
}

/// @param {Id.Instance} baddie
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_thrown_check(baddie)
{
    var key = string(baddie)
    var decision = thrownSeen[$ key]
    var catching = decision == "catch" && state == PizzaStates.CHASE
    
    if place_meeting(x, y, baddie) && !catching
    {
        scr_pizza_thrown_hit(baddie)
        return true
    }
    
    var flyX = baddie.thrownX
    var flyY = baddie.thrownY
    var flySpeed = sqr(flyX) + sqr(flyY)
    
    if flySpeed < 1
        return false
    
    var offsetX = x - baddie.x
    var offsetY = y - baddie.y
    var timeToClosest = (offsetX * flyX + offsetY * flyY) / flySpeed
    
    if timeToClosest < 0 || timeToClosest > thrownReactTicks
        return false
    
    var missX = offsetX - flyX * timeToClosest
    var missY = offsetY - flyY * timeToClosest
    
    if point_distance(0, 0, missX, missY) > thrownHitRadius
        return false
    
    if is_undefined(decision)
    {
        decision = scr_pizza_thrown_decide()
        thrownSeen[$ key] = decision
        catching = decision == "catch" && state == PizzaStates.CHASE
    }
    
    if decision == "dodge" && timeToClosest <= thrownDodgeTicks
    {
        scr_pizza_dodge_start(flyX, flyY, missX, missY)
        return true
    }
    
    if catching && point_distance(x, y, baddie.x, baddie.y) <= thrownCatchRange
    {
        scr_pizza_catch_start(baddie)
        return true
    }
    
    if !catching && timeToClosest <= 1
    {
        scr_pizza_thrown_hit(baddie)
        return true
    }
    
    return false
}

/// @return {String}
/// @self obj_pizzaface
function scr_pizza_thrown_decide()
{
    var aggressionAmount = aggression / max(aggressionMax, 0.001)
    var dodgeChance = lerp(thrownDodgeChance, thrownDodgeChanceFull, aggressionAmount)
    var catchChance = lerp(thrownCatchChance, thrownCatchChanceFull, aggressionAmount)
    
    if state != PizzaStates.CHASE
        catchChance = 0
    
    var hitChance = (1 - dodgeChance - catchChance) * power(thrownHitFalloff, thrownHits)
    hitChance = max(thrownHitChanceMin, hitChance)
    
    var avoidChance = 1 - hitChance
    var avoidTotal = dodgeChance + catchChance
    
    if avoidTotal > 0
    {
        dodgeChance = avoidChance * dodgeChance / avoidTotal
        catchChance = avoidChance * catchChance / avoidTotal
    }
    
    var roll = random(1)
    
    if roll < dodgeChance
        return "dodge"
    
    if roll < dodgeChance + catchChance
        return "catch"
    
    return "hit"
}

/// @param {Id.Instance} baddie
/// @self obj_pizzaface
function scr_pizza_thrown_hit(baddie)
{
    var flyLength = max(point_distance(0, 0, baddie.thrownX, baddie.thrownY), 1)
    var pushX = baddie.thrownX / flyLength
    var pushY = baddie.thrownY / flyLength
    
    baddie.killedFromX = x - pushX * 32
    baddie.killedFromY = y - pushY * 32
    instance_destroy(baddie)
    
    scr_pizza_stun_start(thrownStunTicks, pushX * thrownKnockback, pushY * thrownKnockback)
    return;
}

/// @param {Id.Instance} projectile
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_parried_hit(projectile)
{
    if state == PizzaStates.DOOR
        return false
    
    if state == PizzaStates.RECOVERING
        return false
    
    var flyLength = max(point_distance(0, 0, projectile.velocityX, projectile.velocityY), 1)
    var pushX = projectile.velocityX / flyLength
    var pushY = projectile.velocityY / flyLength
    
    projectile.killedFromX = x - pushX * 32
    projectile.killedFromY = y - pushY * 32
    
    scr_pizza_stun_start(parriedStunTicks, pushX * parriedKnockback, pushY * parriedKnockback)
    return true
}

/// @param {Real} ticks
/// @param {Real} pushX
/// @param {Real} pushY
/// @self obj_pizzaface
function scr_pizza_stun_start(ticks, pushX, pushY)
{
    scr_pizza_abilities_cancel()
    
    thrownHits++
    state = PizzaStates.STUNNED
    stateTimer = ticks
    velocityX = 0
    velocityY = 0
    knockX = pushX
    knockY = pushY - stunPop
    throwEnabled = false
    sprite_index = spr_pizzaface_stun
    image_index = 0
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_hit)
    scr_effect_create("bangeffect", x, y)
    obj_camera.shake(8, 0.4)
    return;
}

/// @param {Real} flyX
/// @param {Real} flyY
/// @param {Real} missX
/// @param {Real} missY
/// @self obj_pizzaface
function scr_pizza_dodge_start(flyX, flyY, missX, missY)
{
    var flyLength = max(point_distance(0, 0, flyX, flyY), 1)
    var sideX = -flyY / flyLength
    var sideY = flyX / flyLength
    var away = 1
    
    if missX * sideX + missY * sideY < 0
        away = -1
    
    scr_pizza_abilities_cancel()
    
    state = PizzaStates.DODGE
    stateTimer = thrownDodgeTime
    velocityX = sideX * away * thrownDodgeSpeed
    velocityY = sideY * away * thrownDodgeSpeed
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_dodge)
    return;
}

/// @param {Id.Instance} baddie
/// @self obj_pizzaface
function scr_pizza_catch_start(baddie)
{
    var flyX = baddie.thrownX
    var flyY = baddie.thrownY
    var offsetX = baddie.x - x
    var offsetY = baddie.y - y
    
    instance_destroy(baddie.boundingBox)
    
    baddie.boundingBox = noone
    baddie.moveAndCollide = false
    baddie.velocityX = 0
    baddie.velocityY = 0
    baddie.swarmOwner = id
    baddie.swarmRoom = room
    baddie.swarmStreamEligible = variable_instance_get(baddie, "__streamEligible")
    baddie.stateCurrent = BaddieStates.PIZZAFACEORBIT
    baddie.sprite_index = baddie.spriteStun
    
    catchBaddie = baddie
    catchTicks = 0
    catchAngle = point_direction(x, y, baddie.x, baddie.y)
    catchStartRadius = point_distance(x, y, baddie.x, baddie.y)
    catchSpin = 1
    
    if offsetY * flyX - offsetX * flyY < 0
        catchSpin = -1
    
    state = PizzaStates.CATCH
    throwEnabled = false
    scr_pizza_throw_cancel()
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_catch)
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_catch_spin)
    obj_camera.shake(3, 0.3)
    return;
}

/// @self obj_pizzaface
function scr_pizza_catch_release()
{
    var baddie = catchBaddie
    var fromX = baddie.x
    var fromY = baddie.y
    var throwDirection = scr_pizza_throw_aim(fromX, fromY)
    var throwX = lengthdir_x(throwSpeed, throwDirection)
    var throwY = lengthdir_y(throwSpeed, throwDirection)
    
    var throwProjectile = instance_create_depth(fromX, fromY, depth + 1, obj_pizzaface_projectile)
    throwProjectile.sprite_index = baddie.spriteDead
    throwProjectile.velocityX = throwX
    throwProjectile.velocityY = throwY
    throwProjectile.scaleX = (throwX < 0) ? 1 : -1
    throwProjectile.killedFromX = x
    throwProjectile.killedFromY = y
    
    instance_destroy(baddie, false)
    
    throwPitch = 1
    scr_pizza_thrown()
    scr_effect_create("bangeffect", fromX, fromY)
    obj_camera.shake(5, 0.4)
    scr_pizza_catch_end()
    return;
}

/// @self obj_pizzaface
function scr_pizza_catch_end()
{
    catchBaddie = noone
    
    if state == PizzaStates.CATCH
        state = PizzaStates.CHASE
    
    throwEnabled = true
    pathTimer = 0
    return;
}


/// @param {Real} force
/// @self obj_pizzaface
function scr_pizza_stun_bump(force)
{
    var strength = abs(force)
    
    if strength < stunBumpSoundMin
        return;
    
    super_sound_oneshot_emitter(emitter, sfx_bumpwall, clamp(0.7 + strength * 0.03, 0.7, 1.1))
    obj_camera.shake(min(strength * 0.4, 5), 0.2)
    return;
}