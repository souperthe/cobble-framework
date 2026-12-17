
function sh_object_create(args)
{
    var targetObject = args[1]
    var targetX = args[2]
    var targetY = args[3]
    
    targetObject = asset_get_index(targetObject)
    
    if targetObject == -1
        return;
    
    instance_create_depth(targetX, targetY, 0, targetObject)
    return
}

function meta_object_create()
{
    return {
		description: "creates an object",
		arguments: ["<Asset.GMObject>", "<Real>", "<Real>"],
		suggestions: [
			asset_get_names(asset_object),
            mouseArgumentType.worldX,
            mouseArgumentType.worldY
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}


function sh_object_destroy(args)
{
    var targetObject = args[1]
    
    targetObject = asset_get_index(targetObject)
    
    if targetObject == -1
        return;
    
    with targetObject
        instance_destroy()
    return
}

function meta_object_destroy()
{
    return {
		description: "destroys an object",
		arguments: ["<Asset.GMObject>"],
		suggestions: [
			asset_get_names(asset_object),
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}

function sh_object_set_var(args)
{
    var targetObject = args[1]
    var targetVariableName = args[2]
    var targetVariableValue = args[3]
    
    targetVariableValue = convert_string_to_value(targetVariableValue)
    targetObject = asset_get_index(targetObject)
    
    if targetObject == -1
        return;
    
    if asset_get_type(targetObject) != asset_object
        return;
    
    with targetObject
    {
        variable_instance_set(id, targetVariableName, targetVariableValue)
        continue
    }
    return
}

function meta_object_set_var() {
	return {
		description: "set a variable on an object",
		arguments: ["<Asset.GMObject>", "<String>", "<Any>"],
		suggestions: [
			asset_get_names(asset_object),
            function()
            {
                var consoleString = obj_shell.consoleString
                var consoleStringSplit = string_split(consoleString, " ")
                
                var objectName = consoleStringSplit[1]
                var objectIndex = asset_get_index(objectName)
                
                if objectIndex == -1
                    return "INVALID OBJECT"
                
                var objectVariables = []
                
                with objectIndex
                    objectVariables = variable_instance_get_names(id)
                
                return objectVariables
            }
		],
		argumentDescriptions: [],
		hidden: false,
		deferred: false
	}
}
