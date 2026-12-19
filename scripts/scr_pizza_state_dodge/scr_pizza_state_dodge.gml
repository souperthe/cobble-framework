/// @self obj_pizzaface
function scr_pizza_state_dodge()
{
    velocityX *= 0.85
    velocityY *= 0.85
    
    if !scr_pizza_grid_cell_blocked(x + velocityX, y + velocityY) || scr_pizza_grid_cell_blocked(x, y)
    {
        x += velocityX
        y += velocityY
    }
    else
    {
        velocityX = 0
        velocityY = 0
    }
    
    speedCurrent = point_distance(0, 0, velocityX, velocityY)
    
    stateTimer--
    
    if stateTimer > 0
        return;
    
    state = PizzaStates.CHASE
    pathTimer = 0
    return;
}
