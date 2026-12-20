scr_rigid_body_create()
scr_reset()

grav = 0
image_speed = 0

alarm[0] = 75
alarm[1] = 253 + 60
alarm[2] = 253

audio_stop_all()

with obj_player
    stateSwitch(PlayerStates.TIMESUP)

soundDroning = super_sound_oneshot_global(sfx_timesup_droning)
obj_music.musicPlay(mu_timesup, false, 0, false)
obj_camera.shake(20, 0.5)
obj_camera.lock = true


landed = function()
{
    obj_camera.shake(10, 0.5)
    audio_sound_gain(soundDroning, 0, 300)
    super_sound_oneshot_global(sfx_timesup_land)
    return
}