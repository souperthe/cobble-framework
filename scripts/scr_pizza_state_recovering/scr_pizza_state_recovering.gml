/// @self obj_pizzaface
function scr_pizza_state_recovering()
{
    scr_pizza_state_chase()
    
    stateTimer--
    
    recoverFlash = !recoverFlash
    image_alpha = 1
    
    if recoverFlash
        image_alpha = 0.2
    
    if stateTimer > 0
        return;
    
    recoverFlash = false
    image_alpha = 1
    state = PizzaStates.CHASE
    sprite_index = spr_pizzaface
    image_speed = 0.35
    throwEnabled = true
    return;
}
