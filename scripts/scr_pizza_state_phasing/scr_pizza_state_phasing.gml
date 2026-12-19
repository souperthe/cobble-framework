/// @self obj_pizzaface
function scr_pizza_state_phasing()
{
    var targetX = playerTarget.x
    var targetY = playerTarget.y
    var distance = point_distance(x, y, targetX, targetY)
    var distanceVelocity = point_distance(0, 0, velocityX, velocityY)
    var speedTarget = scr_pizza_rubber_speed(distance)
    
    var directionX = (targetX - x) / max(distance, 1)
    var directionY = (targetY - y) / max(distance, 1)
    
    velocityX = lerp(velocityX, directionX * speedTarget, phaseSteer)
    velocityY = lerp(velocityY, directionY * speedTarget, phaseSteer)
    x += velocityX
    y += velocityY
    speedCurrent = point_distance(0, 0, velocityX, velocityY)
    
    var phaseSwitch = ((stateTimer div 3) mod 2)
    
    image_blend = phaseColor
    image_alpha = 0.45 + 0.15 * phaseSwitch
    
    stateTimer--
    
    if stateTimer > 0
        return;
    
    phaseReachTimer--
    
    if phaseReachTimer > 0
        return;
    
    phaseReachTimer = phaseReachCheckTicks
    
    if !scr_pizza_phase_can_exit()
        return;
    
    scr_pizza_state_phasing_exit()
    scr_pizza_player_catch()
    return;
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_phase_clearance_blocked()
{
    var clearance = phaseExitClearance
    
    for (var offsetY = -1; offsetY <= 1; offsetY++)
    {
        for (var offsetX = -1; offsetX <= 1; offsetX++)
        {
            if scr_pizza_grid_cell_blocked(x + offsetX * clearance, y + offsetY * clearance)
                return true
            
            continue
        }
        
        continue
    }
    
    return false
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_phase_route_open()
{
    if x < 0 
        return false
    
    if y < 0
        return false
    
    if x > room_width
        return false
    
    if y > room_height
        return false
    
    if scr_pizza_phase_clearance_blocked()
        return false
    
    var targetX = playerTarget.x
    var targetY = playerTarget.y
    
    if scr_pizza_grid_line_clear(x, y, targetX, targetY)
        return true
    
    var target = scr_pizza_grid_nearest_open(targetX, targetY)
    
    if target == undefined
        return false
    
    return mp_grid_path(grid, gridPath, x, y, target[0], target[1], true)
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_phase_can_exit()
{
    if grid == -1
        return true
    
    if scr_pizza_phase_route_open()
        return true
    
    if current_time - gridBuiltTime < 500
        return false
    
    scr_pizza_grid_build()
    return scr_pizza_phase_route_open()
}

/// @self obj_pizzaface
function scr_pizza_state_phasing_enter(ticks)
{
    obj_camera.shake(5, 0.3)
    
    state = PizzaStates.PHASING
    stateTimer = ticks
    phaseReachTimer = 0
    phaseOutTimer = 0
    
    image_blend = phaseColor
    image_alpha = phaseAlpha
    
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_phasing_enter)
    audio_stop_sound(phaseLoopInstance)
    phaseLoopInstance = super_sound_loop_emitter(emitter, sfx_pizzaface_phasing_loop)
    return;
}

/// @self obj_pizzaface
function scr_pizza_state_phasing_exit()
{
    var ability = scr_pizza_ability_get("phase")
    
    ability.cooldown = irandom_range(phaseCooldownMin, phaseCooldownMax)
    
    state = PizzaStates.CHASE
    throwEnabled = true
    throwTime = throwAfterPhase
    
    pathTimer = 0
    pathPoints = []
    pathSpeed = speedCurrent
    losBlockedTicks = 0
    
    audio_stop_sound(phaseLoopInstance)
    phaseLoopInstance = -4
    
    if audio_is_playing(soundMoving)
        audio_sound_pitch(soundMoving, 1)
    
    phaseOutTimer = phaseOutTicks
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_phasing_exit)
    scr_effect_create("genericpoof", x, y)
    return;
}

/// @self obj_pizzaface
function scr_pizza_phase_out_update()
{
    if phaseOutTimer <= 0
        return;
    
    phaseOutTimer--
    
    var amount = phaseOutTimer / phaseOutTicks
    image_alpha = lerp(1, phaseAlpha, amount)
    image_blend = merge_color(c_white, phaseColor, amount)
    return;
}

/// @self obj_pizzaface
function scr_pizza_phase_reset()
{
    audio_stop_sound(phaseLoopInstance)
    phaseLoopInstance = -4
    
    if audio_is_playing(soundMoving)
        audio_sound_pitch(soundMoving, 1)
    
    phaseOutTimer = 0
    shakeX = 0
    shakeY = 0
    image_blend = c_white
    image_alpha = 1
    return;
}


/// @return {Struct|Undefined}
/// @self obj_pizzaface
function scr_pizza_phase_carry()
{
    switch state
    {
        case PizzaStates.PHASEWINDUP:
            return { state: state, timer: max(stateTimer, 10) }
        
        case PizzaStates.PHASING:
            return { state: state, timer: max(stateTimer, 45) }
    }
    
    return undefined
}

/// @self obj_pizzaface
function scr_pizza_phase_resume()
{
    if is_undefined(phaseCarried)
        return;
    
    var resume = phaseCarried
    phaseCarried = undefined
    
    if resume.state == PizzaStates.PHASEWINDUP
    {
        state = PizzaStates.PHASEWINDUP
        stateTimer = resume.timer
        super_sound_oneshot_emitter(emitter, sfx_pizzaface_phasing_windup)
        return;
    }
    
    scr_pizza_state_phasing_enter(resume.timer)
    return;
}