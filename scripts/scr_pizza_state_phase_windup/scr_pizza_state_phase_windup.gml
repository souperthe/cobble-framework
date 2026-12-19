/// @self obj_pizzaface
function scr_pizza_state_phase_exit_early()
{
    var ability = scr_pizza_ability_get("phase")
    
    ability.cooldown = leaveRetryDelay
    
    shakeX = 0
    shakeY = 0
    image_blend = c_white
    image_alpha = 1
    throwEnabled = true
    state = PizzaStates.CHASE
    return
}

/// @self obj_pizzaface
function scr_pizza_state_phase_windup()
{
    
    scr_pizza_state_chase()
    
    if leaveSoon
    {
        scr_pizza_state_phase_exit_early()
        return;
    }
    
    var urgency = 1 - stateTimer / phaseWindupTicks
    var shake = lerp(1, 4, urgency)
    shakeX = random_range(-shake, shake)
    shakeY = random_range(-shake, shake)
    
    var flashRate = 4
    
    if urgency > 0.6
        flashRate = 2
    
    var flashColor = c_white
    var flashSwitch = (stateTimer div flashRate) mod 2
    
    if flashSwitch == 0
        flashColor = phaseColor
    
    image_blend = flashColor
    image_alpha = lerp(1, phaseAlpha, urgency)
    
    stateTimer--
    
    if stateTimer > 0
        return;
    
    shakeX = 0
    shakeY = 0
    scr_pizza_state_phasing_enter(phaseTicks)
    return;
}