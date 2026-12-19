/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_swarm_init(ability)
{
    swarmDelayMin = 900
    swarmDelayMax = 1500
    swarmRetryDelay = 90
    swarmRadius = 700
    swarmMin = 2
    swarmMax = 8
    swarmWindupTicks = 45
    swarmFreezeTicks = 18
    swarmGatherTicks = 34
    swarmOrbitTicks = 25
    swarmFireInterval = 7
    swarmReadyTicks = 12
    swarmOrbitRadius = 84
    swarmSpinMin = 4
    swarmSpinMax = 14
    swarmYankStagger = 4
    swarmGrabSoundLead = 13
    swarmColor = c_lime
    
    swarmGrabPitchStep = 0.07
    swarmFirePitchStep = 0.04
    swarmLoopPitchMin = 0.85
    swarmLoopPitchMax = 1.15
    
    swarm = []
    swarmAngle = 0
    swarmTicks = 0
    swarmFireTimer = 0
    swarmGatherEnd = 0
    swarmShots = 0
    swarmHeld = false
    swarmCarried = false
    swarmLoopInstance = -4
    return;
}

/// @param {Struct.PizzaAbility} ability
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_swarm_check(ability)
{
    if state != PizzaStates.CHASE
        return false
    
    if scr_pizza_off_screen(x, y)
        return false
    
    return chaseDistance > throwRangeMin && chaseDistance < throwRangeMax
}

/// @param {Struct.PizzaAbility} ability
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_swarm_enter(ability)
{
    var pizzaface = id
    var found = []
    
    with obj_baddie
    {
        if point_distance(x, y, pizzaface.x, pizzaface.y) > pizzaface.swarmRadius
            continue
        
        if !scr_pizza_swarm_eligible(id)
            continue
        
        array_push(found, id)
        continue
    }
    
    if array_length(found) < swarmMin
    {
        ability.cooldown = swarmRetryDelay
        return false
    }
    
    var sortByDistance = method({ fromX: x, fromY: y }, function(first, second)
    {
        return point_distance(fromX, fromY, first.x, first.y) - point_distance(fromX, fromY, second.x, second.y)
    })
    
    array_sort(found, sortByDistance)
    
    if array_length(found) > swarmMax
        array_resize(found, swarmMax)
    
    swarm = found
    state = PizzaStates.SWARMWINDUP
    stateTimer = swarmWindupTicks
    throwEnabled = false
    scr_pizza_throw_cancel()
    ability.cooldown = swarmDelayMax
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_windup)
    obj_camera.shake(3, 0.3)
    return true
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_swarm_exit(ability)
{
    audio_stop_sound(swarmLoopInstance)
    swarmLoopInstance = -4
    
    swarm = []
    swarmHeld = false
    swarmCarried = false
    
    if state == PizzaStates.SWARM || state == PizzaStates.SWARMWINDUP
        state = PizzaStates.CHASE
    
    shakeX = 0
    shakeY = 0
    image_blend = c_white
    throwEnabled = true
    ability.cooldown = irandom_range(swarmDelayMin, swarmDelayMax)
    return;
}

/// @self obj_pizzaface
function scr_pizza_swarm_end()
{
    scr_pizza_ability_ended(scr_pizza_ability_get("swarm"))
    return;
}

/// @param {Id.Instance} baddie
/// @return {Bool}
function scr_pizza_swarm_eligible(baddie)
{
    static busyStates = [
        BaddieStates.THROWN,
        BaddieStates.STUN,
        BaddieStates.GRABBED,
        BaddieStates.LAND,
        BaddieStates.PIZZAFACEORBIT,
        BaddieStates.ESCAPESPAWN
    ]
    
    if !instance_exists(baddie)
        return false
    
    if !baddie.visible
        return false
    
    return !array_contains(busyStates, baddie.stateCurrent)
}

/// @self obj_pizzaface
function scr_pizza_swarm_start()
{
    var grabbed = []
    var swarmLength = array_length(swarm)
    
    for (var index = 0; index < swarmLength; index++)
    {
        var member = swarm[index]
        
        if scr_pizza_swarm_eligible(member)
            array_push(grabbed, member)
        
        continue
    }
    
    swarm = grabbed
    
    var count = array_length(swarm)
    
    if count == 0
    {
        var ability = scr_pizza_ability_get("swarm")
        state = PizzaStates.CHASE
        throwEnabled = true
        ability.cooldown = swarmRetryDelay
        return;
    }
    
    for (var index = 0; index < count; index++)
    {
        var swarmBaddie = swarm[index]
        
        swarmBaddie.swarmSlot = 360 * index / count
        swarmBaddie.swarmDelay = index * swarmYankStagger
        swarmBaddie.swarmTaken = false
        swarmBaddie.swarmLocked = false
        
        continue
    }
    
    state = PizzaStates.SWARM
    swarmTicks = 0
    swarmFireTimer = 0
    swarmShots = 0
    swarmAngle = random(360)
    swarmGatherEnd = (count - 1) * swarmYankStagger + swarmFreezeTicks + swarmGatherTicks
    
    audio_stop_sound(swarmLoopInstance)
    swarmLoopInstance = super_sound_loop_emitter(emitter, sfx_pizzaface_swarm_loop, swarmLoopPitchMin)
    obj_camera.shake(4, 0.3)
    return;
}

