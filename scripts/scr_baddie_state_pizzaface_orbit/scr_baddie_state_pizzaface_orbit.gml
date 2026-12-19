/// @self obj_baddie
function scr_baddie_state_pizzaface_orbit()
{
    sprite_index = spriteStun
    velocityX = 0
    velocityY = 0
    
    if instance_exists(swarmOwner)
    {
        if array_contains(swarmOwner.swarm, id)
            return;
        
        if swarmOwner.catchBaddie == id
            return;
    }
    
    scr_baddie_pizzaface_drop()
    return;
}

/// @self obj_baddie
function scr_baddie_pizzaface_drop()
{
    visible = true
    persistent = false
    __streamEligible = false
    
    if room == swarmRoom
        __streamEligible = swarmStreamEligible
    
    if scr_solid(x, y)
    {
        scr_effect_create("genericpoof", x, y)
        instance_destroy(id, false)
        return;
    }
    
    moveAndCollide = true
    velocityX = 0
    velocityY = -4
    knockedTimer = 30
    sprite_index = spriteStun
    stateCurrent = BaddieStates.KNOCKED
    return;
}
