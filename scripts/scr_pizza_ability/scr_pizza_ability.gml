/// @param {String} targetName
/// @param {Function} targetEnter
/// @param {Function} targetEnded
/// @param {Function} targetCheck
/// @param {Function} targetInit
/// @param {Real} targetCooldown
function PizzaAbility(targetName, targetEnter, targetEnded, targetCheck, targetInit, targetCooldown) constructor
{
    
    name = string_lower(targetName)
    
    cooldown = targetCooldown
    
    callbackEnded = targetEnded
    callbackEnter = targetEnter
    callbackCheck = targetCheck
    callbackInit = targetInit
    return;
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_ability_init(ability)
{
    var callback = ability.callbackInit
    callback(ability)
    return;
}

/// @param {String} abilityName
/// @returns {Struct.PizzaAbility}
/// @self obj_pizzaface
function scr_pizza_ability_get(abilityName)
{
    var abilitiesLength = array_length(abilities)
    
    abilityName = string_lower(abilityName)
    
    for (var index = 0; index < abilitiesLength; index++)
    {
        var ability = abilities[index]
        
        if ability.name != abilityName
            continue;
        
        return ability
    }
    
    return undefined
}

/// @param {Struct.PizzaAbility} ability
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_ability_check(ability)
{
    var callback = ability.callbackCheck
    return callback(ability)
}

/// @param {Struct.PizzaAbility} ability
/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_ability_enter(ability)
{
    var callback = ability.callbackEnter
    return callback(ability)
}

/// @param {Struct.PizzaAbility} ability
/// @self obj_pizzaface
function scr_pizza_ability_ended(ability)
{
    var callback = ability.callbackEnded
    callback(ability)
    return;
}

/// @self obj_pizzaface
function scr_pizza_abilities_update()
{
    var count = array_length(abilities)
    
    for (var index = 0; index < count; index++)
    {
        var ability = abilities[index]
        ability.cooldown -= 1

        if leaveSoon
            ability.cooldown = max(ability.cooldown, 1)
    }
    
    if leaveSoon
        return;
    
    for (var index = 0; index < count; index++)
    {
        var ability = abilities[index]
        
        if ability.cooldown > 0 || !scr_pizza_ability_check(ability)
            continue
        scr_pizza_ability_enter(ability)
        return;
    }
    
    return;
}

/// @self obj_pizzaface
function scr_pizza_abilities_cancel()
{
    if state == PizzaStates.SWARM || state == PizzaStates.SWARMWINDUP
    {
        scr_pizza_swarm_release()
        scr_pizza_swarm_end()
    }
    
    if state == PizzaStates.PHASEWINDUP || state == PizzaStates.PHASING
    {
        var ability = scr_pizza_ability_get("phase")
        ability.cooldown = irandom_range(phaseCooldownMin, phaseCooldownMax)
    }
    
    if state == PizzaStates.CATCH
        catchBaddie = noone
    
    scr_pizza_phase_reset()
    scr_pizza_throw_cancel()
    sprite_index = spr_pizzaface
    
    if throwTime <= 0
        throwTime = throwAfterPhase
    
    state = PizzaStates.CHASE
    throwEnabled = true
    pathTimer = 0
    return;
}