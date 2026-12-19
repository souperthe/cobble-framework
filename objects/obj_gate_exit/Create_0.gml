image_speed = 0
image_index = 1

entering = false

playerTouching = obj_player
playerStateWhitelist = [PlayerStates.NORMAL, PlayerStates.SJUMPPREP, PlayerStates.MACH2, PlayerStates.MACH3]

slam = function()
{
    super_sound_oneshot(x, y, sfx_groundpound)
    image_index = 0
    obj_camera.shake(10, 1)
    
    if global.challenge != Challenge.SHOWTIME
        return;
    
    scr_level_timer_start()
    obj_hud_timer.panicStarted()
    obj_music.musicShowtimeStart()
    var pizzafaceShowtime = instance_create_depth(0, 0, 0, obj_pizzaface)
    pizzafaceShowtime.extreme = true
    return
}

playerCanEnter = function(player)
{
    
    if !array_contains(playerStateWhitelist, player.stateCurrentEnum)
        return false
    
    if !player.grounded
        return false
    
    if !global.panic
        return false
    
    return true
}