/// @param {Id.Instance} baddie
/// @self obj_pizzaface
function scr_pizza_swarm_take(baddie)
{
    instance_destroy(baddie.boundingBox)
    
    baddie.boundingBox = noone
    baddie.moveAndCollide = false
    baddie.velocityX = 0
    baddie.velocityY = 0
    baddie.angle = 0
    baddie.swarmOwner = id
    baddie.swarmTaken = true
    baddie.swarmRoom = room
    baddie.swarmStartX = baddie.x
    baddie.swarmStartY = baddie.y
    baddie.swarmStreamEligible = variable_instance_get(baddie, "__streamEligible")
    baddie.__streamEligible = false
    baddie.persistent = true
    baddie.stateCurrent = BaddieStates.PIZZAFACEORBIT
    baddie.sprite_index = baddie.spriteStun
    
    return;
}

/// @param {Real} index
/// @self obj_pizzaface
function scr_pizza_swarm_fire(index)
{
    var baddie = swarm[index]
    array_delete(swarm, index, 1)
    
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
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_fire, 1 + swarmFirePitchStep * swarmShots)
    swarmShots++
    
    scr_effect_create("bangeffect", fromX, fromY)
    obj_camera.shake(3, 0.2)
    return;
}

/// @self obj_pizzaface
function scr_pizza_swarm_release()
{
    var dropping = swarm
    var droppingLength = array_length(dropping)
    var dropped = false
    
    swarm = []
    audio_stop_sound(swarmLoopInstance)
    swarmLoopInstance = -4
    
    for (var index = 0; index < droppingLength; index++)
    {
        var baddie = dropping[index]
        
        if !instance_exists(baddie)
            continue
        
        if baddie.stateCurrent != BaddieStates.PIZZAFACEORBIT
            continue
        
        with baddie
            scr_baddie_pizzaface_drop()
        
        dropped = true
        continue
    }
    
    if dropped
        super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_drop)
    
    return;
}

/// @self obj_pizzaface
function scr_pizza_swarm_prune()
{
    for (var index = array_length(swarm) - 1; index >= 0; index--)
    {
        if !instance_exists(swarm[index])
            array_delete(swarm, index, 1)
        
        continue
    }
    
    return;
}

/// @self obj_pizzaface
function scr_pizza_swarm_hold()
{
    if state == PizzaStates.SWARMWINDUP
        return;
    
    scr_pizza_swarm_prune()
    
    var count = array_length(swarm)
    
    if count == 0
        return;
    
    swarmAngle += swarmSpinMax * 0.6
    
    var shown = state != PizzaStates.DOOR
    var heldTicks = swarmTicks - swarmFreezeTicks - swarmGatherTicks
    
    for (var index = 0; index < count; index++)
    {
        var swarmBaddie = swarm[index]
        
        if !swarmBaddie.swarmTaken
            continue
        
        var slotAngle = swarmAngle + swarmBaddie.swarmSlot
        
        swarmBaddie.x = x + lengthdir_x(swarmOrbitRadius, slotAngle)
        swarmBaddie.y = y + lengthdir_y(swarmOrbitRadius, slotAngle)
        swarmBaddie.visible = shown
        swarmBaddie.swarmLocked = true
        swarmBaddie.swarmDelay = min(swarmBaddie.swarmDelay, heldTicks)
        
        continue
    }
    
    return;
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_swarm_carry()
{
    if state == PizzaStates.SWARMWINDUP
    {
        var ability = scr_pizza_ability_get("swarm")
        swarm = []
        ability.cooldown = swarmRetryDelay
        return false
    }
    
    if state != PizzaStates.SWARM
        return false
    
    scr_pizza_swarm_prune()
    
    if array_length(swarm) > 0
        return true
    
    scr_pizza_swarm_end()
    return false
}

/// @self obj_pizzaface
function scr_pizza_swarm_resume()
{
    if !swarmCarried
        return;
    
    swarmCarried = false
    scr_pizza_swarm_prune()
    
    if array_length(swarm) == 0
    {
        scr_pizza_swarm_end()
        return;
    }
    
    state = PizzaStates.SWARM
    swarmHeld = true
    return;
}
