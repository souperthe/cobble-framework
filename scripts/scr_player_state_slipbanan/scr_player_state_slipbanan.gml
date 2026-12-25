/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_slipbanan_enter(enterMessage)
{
    if enterMessage == "frombanan"
    {
        super_sound_oneshot_emitter(emitter, sfx_bananaslip)
        sprite_index = spriteGet("slipbanan1")
        velocityY = -11
        
        moveSpeed += 2
        
        if (moveSpeed > 14)
            moveSpeed = 14
        
        velocityX = moveSpeed * scaleX
        image_index = 0
    }
    return;
}

/// @self obj_player
function scr_player_state_slipbanan_exit()
{
    return;
}

/// @self obj_player
function scr_player_state_slipbanan_step()
{
    velocityX = scaleX * moveSpeed
    var slipbump = [sfx_slipnslide1, sfx_slipnslide2, sfx_slipnslide3, sfx_slipnslide4, sfx_slipnslide5, sfx_slipnslide6, sfx_slipnslide7, sfx_slipnslide8]
    var slipend = [sfx_slipnslideend, sfx_slipnslideend2, sfx_slipnslideend3]
    var slopeAccel = 0.25
    var slopeDeccel = 0.75
    
    if (grounded)
        moveSpeed = approach(moveSpeed, 0, 0.5)
    
    if (is_sprite_finished() && sprite_index != spriteGet("rockethitwall"))
        image_speed = 0
    else 
    	image_speed = 0.35
    
    if (sprite_index = spriteGet("slipbanan2"))
    {
        scr_player_apply_slope_momentum(slopeAccel, slopeDeccel)
        
        if (!grounded)
        {
            super_sound_oneshot_emitter(emitter, sfx_bananaslip)
            sprite_index = spriteGet("slipbanan1")
            image_index = 3
        }
    }
    
    if (grounded && velocityY > -1 && sprite_index != spriteGet("slipbanan2") && !place_meeting(x, y + 1, obj_metalblock) && !place_meeting(x, y + 1, obj_destructible))
    {
        if (sprite_index = spriteGet("rockethitwall"))
        {
            super_sound_oneshot_emitter_list(emitter, slipend)
            sprite_index = spriteGet("slipbanan2")
            image_index = 0
            image_speed = 0.35
        }
        else
        {
            super_sound_oneshot_emitter_list(emitter, slipbump)
            velocityY = -6
            moveSpeed = approach(moveSpeed, 0, 3)
            sprite_index = spriteGet("rockethitwall")
            scr_effect_create("bangeffect", x, y + 43)
        }
    }
    
    if (sprite_index == spriteGet("slipbanan2"))
    {
        if (is_sprite_finished() && abs(velocityX) <= 2)
            stateSwitch(PlayerStates.NORMAL, "fromsprite")
    }
    
    if (scr_solid(x + scaleX, y) && !scr_slope() && (scr_solid_slope(x + sign(velocityX), y) || place_meeting(x + sign(velocityX), y, obj_solid)) && !place_meeting(x + sign(velocityX), y, obj_destructible))
    {
        super_sound_oneshot_emitter_list(emitter, slipbump)
        
        if (sprite_index == spriteGet("slipbanan1"))
            moveSpeed = approach(moveSpeed, 0, 3)
        
        sprite_index = spriteGet("rockethitwall")
        scr_effect_create("bangeffect", x + 30, y)
        scaleX *= -1
        sleep(1)
    }
    
    if (sprite_index != spriteGet("slipbanan2") && scr_solid(x, y))
        stateSwitch(PlayerStates.CROUCH)
    
    return;
}
