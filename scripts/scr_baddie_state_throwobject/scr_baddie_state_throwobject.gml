/// @self obj_baddie
function scr_baddie_state_throwobject()
{
    velocityX = 0
    
    if is_sprite_finished()
    {
        stateCurrent = BaddieStates.WALK
        sprite_index = spriteWalk
    }
    
    if (!grounded && velocityX < 0)
    {
        velocityX += 0.1
    }
    else if (!grounded && velocityX > 0)
    {
        velocityX -= 0.1
    }
    
    return
}