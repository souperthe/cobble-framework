depth = -500

frameTimes = []
frameTotal = 0
frameAverage = 0
frameWorst = 0

ticksCounted = 0
ticksPerSecond = 0
ticksTimer = 0

gcLastFrame = -1
gcTimer = 0
gcTime = 0
gcTimeShown = 0
gcCollected = 0
gcCollectedShown = 0

memoryTimer = 0
memoryUsed = -1
memoryPeak = -1

statsOrder = [
    "fps", 
    "frame worst", 
    "frame time",
    "instances active", 
    "instances streamed", 
    "instances total", 
    "memory", 
    "memory peak",
    "gc worst",
    "gc freed"
]

stats = {
    
    "fps" : function()
    {
        return string(round(1 / max(frameAverage, 0.000001)))
    },
    
    "frame worst" : function()
    {
        return string(round(1 / max(frameWorst, 0.000001))) + " FPS"
    },
    
    "frame time" : function()
    {
        return string_format(frameAverage * 1000, 1, 2) + " MS"
    },
    
    "instances active" : function()
    {
        return string(instance_count)
    },
    
    "instances streamed" : function()
    {
        if !instance_exists(obj_streaming)
            return "0"
        
        return string(obj_streaming.streamSleepingCount())
    },
    
    "instances total" : function()
    {
        var instancesTotal = instance_count
        
        if instance_exists(obj_streaming)
            instancesTotal += obj_streaming.streamSleepingCount()
        
        return string(instancesTotal)
    },
    
    "memory" : function()
    {
        return statsBytes(memoryUsed)
    },
    
    "memory peak" : function()
    {
        return statsBytes(memoryPeak)
    },
    
    "gc worst" : function()
    {
        return string_format(gcTimeShown, 1, 3) + " MS"
    },
    
    "gc freed" : function()
    {
        return string(gcCollectedShown) + " OBJECTS"
    }
    
}

var statsNames = struct_get_names(stats)
var statsNamesLength = array_length(statsNames)

for (var index = 0; index < statsNamesLength; index++)
{
    var statName = statsNames[index]
    stats[$ statName] = method(id, stats[$ statName])
    
    continue
}


/// @param {Real} bytes
/// @return {String}
statsBytes = function(bytes)
{
    if bytes < 0
        return "N.A."
    
    return string_format(bytes / 1048576, 1, 1) + " MB"
}


/// @param {Real} frameTime
framesRecord = function(frameTime)
{
    array_push(frameTimes, frameTime)
    frameTotal += frameTime
    
    while (frameTotal > 1 && array_length(frameTimes) > 1)
    {
        frameTotal -= frameTimes[0]
        array_delete(frameTimes, 0, 1)
    }
    
    var frameTimesLength = array_length(frameTimes)
    
    frameAverage = frameTotal / frameTimesLength
    frameWorst = 0
    
    for (var index = 0; index < frameTimesLength; index++)
    {
        frameWorst = max(frameWorst, frameTimes[index])
        continue
    }
    
    return
}


/// @param {Real} frameTime
ticksRecord = function(frameTime)
{
    if obj_pacer.tick
        ticksCounted++
    
    ticksTimer += frameTime
    
    if ticksTimer < 1
        return
    
    ticksPerSecond = ticksCounted / ticksTimer
    ticksCounted = 0
    ticksTimer = 0
    return
}


/// @param {Real} frameTime
gcRecord = function(frameTime)
{
    var gcStats = gc_get_stats()
    
    if gcStats.gc_frame != gcLastFrame
    {
        gcLastFrame = gcStats.gc_frame
        gcTime = max(gcTime, gcStats.traversal_time / 1000)
        gcCollected += gcStats.objects_collected
    }
    
    gcTimer += frameTime
    
    if gcTimer < 1
        return
    
    gcTimeShown = gcTime
    gcCollectedShown = gcCollected
    gcTime = 0
    gcCollected = 0
    gcTimer = 0
    return
}


/// @param {Real} frameTime
memoryRecord = function(frameTime)
{
    memoryTimer += frameTime
    
    if memoryTimer < 0.5
        return
    
    memoryTimer = 0
    
    try
    {
        var memory = debug_event("DumpMemory", true)
        memoryUsed = memory.totalUsed
        memoryPeak = memory.peakUsage
    }
    catch (error)
    {
        memoryUsed = -1
        memoryPeak = -1
    }
    
    return
}


statsRecord = function()
{
    var frameTime = delta_time / 1000000
    
    framesRecord(frameTime)
    ticksRecord(frameTime)
    gcRecord(frameTime)
    memoryRecord(frameTime)
    return
}


statsDraw = function()
{
    if array_length(frameTimes) == 0
        return
    
    var text = ""
    var statsOrderLength = array_length(statsOrder)
    
    for (var index = 0; index < statsOrderLength; index++)
    {
        var statName = statsOrder[index]
        
        if text != ""
            text += "\n"
        
        text += statName + " : " + stats[$ statName]()
        continue
    }
    
    var textBottom = display_get_gui_height() - 8
    
    draw_set_font(obj_shell.consoleFont)
    draw_set_halign(fa_left)
    draw_set_valign(fa_bottom)
    draw_set_alpha(0.6)
    draw_set_colour(c_black)
    draw_rectangle(4, textBottom - string_height(text) - 4, 4 + string_width(text) + 8, textBottom + 4, false)
    draw_set_alpha(1)
    draw_set_colour(c_white)
    draw_text(8, textBottom, text)
    return
}
