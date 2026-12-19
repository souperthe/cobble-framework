function meta_room_goto() {
	return {
		description: "go to a room",
		arguments: ["<Asset.GMRoom>", "<String>"],
		suggestions: [
			asset_get_names(asset_room),
			["A", "B", "C", "D", "E", "F"]
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_game_fps(args)
{
    var targetSpeed = args[1]
    targetSpeed = real(targetSpeed)
    
    game_set_speed(targetSpeed, gamespeed_fps)
    return
}

function meta_game_fps() {
	return {
		description: "sets the games FPS",
		arguments: ["<Real>"],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_game_speed(args)
{
    var speedTarget = args[1]
    speedTarget = real(speedTarget)
    
    var speedValue = speedTarget * 60
    
    obj_pacer.tickRate = speedValue
    return
}

function meta_game_speed() {
	return {
		description: "sets the games speed",
		arguments: ["<Real>"],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_pizza_debug(args)
{
    if !variable_global_exists("pizzaDebug")
        global.pizzaDebug = false
    
    global.pizzaDebug = !global.pizzaDebug
    return
}

function meta_pizza_debug() {
	return {
		description: "toggle pizzaface's pathfinding grid overlay",
		arguments: [],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}