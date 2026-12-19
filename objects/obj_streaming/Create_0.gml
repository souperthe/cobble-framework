streamingEnabled = true

streamMarginActive = 320
streamMarginDeactivate = 640

streamSleeping = [] 
streamLookup = {}

streamGraceStart = 30
streamGraceTicks = 0 
streamRoom = -1

streamKeep = [obj_object_cage, obj_ratblock, obj_secretportal_exit, obj_lapportal_exit, obj_ghostcollectibles, obj_minipillar, obj_timesup]

/// @param {Id.Instance} object
/// @return {Bool}
streamKeepCheck = function(object)
{
    if (object.persistent)
        return true

    var keepLength = array_length(streamKeep)

    for (var index = 0; index < keepLength; index++)
    {
        var keepObject = streamKeep[index]

        if (object.object_index == keepObject)
            return true
        
        if object_is_ancestor(object.object_index, keepObject)
            return true
        
        continue
    }
    
    return false;
}


/// @param {Id.Instance} object
/// @return {Bool}
streamIsPhysics = function(object)
{
    if object.object_index == obj_rigid_body
        return true
    
    if object_is_ancestor(object.object_index, obj_rigid_body)
        return true
    
    return false
}

/// @param {Id.Instance} object
/// @return {Bool}
streamIsSleeping = function(object)
{
    var objectString = string(object)
    
    return !is_undefined(streamLookup[$ objectString])
}

/// @param {Id.Instance} object
streamSleep = function(object)
{
    var key = string(object)
    var entry = streamLookup[$ key]
    
    if (is_undefined(entry))
    {
        entry = { 
            instance : object, 
            key : key, 
            left : 0, 
            top : 0, 
            right : 0, 
            bottom : 0, 
            objectIndex : -1, 
            scaleX : 1 
        }
        streamLookup[$ key] = entry
        array_push(streamSleeping, entry)
    }
    
    entry.left = object.bbox_left
    entry.top = object.bbox_top
    entry.right = object.bbox_right
    entry.bottom = object.bbox_bottom
    entry.objectIndex = object.object_index
    entry.scaleX = object.image_xscale
    
    instance_deactivate_object(object)
    return
}

/// @param {Id.Instance} object
/// @return {Bool}
function streamWake(object)
{
    var key = string(object)
    var entry = streamLookup[$ key]

    if (is_undefined(entry))
        return false

    instance_activate_object(object)
    struct_remove(streamLookup, key)

    var index = array_get_index(streamSleeping, entry)

    if (index != -1)
        array_delete(streamSleeping, index, 1)

    return true
}

streamWakeAll = function()
{
    var sleeping = streamSleeping
    var sleepingLength = array_length(sleeping)

    for (var index = 0; index < sleepingLength; index++)
        instance_activate_object(sleeping[index].instance)

    streamReset()
    return
}

streamReset = function()
{
    streamSleeping = []
    streamLookup = {}
    streamGraceTicks = streamGraceStart
    
    return
}

/// @return {Real}
streamSleepingCount = function()
{
    return array_length(streamSleeping)
}