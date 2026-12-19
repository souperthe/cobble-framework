/// @self obj_pizzaface
function scr_pizza_state_swarm()
{
    scr_pizza_state_chase()
    scr_pizza_swarm_update()
    scr_pizza_player_catch()
    return;
}

/// @self obj_pizzaface
function scr_pizza_swarm_update()
{
    swarmTicks++
    scr_pizza_swarm_prune()
    
    if array_length(swarm) == 0
    {
        scr_pizza_swarm_end()
        return;
    }
    
    var spinUp = min(1, swarmTicks / max(swarmGatherEnd, 1))
    var spin = lerp(swarmSpinMin, swarmSpinMax, spinUp)
    swarmAngle += spin
    
    if audio_is_playing(swarmLoopInstance)
        audio_sound_pitch(swarmLoopInstance, lerp(swarmLoopPitchMin, swarmLoopPitchMax, spinUp))
    
    var ticks = swarmTicks
    var playerX = playerTarget.x
    var grabSoundTick = swarmFreezeTicks + max(1, swarmGatherTicks - swarmGrabSoundLead)
    
    for (var index = array_length(swarm) - 1; index >= 0; index--)
    {
        var member = swarm[index]
        
        if member.swarmTaken
            continue
        
        if ticks <= member.swarmDelay
            continue
        
        if scr_pizza_swarm_eligible(member)
            scr_pizza_swarm_take(member)
        else
            array_delete(swarm, index, 1)
        
        continue
    }
    
    var count = array_length(swarm)
    
    if count == 0
    {
        scr_pizza_swarm_end()
        return;
    }
    
    for (var index = 0; index < count; index++)
    {
        var swarmBaddie = swarm[index]
        
        if !swarmBaddie.swarmTaken
            continue
        
        var held = ticks - swarmBaddie.swarmDelay
        var order = swarmBaddie.swarmDelay / max(swarmYankStagger, 1)
        
        swarmBaddie.visible = true
        
        if held <= swarmFreezeTicks
        {
            var shake = lerp(1, 4, held / swarmFreezeTicks)
            swarmBaddie.x = swarmBaddie.swarmStartX + random_range(-shake, shake)
            swarmBaddie.y = swarmBaddie.swarmStartY + random_range(-shake, shake)
        }
        else
        {
            var gather = clamp((held - swarmFreezeTicks) / swarmGatherTicks, 0, 1)
            var ease = gather * gather
            var slotAngle = swarmAngle + swarmBaddie.swarmSlot
            var targetX = x + lengthdir_x(swarmOrbitRadius, slotAngle)
            var targetY = y + lengthdir_y(swarmOrbitRadius, slotAngle)
            
            swarmBaddie.x = lerp(swarmBaddie.swarmStartX, targetX, ease)
            swarmBaddie.y = lerp(swarmBaddie.swarmStartY, targetY, ease)
            
            if held == grabSoundTick
                super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_grab, 1 + swarmGrabPitchStep * order)
            
            if gather >= 1 && !swarmBaddie.swarmLocked
            {
                swarmBaddie.swarmLocked = true
                obj_camera.shake(1, 0.1)
            }
        }
        
        swarmBaddie.scaleX = 1
        
        if playerX < swarmBaddie.x
            swarmBaddie.scaleX = -1
        
        swarmBaddie.image_xscale = swarmBaddie.scaleX
        continue
    }
    
    var fireStart = swarmGatherEnd + swarmOrbitTicks
    
    if swarmTicks == fireStart - swarmReadyTicks
        super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_ready)
    
    if swarmTicks < fireStart
        return;
    
    if leaveSoon
    {
        swarmHeld = true
        return;
    }
    
    if swarmHeld
    {
        swarmHeld = false
        swarmFireTimer = swarmReadyTicks
        super_sound_oneshot_emitter(emitter, sfx_pizzaface_swarm_ready)
        return;
    }
    
    swarmFireTimer--
    
    if swarmFireTimer > 0
        return;
    
    swarmFireTimer = swarmFireInterval
    
    var best = -1
    var bestDistance = infinity
    
    for (var index = 0; index < count; index++)
    {
        var member = swarm[index]
        
        if !member.swarmLocked
            continue
        
        var distance = point_distance(member.x, member.y, playerTarget.x, playerTarget.y)
        
        if distance < bestDistance
        {
            best = index
            bestDistance = distance
        }
        
        continue
    }
    
    if best == -1
    {
        swarmFireTimer = 0
        return;
    }
    
    scr_pizza_swarm_fire(best)
    
    if array_length(swarm) == 0
        scr_pizza_swarm_end()
    
    return;
}
