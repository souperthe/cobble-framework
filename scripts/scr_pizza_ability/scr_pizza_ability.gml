/// @param {Function} targetEnter
/// @param {Function} targetEnded
/// @param {Function} targetCheck
/// @param {Real} targetCooldown
function PizzaAbility(targetEnter, targetEnded, targetCheck, targetCooldown) constructor
{
    cooldown = targetCooldown
    cooldownMax = targetCooldown
    
    callbackEnded = targetEnded
    callbackEnter = targetEnter
    callbackCheck = targetCheck
    return;
}