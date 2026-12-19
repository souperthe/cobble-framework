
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
    stateTimer = 0
    stateLibrary = []
    stateLibrary[PizzaStates.DOOR] = scr_pizza_state_door
    stateLibrary[PizzaStates.CHASE] = scr_pizza_state_chase
    stateLibrary[PizzaStates.PHASEWINDUP] = scr_pizza_state_phase_windup
    stateLibrary[PizzaStates.PHASING] = scr_pizza_state_phasing
    stateLibrary[PizzaStates.SWARMWINDUP] = scr_pizza_state_swarm_windup
    stateLibrary[PizzaStates.SWARM] = scr_pizza_state_swarm
    stateLibrary[PizzaStates.DODGE] = scr_pizza_state_dodge
    stateLibrary[PizzaStates.STUNNED] = scr_pizza_state_stunned
    stateLibrary[PizzaStates.CATCH] = scr_pizza_state_catch
    stateLibrary[PizzaStates.RECOVERING] = scr_pizza_state_recovering
    
    abilities = scr_pizza_abilities_get()
    
    speedMin = 4.75
    speedMax = 16
    
    rubberNear = 96
    rubberFar = 720
    rubberLeash = 1500
    rubberLeashJump = 1100
    rubberLeashMargin = 160
    rubberMatch = 0.95
    rubberMatchMin = 0.35
    
    steerAccelerate = 0.05
    steerBrake = 0.14
    steerFast = 0.16
    
    pathAccelerate = 0.08
    pathLookahead = 96
    pathSteer = 0.16
    pathSteerInWall = 0.45
    
    aggression = 0
    aggressionTicks = 0
    aggressionRampTicks = 7200
    aggressionMax = 0.6
    
    chaseDistance = 0
    
    catchupRate = 0.012
    catchupMax = 29 
    catchupMaxFull = 39
    
    velocityX = 0
    velocityY = 0
    
    playerVelocityX = 0
    playerVelocityY = 0
    
    speedCurrent = 0
    
    leaveSoon = false
    leaveLookahead = 40
    leaveLookMax = 640
    leaveNearRun = 96
    leaveDoorSpeed = 6
    leaveRetryDelay = 60 
    
    shakeX = 0
    shakeY = 0
    
    
    playerGoto = scr_pizza_extreme_room_start
    
    obj_camera.shake(10, 0.25)
    
    scr_pizza_grid_init()
    scr_pizza_grid_build()
    scr_pizza_throw_init()
    scr_pizza_reactions_init()
    
    var abilitiesLength = array_length(abilities)
    
    for (var abilityIndex = 0; abilityIndex < abilitiesLength; abilityIndex++)
    {
        var ability = abilities[abilityIndex]
        
        scr_pizza_ability_init(ability)
        continue
    }
    
    return
}

/// @self obj_pizzaface
function scr_pizza_extreme_step()
{
    var stateCallback = stateLibrary[state]
    
    leaveSoon = scr_pizza_player_leaving()
    
    if state == PizzaStates.DOOR
    {
        stateCallback()
        return;
    }
    
    if scr_pizza_player_frozen()
    {
        scr_pizza_coast_to_stop()
        scr_pizza_swarm_hold()
        return;
    }
    
    scr_pizza_track_player()
    scr_pizza_aggression_update()
    scr_pizza_throw_update()
    scr_pizza_abilities_update()
    scr_pizza_thrown_react()
    
    stateCallback = stateLibrary[state]
    stateCallback()
    return
}


/// @self obj_pizzaface
function scr_pizza_extreme_room_start()
{
    if state != PizzaStates.DOOR
    {
        phaseCarried = scr_pizza_phase_carry()
        swarmCarried = scr_pizza_swarm_carry()
    }
    
    scr_pizza_phase_reset()
    sprite_index = spr_pizzaface
    image_speed = 0.35
    throwEnabled = is_undefined(phaseCarried) && !swarmCarried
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
    draw_sprite_ext(sprite_index, image_index, x + shakeX, y + shakeY, scaleX, scaleY, image_angle, image_blend, image_alpha)
    scr_pizza_debug_draw()
    return
}

/// @self obj_pizzaface
function scr_pizza_extreme_afterimage()
{
    var colorRed = 0.87
    var colorGreen = 0.18
    var colorBlue = 0
    
    if state == PizzaStates.PHASING || phaseOutTimer > 0
    {
        colorRed = 0.6
        colorGreen = 0.25
        colorBlue = 0.95
    }
    
    var afterImage = scr_afterimage_color(colorRed, colorGreen, colorBlue)
    var afterImageTime = 10
    
    if speedCurrent > 12
        afterImageTime = 4
    
    alarm[0] = afterImageTime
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

/// @self obj_pizzaface
function scr_pizza_player_catch()
{
    
    if !place_meeting(x, y, playerTarget)
        return;

    room_goto(rm_timesup)

    return
}

/// @return {Bool}
/// @self obj_pizzaface
function scr_pizza_player_leaving()
{
    static exitsRun = [obj_warp_hallway, obj_secretportal_entrance, obj_lapportal_entrance]
    static exitsStand = [obj_warp_door, obj_warp_box, obj_gate_exit]
    
    var player = playerTarget
    
    if instance_exists(obj_room_warp)
        return true
    
    if player.stateCurrentEnum == PlayerStates.DOOR
        return true
    
    if abs(player.velocityX) < leaveDoorSpeed
    {
        var atExit = false
        
        with player
            atExit = place_meeting(x, y, exitsStand) || place_meeting(x, y + 2, obj_warp_box) || place_meeting(x, y - 12, obj_warp_box)
        
        if atExit
            return true
    }
    
    var fromX = (player.bbox_left + player.bbox_right) / 2
    var fromY = (player.bbox_top + player.bbox_bottom) / 2
    var lookX = fromX + clamp(playerVelocityX * leaveLookahead, -leaveLookMax, leaveLookMax)
    var lookY = fromY + clamp(playerVelocityY * leaveLookahead, -leaveLookMax, leaveLookMax)
    var exits = ds_list_create()
    
    collision_line_list(fromX, fromY, lookX, lookY, exitsRun, false, true, exits, false)
    collision_circle_list(fromX, fromY, leaveNearRun, exitsRun, false, true, exits, false)
    
    var leaving = false
    
    for (var index = 0; index < ds_list_size(exits); index++)
    {
        var exitInstance = exits[| index]
        
        if exitInstance.object_index == obj_warp_hallway && exitInstance.targetDoor == ""
            continue
        
        if exitInstance.object_index == obj_secretportal_entrance && (!exitInstance.active || exitInstance.touched)
            continue
        
        if exitInstance.object_index == obj_lapportal_entrance && exitInstance.image_alpha != 1
            continue
        
        leaving = true
        break
    }
    
    ds_list_destroy(exits)
    return leaving
}
