/// @self obj_baddie
function scr_baddie_state_knocked()
{
    
    if grounded
        velocityX = approach(velocityX, 0, 1)
    
    knockedTimer--
    
    if knockedTimer < 0
        stateCurrent = stateNormal

    return
}