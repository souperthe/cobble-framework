///@self obj_pizzaface
function scr_pizza_state_door()
{
    
    if image_alpha <= 1
    {
        image_alpha += 0.01
        return;
    }
    
    state = PizzaStates.CHASE
    scr_pizza_phase_resume()

    return
}