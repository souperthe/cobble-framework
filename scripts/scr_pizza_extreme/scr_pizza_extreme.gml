
enum PizzaStates {
    INTRO,
    DOOR,
    CHASE
}

///@self obj_pizzaface
function scr_pizza_extreme_create()
{
    playerSmashStates = [
        PlayerStates.MACH3, 
        PlayerStates.FREEFALL, 
        PlayerStates.SJUMP, 
        PlayerStates.PILEDRIVER, 
        PlayerStates.CHAINSAWDASH, 
        PlayerStates.CHAINSAWATTACK,
        PlayerStates.TRICKJUMP,
        PlayerStates.NOCLIP
    ]
    
    state = PizzaStates.DOOR
    stateLibrary = []
    stateLibrary[PizzaStates.DOOR] = scr_pizza_state_door
    stateLibrary[PizzaStates.CHASE] = scr_pizza_state_chase
    
    abilties = scr_pizza_abilties_get()
    
    speedMin = 3.5
    speedMax = 19
    
    rubberNear = 96
    rubberFar = 720
    rubberLeash = 1500
    rubberLeashJump = 1100
    rubberLeashMargin = 160
    
    steerAccelerate = 0.05
    steerBrake = 0.14
    
    pathAccelerate = 0.08
    pathLookahead = 96
    pathSteer = 0.16
    
    playerGoto = scr_pizza_extreme_room_start
    return
}

///@self obj_pizzaface
function scr_pizza_extreme_step()
{
    
    var stateCallback = stateLibrary[state]
    
    trace(state)
    
    stateCallback()
    
    return
}


///@self obj_pizzaface
function scr_pizza_extreme_room_start()
{
    return
}

///@self obj_pizzaface
function scr_pizza_extreme_draw()
{
    draw_sprite_ext(sprite_index, image_index, x, y, scaleX, scaleY, 0, c_white, image_alpha)
    return
}