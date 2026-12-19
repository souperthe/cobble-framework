if !obj_pacer.tick
    exit

if !streamingEnabled
    exit

if room != streamRoom
{
    streamRoom = room
    streamReset()
    
    with (all)
        __streamEligible = !other.streamKeepCheck(id)
}

if instance_exists(obj_pause) && obj_pause.paused
    exit

if instance_exists(obj_controllerwatcher) && obj_controllerwatcher.pause
    exit

var camera = view_camera[0]
var viewLeft = camera_get_view_x(camera)
var viewTop = camera_get_view_y(camera)
var viewWidth = camera_get_view_width(camera)
var viewHeight = camera_get_view_height(camera)
var viewRight = viewLeft + viewWidth
var viewBottom = viewTop + viewHeight

if instance_exists(obj_player)
{
    var playerLeft = obj_player.x - viewWidth / 2
    var playerTop = obj_player.y - viewHeight / 2
    
    viewLeft = min(viewLeft, playerLeft)
    viewTop = min(viewTop, playerTop)
    viewRight = max(viewRight, playerLeft + viewWidth)
    viewBottom = max(viewBottom, playerTop + viewHeight)
}

var activeLeft = viewLeft - streamMarginActive
var activeTop = viewTop - streamMarginActive
var activeRight = viewRight + streamMarginActive
var activeBottom = viewBottom + streamMarginActive

for (var index = array_length(streamSleeping) - 1; index >= 0; index--)
{
    var entry = streamSleeping[index]
    
    if instance_exists(entry.instance)
    {
        struct_remove(streamLookup, entry.key)
        array_delete(streamSleeping, index, 1)
        continue
    }
    
    if entry.right < activeLeft || entry.left > activeRight || entry.bottom < activeTop || entry.top > activeBottom
        continue
    
    instance_activate_object(entry.instance)
    struct_remove(streamLookup, entry.key)
    array_delete(streamSleeping, index, 1)
}

if streamGraceTicks > 0
{
    streamGraceTicks--
    exit
}

var sleepLeft = viewLeft - streamMarginDeactivate
var sleepTop = viewTop - streamMarginDeactivate
var sleepRight = viewRight + streamMarginDeactivate
var sleepBottom = viewBottom + streamMarginDeactivate

var sleepList = []

with (all)
{
    var eligible = variable_instance_get(id, "__streamEligible")
    
    if is_undefined(eligible)
    {
        eligible = other.streamIsPhysics(id) && !other.streamKeepCheck(id)
        __streamEligible = eligible
    }
    
    if !eligible
        continue
    
    if bbox_right < sleepLeft || bbox_left > sleepRight || bbox_bottom < sleepTop || bbox_top > sleepBottom
        array_push(sleepList, id)
}

var sleepListLength = array_length(sleepList)

for (var index = 0; index < sleepListLength; index++)
    streamSleep(sleepList[index])
