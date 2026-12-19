/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_parry_enter(enterMessage)
{
    return;
}

/// @self obj_player
function scr_player_state_parry_exit()
{
    return;
}

/// @self obj_player
function scr_player_state_parry_step()
{
    
    if (image_index > image_number - 1)
	{
        stateSwitch(PlayerStates.NORMAL)
        return;
	}
    
    velocityX = -scaleX * moveSpeed;
    
    if moveSpeed > 0
		moveSpeed -= 0.5
    
    image_speed = 0.5
    return;
}
