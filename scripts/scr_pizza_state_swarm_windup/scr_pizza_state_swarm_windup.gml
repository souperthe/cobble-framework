/// @self obj_pizzaface
function scr_pizza_state_swarm_windup()
{
    scr_pizza_state_chase()
    
    var urgency = 1 - stateTimer / swarmWindupTicks
    var shake = lerp(1, 3, urgency)
    shakeX = random_range(-shake, shake)
    shakeY = random_range(-shake, shake)
    
    var flashRate = 4
    
    if urgency > 0.6
        flashRate = 2
    
    var flashColor = c_white
    var flashSwitch = (stateTimer div flashRate) mod 2
    
    if flashSwitch == 0
        flashColor = swarmColor
    
    image_blend = flashColor
    
    stateTimer--
    
    if stateTimer > 0
        return;
    
    shakeX = 0
    shakeY = 0
    image_blend = c_white
    scr_pizza_swarm_start()
    scr_pizza_player_catch()
    return;
}
