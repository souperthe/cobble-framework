function sh_set_combo(args)
{
    var targetCombo = real(args[1])
    
    trace(targetCombo)
    
    global.combo = targetCombo
    global.comboTime = global.comboTimeMax
    
    with obj_player
        superCharge = 10
    return
}

function meta_set_combo()
{
    return {
		description: "sets the combo",
		arguments: ["<Real>"],
		suggestions: [],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_set_panic(args)
{
    var targetEnabled = convert_string_to_value(args[1])
    
    if targetEnabled == false
    {
        global.panic = false
        global.panicTimerActive = false
        return
    }
    
    var targetMinutes = real(args[2])
    var targetSeconds = real(args[3])
    
    global.panic = true
    global.panicTime = time_in_frames(targetMinutes, targetSeconds)
    global.panicTimeMax = global.panicTime
    global.panicTimerActive = true
    global.signalPanic.fire()
    
    obj_music.musicPanicStart()
    return
}

function meta_set_panic()
{
    return {
		description: "enables pizza time",
		arguments: ["<Bool>", "<Real>", "<Real>"],
		suggestions: [
            ["true", "false"],
            "2",
            "30"
        ],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_global_set_var(args)
{
    var targetVariableName = args[1]
    var targetVariableValue = args[2]
    
    targetVariableValue = convert_string_to_value(targetVariableValue)
    
    trace(targetVariableName)
    trace(targetVariableValue)
    
    variable_global_set(targetVariableName, targetVariableValue)
    return
}

function meta_global_set_var() {
	return {
		description: "set a variable on an object",
		arguments: ["<String>", "<Any>"],
		suggestions: [
			variable_instance_get_names(global),
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}