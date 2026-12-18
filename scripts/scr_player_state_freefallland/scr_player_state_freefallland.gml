/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_freefallland_enter(enterMessage)
{
    image_speed = 0.35
    velocityY = 0
    velocityX = 0
    moveSpeed = 0
    
    obj_camera.shake(8, 1)
    scr_baddie_impact_bounce()
    
    
    if sprite_index == spriteGet("poundcancel1")
        sprite_index = spriteGet("poundcancel2")
    else if sprite_index == spriteGet("piledriver")
    {
        sprite_index = spriteGet("piledriverland")
        scr_effect_create("bangeffect", x, y + 35, scaleX)
        scr_effect_create("land", x, y, scaleX)
    }
    else
        sprite_index = spriteGet("bodyslamland")
    
    image_index = 0
    super_sound_oneshot_emitter(emitter, sfx_groundpound)
    
    if enterMessage != "smash"
        return;
    
    obj_camera.shake(12, 1)
    
    with (obj_baddie)
    {
        
        if !grounded || !is_in_camera(id)
            continue
        
        if stateCurrent == BaddieStates.GRABBED || stateCurrent == BaddieStates.STUN || stateCurrent == BaddieStates.THROWN
            continue
        
        stateCurrent = BaddieStates.STAGGERED
        staggeredTimer = max(staggeredTimer, 60)
        velocityX = 0
        velocityY = -11
        sprite_index = spriteStun
    }
    
    return;
}

/// @self obj_player
function scr_player_state_freefallland_exit()
{
    return;
}

/// @self obj_player
function scr_player_state_freefallland_step()
{
    
    if !is_sprite_finished()
        return
    
    if sprite_index == spriteGet("piledriverland")
    {
        velocityY = -6
        jumpStop = true
        stateSwitch(PlayerStates.JUMP)
        return
    }
    
    sprite_index = spriteGet("facehurtup")
    stateSwitch(PlayerStates.NORMAL, "fromsprite")
    return;
}
