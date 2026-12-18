extreme = true

moveSpeed = 8
emitter = super_sound_create_emitter()
freeze = false


playerTarget = obj_player
playerStatesFreeze = [PlayerStates.ENTERLEVEL, PlayerStates.DOOR, PlayerStates.UNINITIALIZED]

image_speed = 0.35
depth = -5
image_alpha = 0
x = playerTarget.x
y = playerTarget.y


soundMoving = super_sound_loop_emitter(emitter, sfx_pizzaface_moving)
soundLaugh = super_sound_oneshot_emitter(emitter, sfx_pizzaface_laugh)


playerGoto = function()
{
    image_alpha = 0
    x = playerTarget.x
    y = playerTarget.y
    return
}

playerTarget.signalPlacedAtDoor.connect(playerGoto)
scaleX = 1
scaleY = 1
afterImageColor = c_red

alarm[0] = 1

if extreme
    scr_pizza_extreme_create()