/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_phase_init(ability)
{
    phaseCooldownMin = 420
    phaseCooldownMax = 660
    phaseBlockedTicks = 40
    phaseStuckTicks = 120
    phaseWindupTicks = 35
    phaseTicks = 300
    phaseTicksMax = 900
    phaseReachCheckTicks = 8
    phaseReachTimer = 0
    phaseOutTimer = 0
    phaseAlpha = 0.55
    phaseExitClearance = 24
    phaseSteer = 0.25
    phaseOutTicks = 28
    
    phaseAmbushDistance = 220
    phaseAmbushReactTicks = 30
    phaseAmbushDistanceMax = 640
    phaseAmbushLead = 30
    phaseAmbushSettle = 120
    phaseAmbushReached = 64
    phaseAmbushWaitMax = 60
    phaseEndMinDistance = 160
    phaseDetour = 1.25
    phaseDetourMin = 128
    phaseRangeMax = 900
    phaseColor = make_color_rgb(170, 70, 255)
    
    phaseLoopInstance = -4
    phaseCarried = undefined

    return
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_phase_check(ability)
{
    if state != PizzaStates.CHASE
        return false
    
    var detour = !following || (detourLength > chaseDistance * phaseDetour && detourLength - chaseDistance > phaseDetourMin)
    var wantsPhase = (losBlockedTicks >= phaseBlockedTicks && detour) || losBlockedTicks >= phaseStuckTicks
    
    return wantsPhase && chaseDistance < phaseRangeMax
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_phase_enter(ability)
{
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_phasing_windup)
    state = PizzaStates.PHASEWINDUP
    stateTimer = phaseWindupTicks
    throwEnabled = false
    scr_pizza_throw_cancel()
    obj_camera.shake(3, 0.3)
    ability.cooldown = 1500
    return true
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_phase_exit(ability)
{
    return
}