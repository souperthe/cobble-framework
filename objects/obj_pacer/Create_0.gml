tickRate = 60
tick = true
tickAlpha = 1
tickAccumulator = 0 

interpolationEnabled = true
interpolationSnapDistance = 128
interpolationRoom = -1

fpsCap = 0
fpsCapAuto = (fpsCap <= 0)
fpsCapTimer = 0
fpsMaxTime = 0.1

drawRan = false
frozen = false

seedGame = irandom(2147483646)
seedDraw = irandom(2147483646)

cameraPrevX = 0
cameraPrevY = 0
cameraRealX = 0
cameraRealY = 0
cameraRestore = false

layerSnapshot = []
layerRestore = []
layersFrozen = []

movedDirty = true
movedInstances = []
movedPrevX = []
movedPrevY = []

restoreInstances = []
restoreX = []
restoreY = []


/// @param {Real} cap
fpsCapSet = function(cap)
{
    fpsCap = cap
    fpsCapAuto = (cap <= 0)

    if fpsCapAuto
        fpsCapUpdate()
    else
        game_set_speed(cap, gamespeed_fps)

    return
}


fpsCapUpdate = function()
{
    if !fpsCapAuto
        return

    var refreshRate = display_get_frequency()

    if refreshRate < tickRate
        refreshRate = tickRate

    if game_get_speed(gamespeed_fps) != refreshRate
        game_set_speed(refreshRate, gamespeed_fps)

    return
}


spritesConvert = function()
{
    var spriteIndex = 0

    while (sprite_exists(spriteIndex))
    {
        if sprite_get_speed_type(spriteIndex) == spritespeed_framespersecond
        {
            var spriteSpeed = sprite_get_speed(spriteIndex) / tickRate
            sprite_set_speed(spriteIndex, spriteSpeed, spritespeed_framespergameframe)
        }

        spriteIndex++
    }

    return
}


/// @param {Real} previous
/// @param {Real} current
/// @return {Real}
tickLerp = function(previous, current)
{
    if abs(current - previous) > interpolationSnapDistance
        return current

    return lerp(previous, current, tickAlpha)
}


snapshot = function()
{
    with (all)
    {
        __pacerPrevX = x
        __pacerPrevY = y
    }

    var camera = view_camera[0]
    cameraPrevX = camera_get_view_x(camera)
    cameraPrevY = camera_get_view_y(camera)

    layerSnapshot = []
    var layers = layer_get_all()
    var layersLength = array_length(layers)

    for (var index = 0; index < layersLength; index++)
    {
        var layerId = layers[index]

        if layer_background_get_id(layerId) == -1
            continue

        array_push(layerSnapshot, { layerId : layerId, x : layer_get_x(layerId), y : layer_get_y(layerId) })
    }

    movedDirty = true
    interpolationRoom = room
    return
}


instancesFreeze = function()
{
    with (all)
    {
        if variable_instance_get(id, "__pacerFrozen") == true
            continue

        var alarmsSaved = -1

        for (var alarmIndex = 0; alarmIndex < 12; alarmIndex++)
        {
            var alarmValue = alarm[alarmIndex]

            if alarmValue <= 0
                continue

            if alarmsSaved == -1
                alarmsSaved = array_create(12, -1)

            alarmsSaved[alarmIndex] = alarmValue
            alarm[alarmIndex] = alarmValue + 1000000
        }

        __pacerFrozen = true
        __pacerAlarms = alarmsSaved
        __pacerImageSpeed = image_speed
        __pacerHspeed = hspeed
        __pacerVspeed = vspeed
        image_speed = 0
        hspeed = 0
        vspeed = 0
    }

    return
}


freeze = function()
{
    instancesFreeze()

    var layers = layer_get_all()
    var layersLength = array_length(layers)

    for (var index = 0; index < layersLength; index++)
    {
        var layerId = layers[index]
        var layerHspeed = layer_get_hspeed(layerId)
        var layerVspeed = layer_get_vspeed(layerId)

        if layerHspeed == 0 && layerVspeed == 0
            continue

        array_push(layersFrozen, { layerId : layerId, hspeed : layerHspeed, vspeed : layerVspeed })
        layer_hspeed(layerId, 0)
        layer_vspeed(layerId, 0)
    }

    frozen = true
    return
}


unfreeze = function()
{
    with (all)
    {
        if variable_instance_get(id, "__pacerFrozen") != true
            continue

        image_speed = __pacerImageSpeed
        hspeed = __pacerHspeed
        vspeed = __pacerVspeed

        var alarmsSaved = __pacerAlarms

        if is_array(alarmsSaved)
        {
            for (var alarmIndex = 0; alarmIndex < 12; alarmIndex++)
            {
                if alarmsSaved[alarmIndex] > 0
                    alarm[alarmIndex] = alarmsSaved[alarmIndex]
            }
        }

        __pacerAlarms = -1
        __pacerFrozen = false
    }

    var layersFrozenLength = array_length(layersFrozen)

    for (var index = 0; index < layersFrozenLength; index++)
    {
        var layerFrozen = layersFrozen[index]

        if !layer_exists(layerFrozen.layerId)
            continue

        layer_hspeed(layerFrozen.layerId, layerFrozen.hspeed)
        layer_vspeed(layerFrozen.layerId, layerFrozen.vspeed)
    }

    layersFrozen = []
    frozen = false
    return
}


