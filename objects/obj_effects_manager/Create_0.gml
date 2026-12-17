effectsActive = []
effectsLibrary = scr_effects_get()


effectFunctionLoop = function(targetFunction)
{
    
    for (var index = 0; index < array_length(effectsActive); index++)
    {
        var effect = array_get(effectsActive, index)
        
        targetFunction(effect)
        continue
    }
    
    return
}

effectStepAll = function()
{
    for (var index = array_length(effectsActive) - 1; index >= 0; index--)
        effectStep(effectsActive[index], index)
    
    return
}

/// @param {Struct.Effect} effect
/// @param {Real} effectIndex
effectStep = function(effect, effectIndex)
{
    var spriteNumber = sprite_get_number(effect.spriteIndex)
    var spriteFrameFloored = floor(effect.spriteFrame)
    
    if spriteFrameFloored >= spriteNumber - 1 && !effect.loops && !effect.persistent
    {
        array_delete(effectsActive, effectIndex, 1)
    }
    else {
        
        if !(effect.persistent && spriteFrameFloored >= spriteNumber - 1)
            effect.spriteFrame += effect.spriteSpeed
            
        
    }
    return
}

/// @param {Struct.Effect} effect
effectDraw = function(effect)
{
    var depthOld = depth
    
    gpu_set_depth(effect.depth)
    
    draw_sprite_ext(effect.spriteIndex, effect.spriteFrame, effect.x, effect.y, effect.scaleX, effect.scaleY, 0, c_white, 1)
    
    gpu_set_depth(depthOld)
    return
}

/// @param {Struct.Effect} effect
effectDelete = function(effect)
{
    var effectIndex = array_get_index(effectsActive, effect)
    array_delete(effectsActive, effectIndex, 1)
    
    delete effect
    return
}