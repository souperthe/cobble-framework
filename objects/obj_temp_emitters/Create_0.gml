tempEmitters = []

tempEmitterLoop = function(targetFunction)
{
    
    for (var index = array_length(tempEmitters) - 1; index >= 0; index--)
    {
        var tempEmitter = tempEmitters[index]
        
        targetFunction(tempEmitter, index)
        continue
    }
    
    return
}


tempEmitterRoomStart = function(tempEmitter, tempEmitterIndex)
{
    audio_emitter_free(tempEmitter.emitter)
    array_delete(tempEmitters, tempEmitterIndex, 1)
    return
}

tempEmitterStep = function(tempEmitter, tempEmitterIndex)
{
    var soundPlaying = audio_is_playing(tempEmitter.sound)
    
    if tempEmitter.global
        audio_emitter_position(tempEmitter.emitter, obj_camera.centerX, obj_camera.centerY, 0)
    
    if soundPlaying
    {
        return
    }
    
    audio_emitter_free(tempEmitter.emitter)
    array_delete(tempEmitters, tempEmitterIndex, 1)
    return
}