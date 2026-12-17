if !obj_pacer.tick
    exit

var spriteState = states[state]

if !is_undefined(spriteState)
    spriteState()