/// @self obj_pizzaface
function scr_pizza_state_catch()
{
    scr_pizza_state_chase()
    
    if !instance_exists(catchBaddie)
    {
        scr_pizza_catch_end()
        return;
    }
    
    catchTicks++
    
    var progress = min(1, catchTicks / catchOrbitTicks)
    var angle = catchAngle + catchSpin * 360 * progress
    var radius = lerp(catchStartRadius, catchOrbitRadius, min(1, progress * 3))
    
    catchBaddie.x = x + lengthdir_x(radius, angle)
    catchBaddie.y = y + lengthdir_y(radius, angle)
    catchBaddie.scaleX = 1
    
    if playerTarget.x < catchBaddie.x
        catchBaddie.scaleX = -1
    
    catchBaddie.image_xscale = catchBaddie.scaleX
    
    if catchTicks < catchOrbitTicks
        return;
    
    scr_pizza_catch_release()
    scr_pizza_player_catch()
    return;
}
