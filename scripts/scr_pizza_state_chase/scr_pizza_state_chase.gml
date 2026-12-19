///@self obj_pizzaface
function scr_pizza_state_chase()
{
    chaseDistance = scr_pizza_chase()
    
    speedCurrent = point_distance(0, 0, velocityX, velocityY)
    losBlockedTicks = losBlocked ? losBlockedTicks + 1 : 0
    
    if state == PizzaStates.CHASE
        scr_pizza_phase_out_update()

    scr_pizza_player_catch()
    return
}