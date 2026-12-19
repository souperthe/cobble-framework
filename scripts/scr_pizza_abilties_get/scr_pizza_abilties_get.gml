
/// @param {String} abilityName
/// @param {Real} abilityCooldown
/// @return {<Struct.PizzaAbility>}
function scr_pizza_ability_make(abilityName, abilityCooldown)
{
    var pathPrefex = string("scr_pizza_{0}", abilityName)
    var pathEnter = pathPrefex + "_enter"
    var pathExit = pathPrefex + "_exit"
    var pathCheck = pathPrefex + "_check"
    var pathInit = pathPrefex + "_init"
    
    var scriptEnter = asset_get_index(pathEnter)
    var scriptExit = asset_get_index(pathExit)
    var scriptCheck = asset_get_index(pathCheck)
    var scriptInit = asset_get_index(pathInit)
    
    
    return new PizzaAbility(abilityName, scriptEnter, scriptExit, scriptCheck, scriptInit, abilityCooldown);
}

/// @self obj_pizzaface
/// @return {Array<Struct.PizzaAbility>}
function scr_pizza_abilities_get()
{
    
    var abilityPhase = scr_pizza_ability_make("phase", 240)
    var abilitySwarm = scr_pizza_ability_make("swarm", 900)

    return [abilityPhase, abilitySwarm]
}