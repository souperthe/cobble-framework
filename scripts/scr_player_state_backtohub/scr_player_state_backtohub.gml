/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_backtohub_enter(enterMessage)
{
    velocityX = 0
    velocityY = 0
    moveSpeed = 0
    moveAndCollide = false
    image_speed = 0
    
    backToHubPhase = "waiting"
    backToHubBounceVelocity = 0
    backToHubGetupTime = 0
    drawOffsetY = 0
    return;
}

/// @self obj_player
function scr_player_state_backtohub_exit()
{
    drawOffsetY = 0
    moveAndCollide = true
    return;
}

/// @self obj_player
function scr_player_state_backtohub_step()
{
    var fallSpeed = 20
    var bounceSpeed = -14
    var bounceGravity = 0.5
    var getupTime = 25
    
    velocityX = 0
    velocityY = 0
    global.comboTimePause = 1
    
    switch backToHubPhase
    {
        case "waiting":
            return;
        
        case "falling":
            drawOffsetY = min(drawOffsetY + fallSpeed, 0)
            
            if drawOffsetY < 0
                return;
            
            super_sound_oneshot_emitter(emitter, sfx_groundpound)
            scr_effect_create("land", x, y, scaleX)
            scr_effect_create("bangeffect", x, y + 39, scaleX)
            obj_camera.shake(3, 0.3)
            
            sprite_index = spriteGet("rockethitwall")
            image_index = 0
            backToHubBounceVelocity = bounceSpeed
            backToHubPhase = "bouncing"
            return;
        
        case "bouncing":
            drawOffsetY += backToHubBounceVelocity
            backToHubBounceVelocity += bounceGravity
            
            if drawOffsetY < 0 || backToHubBounceVelocity <= 0
                return;
            
            drawOffsetY = 0
            sprite_index = spriteGet("slipbanan2")
            image_index = 0
            backToHubGetupTime = getupTime
            backToHubPhase = "gettingup"
            return;
        
        case "gettingup":
            
            if !is_sprite_finished()
                return;
            
            image_index = image_number - 1
            backToHubGetupTime--
            
            if backToHubGetupTime > 0
                return;
            
            stateSwitch(PlayerStates.NORMAL)
            return;
    }
    
    return;
}
