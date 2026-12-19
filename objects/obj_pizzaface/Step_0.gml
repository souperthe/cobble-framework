if !obj_pacer.tick
    exit

 audio_emitter_position(emitter, x, y, 0)


if freeze || instance_exists(obj_ghostcollectibles)
{
    x = -200
    y = -200
    
    if extreme
        scr_pizza_swarm_hold()
    
    exit
}


if extreme
{
    scr_pizza_extreme_step()
    exit;
}

if array_contains(playerStatesFreeze, playerTarget.stateCurrentEnum)
{
    exit
}

if image_alpha <= 1
{
    image_alpha += 0.01
    exit
}


var moveDirection = point_direction(x, y, playerTarget.x, playerTarget.y)
var moveX = lengthdir_x(moveSpeed, moveDirection)
var moveY = lengthdir_y(moveSpeed, moveDirection)

x += moveX
y += moveY


if place_meeting(x, y, playerTarget)
{
    game_end()
}