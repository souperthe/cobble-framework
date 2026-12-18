
/// @self obj_player
/// @returns {bool}
function scr_player_crouch_can_stand()
{
    mask_index = spr_player_mask
    var blocked = scr_solid(x, y)
    mask_index = spr_player_crouchmask
    
    return !blocked
}