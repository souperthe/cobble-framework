/// @self obj_baddie
function scr_baddie_state_grabbed()
{
    sprite_index = spriteGrabbed
    velocityX = 0
    velocityY = 0
    
    scr_baddie_grabbed_follow()
    return
}

/// @self obj_baddie
/// Called again from the player's End Step after it has moved, so the baddie never trails a frame behind
function scr_baddie_grabbed_follow()
{
    static grabbedYOffset = [0, 10, 20, 30, 35]
    static pileDriverOffsetX = [10, 5, 0, -5, -10, -5, 0, 5]
    static pileDriverFrontFrame = 5
    
    if !instance_exists(grabbedBy) || grabbedBy.grabbedBaddie != id
    {
        stateCurrent = BaddieStates.STAGGERED
        staggeredTimer = 100
        invincibleTimer = 30
        velocityY = -5
        sprite_index = spriteStun
        depth = grabbedDepth
        return
    }
    
    if grabbedBy.stateCurrentEnum == PlayerStates.FINISHINGBLOW
    {
        x = grabbedBy.x + (grabbedBy.scaleX * 60);
        y = grabbedBy.y - 10
        return
    }
    
    if grabbedBy.stateCurrentEnum == PlayerStates.HITSUN
        return;
    
    scaleX = grabbedBy.scaleX
    
    if grabbedBy.stateCurrentEnum == PlayerStates.PILEDRIVER
    {
        var pileDriverFrame = floor(grabbedBy.image_index) mod array_length(pileDriverOffsetX)
        
        x = grabbedBy.x + (grabbedBy.scaleX * pileDriverOffsetX[pileDriverFrame])
        y = grabbedBy.y
        
        if pileDriverFrame < pileDriverFrontFrame
            depth = grabbedBy.depth + 1
        else
            depth = grabbedBy.depth - 1
        
        return
    }
    
    x = grabbedBy.x
    y = grabbedBy.y - 40
    
    if grabbedBy.sprite_index == grabbedBy.spriteGet("haulingstart")
    {
        var haulFrame = floor(grabbedBy.image_index)
        
        if haulFrame < array_length(grabbedYOffset)
            y = grabbedBy.y - grabbedYOffset[haulFrame]
    }
    
    return
}