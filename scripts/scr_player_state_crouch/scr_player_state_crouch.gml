/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_crouch_enter(enterMessage)
{
    mask_index = spr_player_crouchmask
    moveSpeed = 0
    image_index = 0
    
    if !grounded
    {
        sprite_index = spriteGet("crouchfall")
        image_speed = 0.35
        return
    }
    
    sprite_index = spriteGet("couchstart")
    image_speed = 0.45
    return;
}

/// @self obj_player
function scr_player_state_crouch_exit()
{
    mask_index = spr_player_mask
    return;
}

/// @self obj_player
/// @returns {bool}
function scr_player_crouch_can_stand()
{
    mask_index = spr_player_mask
    var blocked = scr_solid(x, y)
    mask_index = spr_player_crouchmask
    
    return !blocked
}

/// @self obj_player
function scr_player_state_crouch_step()
{
    static spriteCrouchStart = spriteGet("couchstart")
    static spriteCrouchJump = spriteGet("crouchjump")
    static spriteCrouchFall = spriteGet("crouchfall")
    var move = check_input("right", true) - check_input("left", true)
    var crawlSpeed = 4;
    var crouchJumpSpeed = -8;
    
    velocityX = move * crawlSpeed
    
    if move != 0
        scaleX = move
    
    if !grounded
    {
        image_speed = 0.35
        
        if sprite_index != spriteCrouchJump
            sprite_index = spriteCrouchFall
        else if is_sprite_finished()
            sprite_index = spriteCrouchFall
        
        scr_player_jump_stop()
        return
    }
    
    if sprite_index == spriteCrouchJump || sprite_index == spriteCrouchFall
    {
        super_sound_oneshot_emitter(emitter, sfx_step, random_pitch())
        sprite_index = spriteCrouchStart
        image_index = 0
    }
    
    if check_input("jump", false) && jumpAllow
    {
        sprite_index = spriteCrouchJump
        image_index = 0
        image_speed = 0.35
        velocityY = crouchJumpSpeed
        jumpStop = false
        super_sound_oneshot_emitter(emitter, sfx_jump)
        scr_effect_create("jump", x, y, scaleX)
        return
    }
    
    if !check_input("down", true) && scr_player_crouch_can_stand()
    {
        stateSwitch(PlayerStates.NORMAL)
        return
    }
    
    image_speed = 0.45
    
    if move != 0
        sprite_index = spriteGet("crawl")
    else if sprite_index != spriteCrouchStart || is_sprite_finished()
        sprite_index = spriteGet("crouch")
    
    return;
}
