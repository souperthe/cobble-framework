if !obj_pacer.tick
    exit

playerTouching = other

if !playerCanEnter(playerTouching)
    exit

if !check_input("up", false)
    exit

playerTouching.stateSwitch(PlayerStates.ENTERLEVEL)
obj_music.musicStop(2000)
global.hubRoom = room
global.hubX = playerTouching.x
global.hubY = playerTouching.y