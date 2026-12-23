/// @self obj_player
/// @param {String} enterMessage
function scr_player_state_tumble_enter(enterMessage)
{
    velocityX = (scaleX * moveSpeed)
    var move = check_input("right", true) - check_input("left", true)
    mask_index = spr_player_crouchmask
    
    if enterMessage == "tumblestart"
    {
        moveSpeed = 6
        return
    }
    return;
}

/// @self obj_player
function scr_player_state_tumble_exit()
{
    return;
}

/// @self obj_player
function scr_player_state_tumble_step()
{
    return;
}
