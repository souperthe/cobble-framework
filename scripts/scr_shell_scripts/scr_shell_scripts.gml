function sh_room_goto(args)
{
    var targetRoom = args[1]
    var targetDoor = args[2]
    
    targetDoor = string_upper(targetDoor)
    
    var assetRoom = asset_get_index(targetRoom)
    
    if assetRoom == -1
    {
        return
    }
    
    global.warpObject = noone
    global.warpBox = false
    global.warpHallway = false
    global.warpVerticalHallway = false
    global.warpDoor = targetDoor
    
    room_goto(assetRoom)
    
    return
}

function sh_camera_lock(args)
{
    var targetLock = args[1]
    targetLock = string_lower(targetLock)
    targetLock = convert_string_to_value(targetLock)
    
    var targetLockType = typeof(targetLock)
    
    if targetLockType != "bool"
        return;
    
    obj_camera.lock = targetLock
    return
}

function meta_camera_lock()
{
    return {
		description: "locks the camera",
		arguments: ["<Bool>"],
		suggestions: [
            ["true", "false"]
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_stats(args)
{
    if instance_exists(obj_debugstats)
    {
        instance_destroy(obj_debugstats)
        return
    }
    
    instance_create_depth(0, 0, 0, obj_debugstats)
    return
}

function meta_stats()
{
    return {
		description: "toggles the debug stats",
		arguments: [],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}