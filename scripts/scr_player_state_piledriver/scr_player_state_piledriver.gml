/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_piledriver_enter(enterMessage)
{
    
    super_sound_oneshot_emitter(emitter, sfx_groundpoundstart)
    
    sprite_index = spriteGet("piledriver")
    image_index = 0
    image_speed = 0.35
    soundGroundPound = super_sound_loop_emitter(emitter, sfx_groundpoundloop)
    audio_sound_gain(soundGroundPound, 0)
    
    pileDriverFallTime = 0
    stepTime = 8
    dir = (velocityX != 0) ? sign(velocityX) : scaleX
    
    if enterMessage == "frommovespeed"
        velocityY = -abs(moveSpeed)
    else if enterMessage == "fromhaul"
        velocityY = min(velocityY, -6)
    
    moveSpeed = max(abs(velocityX), 6)
    return;
}

/// @self obj_player
function scr_player_state_piledriver_exit()
{
    if stateNextEnum == PlayerStates.HITSUN
        return;
    
    audio_stop_sound(soundGroundPound)
    superslamActive = false
    
    scr_player_drop_baddie(0, -5, 100)
    return;
}

/// @self obj_player
function scr_player_state_piledriver_step()
{
    var move = check_input("right", true) - check_input("left", true)
    var airSpeed = 6;
    var accel = 0.5;
    var fallAccel = 0.5;
    
    velocityX = approach(velocityX, move * moveSpeed, 0.5)
    
    if velocityY < 0
    {
        image_speed = 0.35
        return
    }
    
    image_speed = 0.5
    pileDriverFallTime++
    velocityY = min(velocityY + fallAccel, gravMax)
    
    if pileDriverFallTime == 1
        audio_sound_gain(soundGroundPound, 1, 200)
    
    superslamActive = pileDriverFallTime >= 10
    
    stepTime--
    
    if stepTime < 0
    {
        scr_effect_create("cloudeffect", x + irandom_range(-25, 25), y + irandom_range(-10, 35))
        stepTime = 8
    }
    
    if grounded && velocityY > 0 && !place_meeting(x, y + 1, obj_destructible)
    {
        
        if grabbedBaddie != -1 && instance_exists(grabbedBaddie)
        {
            grabbedBaddie.killedFromX = x
            grabbedBaddie.killedFromY = y
            instance_destroy(grabbedBaddie)
        }
        
        grabbedBaddie = -1
        
        var stateMessage = ""
        
        if (pileDriverFallTime >= 10)
            stateMessage = "smash"
        
        stateSwitch(PlayerStates.FREEFALLLAND, stateMessage)
        return
    }
    
    return;
}