advance = function()
{
    var tickLength = 1 / tickRate

    var tolerance = tickLength * 0.125
    var frameTime = min(delta_time / 1000000, fpsMaxTime)

    tickAccumulator += frameTime

    var tickNext = tickAccumulator >= (tickLength - tolerance)

    if tickNext
    {
        tickAccumulator = clamp(tickAccumulator - tickLength, -tolerance, tickLength)

        if frozen
            unfreeze()

        snapshot()
    }
    else if !frozen
    {
        freeze()
    }

    tick = tickNext
    return
}


movedCollect = function()
{
    var instances = []
    var instancesPrevX = []
    var instancesPrevY = []
    var snapDistance = interpolationSnapDistance

    with (all)
    {
        if !variable_instance_exists(id, "__pacerPrevX")
            continue

        var previousX = __pacerPrevX
        var previousY = __pacerPrevY

        if previousX == x && previousY == y
            continue

        if abs(x - previousX) > snapDistance || abs(y - previousY) > snapDistance
            continue

        array_push(instances, id)
        array_push(instancesPrevX, previousX)
        array_push(instancesPrevY, previousY)
    }

    movedInstances = instances
    movedPrevX = instancesPrevX
    movedPrevY = instancesPrevY
    movedDirty = false
    return
}


/// @param {Real} alpha
interpolate = function(alpha)
{
    if movedDirty
        movedCollect()

    var movedLength = array_length(movedInstances)

    for (var index = 0; index < movedLength; index++)
    {
        var instance = movedInstances[index]

        if !instance_exists(instance)
            continue

        var realX = instance.x
        var realY = instance.y

        array_push(restoreInstances, instance)
        array_push(restoreX, realX)
        array_push(restoreY, realY)

        instance.x = lerp(movedPrevX[index], realX, alpha)
        instance.y = lerp(movedPrevY[index], realY, alpha)
    }

    var camera = view_camera[0]
    cameraRealX = camera_get_view_x(camera)
    cameraRealY = camera_get_view_y(camera)

    var cameraMovedX = abs(cameraRealX - cameraPrevX)
    var cameraMovedY = abs(cameraRealY - cameraPrevY)
    var cameraMoved = (cameraMovedX > 0 || cameraMovedY > 0)
    var cameraSnapped = (cameraMovedX > interpolationSnapDistance || cameraMovedY > interpolationSnapDistance)

    if cameraMoved && !cameraSnapped
    {
        camera_set_view_pos(camera, lerp(cameraPrevX, cameraRealX, alpha), lerp(cameraPrevY, cameraRealY, alpha))
        cameraRestore = true
    }

    var layerSnapshotLength = array_length(layerSnapshot)

    for (var index = 0; index < layerSnapshotLength; index++)
    {
        var layerData = layerSnapshot[index]
        var layerId = layerData.layerId

        if !layer_exists(layerId)
            continue

        var layerRealX = layer_get_x(layerId)
        var layerRealY = layer_get_y(layerId)

        if layerRealX == layerData.x && layerRealY == layerData.y
            continue

        if abs(layerRealX - layerData.x) > interpolationSnapDistance || abs(layerRealY - layerData.y) > interpolationSnapDistance
            continue

        array_push(layerRestore, { layerId : layerId, x : layerRealX, y : layerRealY })
        layer_x(layerId, lerp(layerData.x, layerRealX, alpha))
        layer_y(layerId, lerp(layerData.y, layerRealY, alpha))
    }

    return
}


restore = function()
{
    var restoreLength = array_length(restoreInstances)

    for (var index = 0; index < restoreLength; index++)
    {
        var instance = restoreInstances[index]

        if !instance_exists(instance)
            continue

        instance.x = restoreX[index]
        instance.y = restoreY[index]
    }

    restoreInstances = []
    restoreX = []
    restoreY = []

    if cameraRestore
    {
        camera_set_view_pos(view_camera[0], cameraRealX, cameraRealY)
        cameraRestore = false
    }

    var layerRestoreLength = array_length(layerRestore)

    for (var index = 0; index < layerRestoreLength; index++)
    {
        var layerData = layerRestore[index]

        if !layer_exists(layerData.layerId)
            continue

        layer_x(layerData.layerId, layerData.x)
        layer_y(layerData.layerId, layerData.y)
    }

    layerRestore = []
    return
}


fpsCapSet(fpsCap)
spritesConvert()
