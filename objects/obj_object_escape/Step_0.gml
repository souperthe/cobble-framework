if !obj_pacer.tick
    exit

var stateFunction = states[stateCurrent]

if !is_undefined(stateFunction)
    stateFunction()