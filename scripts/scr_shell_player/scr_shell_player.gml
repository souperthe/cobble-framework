function sh_player_state_switch(args)
{
    var targetState = args[1]
    var targetMessage = args[2]
    
    var targetStateEnum = global.playerStateNamesEnum[$ targetState]
    
    with obj_player
        stateSwitch(targetStateEnum, targetMessage)
    return
}

function meta_player_state_switch() {
	return {
		description: "switches the players state",
		arguments: ["<String>", "<String>"],
		suggestions: [global.playerStateNames],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_player_noclip(args)
{
    
    with obj_player
        stateSwitch(PlayerStates.NOCLIP)
    return
}

function meta_player_noclip() {
	return {
		description: "enter noclip",
		arguments: [],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}