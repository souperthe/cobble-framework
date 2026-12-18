///@self obj_pizzaface
function scr_pizza_state_chase()
{
    chaseDistance = scr_pizza_chase()
    
    speedCurrent = point_distance(0, 0, velocityX, velocityY)
    losBlockedTicks = losBlocked ? losBlockedTicks + 1 : 0

    
    return
}