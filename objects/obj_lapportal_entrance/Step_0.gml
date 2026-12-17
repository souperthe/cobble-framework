if !obj_pacer.tick
    exit

if image_alpha != 1
{
    exit
}


var spriteState = states[state]

if !is_undefined(spriteState)
    spriteState()