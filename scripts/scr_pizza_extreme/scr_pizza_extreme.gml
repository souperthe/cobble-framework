
enum PizzaStates {
    INTRO,
    DOOR,
    CHASE
}

/// @self obj_pizzaface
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
    
    speedMin = 4.75
    speedMax = 16
    
    rubberNear = 96
    rubberFar = 480
    rubberLeash = 1500
    rubberLeashJump = 1100
    rubberLeashMargin = 160
    rubberMatch = 0.95
    
    catchupMaxFull = 39
    
    steerAccelerate = 0.05
    steerBrake = 0.14
    steerFast = 0.16
    
    pathAccelerate = 0.08
    pathLookahead = 96
    pathSteer = 0.16
    pathSteerInWall = 0.45
    
    aggression = 0
    aggressionTicks = 0
    aggressionRampTicks = 10800
    aggressionMax = 0.25
    
    catchupRate = 0.012
    catchupMax = 29 
    
    velocityX = 0
    velocityY = 0
    
    playerVelocityX = 0
    playerVelocityY = 0
    
    speedCurrent = 0
    
    
    playerGoto = scr_pizza_extreme_room_start
    
    obj_camera.shake(10, 0.25)
    
    scr_pizza_grid_init()
    scr_pizza_grid_build()
    scr_pizza_throw_init()
    return
}

/// @self obj_pizzaface
function scr_pizza_extreme_step()
{
    var stateCallback = stateLibrary[state]
    
    if state == PizzaStates.DOOR
    {
        stateCallback()
        return;
    }
    
    if scr_pizza_player_frozen()
    {
        scr_pizza_coast_to_stop()
        return;
    }
    
    scr_pizza_track_player()
    scr_pizza_aggression_update()
    scr_pizza_throw_update()
    
    stateCallback()
    return
}


/// @self obj_pizzaface
function scr_pizza_extreme_room_start()
{
    image_alpha = 0
    x = playerTarget.x
    y = playerTarget.y
    state = PizzaStates.DOOR
    
    scr_pizza_throw_cancel()
    scr_pizza_grid_build()
    return
}

/// @self obj_pizzaface
function scr_pizza_extreme_draw()
{
    draw_sprite_ext(sprite_index, image_index, x, y, scaleX, scaleY, 0, image_blend, image_alpha)
    return
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_off_screen(pointX, pointY)
{
    var camera = view_camera[0]
    var viewLeft = camera_get_view_x(camera) - rubberLeashMargin
    var viewTop = camera_get_view_y(camera) - rubberLeashMargin
    var viewRight = camera_get_view_x(camera) + camera_get_view_width(camera) + rubberLeashMargin
    var viewBottom = camera_get_view_y(camera) + camera_get_view_height(camera) + rubberLeashMargin
    
    return !point_in_rectangle(pointX, pointY, viewLeft, viewTop, viewRight, viewBottom)
}
