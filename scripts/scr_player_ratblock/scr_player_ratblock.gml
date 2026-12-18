/// @self obj_player
function scr_player_ratblock()
{
    
    if !scr_player_can_break_ratblock()
        return;
    
    if distance_to_object(obj_ratblock) > 600
        return;
    
    scr_player_break_at(x + velocityX, y)
    scr_player_break_at(x + scaleX, y)
    return;
}
