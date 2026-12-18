function scr_pause_exit()
{
    obj_pause.pauseExit()
    obj_pause.paused = false
    
    if instance_exists(obj_room_warp)
        return;
    
    audio_stop_all()
    
    global.levelCurrent = undefined
    global.levelName = ""
    global.levelEntering = false
    
    scr_reset()
    
    global.warpDoor = "HUBEXIT"
    global.warpHallway = false
    global.warpBox = false
    global.warpVerticalHallway = false
    global.warpObject = obj_null
    global.warpRoom = global.hubRoom
    
    with obj_player
        stateSwitch(PlayerStates.BACKTOHUB)
    
    instance_create_depth(0, 0, 0, obj_room_warp)
    return
}