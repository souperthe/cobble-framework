function scr_baddie_impact_bounce()
{
    with (obj_baddie)
    {
        if !grounded || !is_in_camera(id)
            continue
        
        if stateCurrent == BaddieStates.GRABBED || stateCurrent == BaddieStates.STUN || stateCurrent == BaddieStates.THROWN
            continue
        
        stateCurrent = BaddieStates.KNOCKED
        knockedTimer = max(knockedTimer, 60)
        velocityX = 0
        velocityY = -11
        sprite_index = spriteStun
    }
    
    return
}