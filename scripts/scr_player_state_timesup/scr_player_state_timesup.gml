/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_timesup_enter(enterMessage)
{
    timesupFalling = false
    if enterMessage == "fall"
    {
        sprite_index = spriteGet("deathend")
        velocityX = random_range(-4, 4)
        velocityY = -8
        grav = 0.5
        timesupFalling = true
        collide = false
        return;
    }
    
    scaleX = 1
    velocityX = 0
    velocityY = 0
    grav = 0
    moveSpeed = 0
    sprite_index = spriteGet("timesup")
    image_index = 0
    image_speed = 0.35
    return;
}

/// @self obj_player
function scr_player_state_timesup_exit()
{
    grav = 0.5
    return;
}

/// @self obj_player
function scr_player_state_timesup_step()
{
    
    if timesupFalling
    {
        return;
    }
    
    var timesupObject = instance_place(x, y, obj_timesup)
    
    if timesupObject
    {
        timesupObject.landed()
        stateSwitch(PlayerStates.TIMESUP, "fall")
        return;
    }
    
    x = 480
    y = 270
    
    if (floor(image_index) == 9)
        image_speed = 0;
    return;
}
