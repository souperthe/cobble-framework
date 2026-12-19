var roomName = room_get_name(room)
var roomMusic = struct_get(musicLibrary, roomName)
var roomSecretMusic = struct_get(musicSecretLibrary, roomName)

if instance_exists(obj_hungryjohn) && !musicShowtime
    musicInstanceJohn = audio_play_sound_on(musicEmitter, mu_dungeondepth, 0, true, 0)
else
    audio_stop_sound(musicInstanceJohn)


if roomSecretMusic != undefined
{
    musicLastPosition = audio_sound_get_track_position(musicInstanceCurrent)
    musicLastAsset = audio_sound_get_asset(musicInstanceCurrent)
    musicLastLoop = audio_sound_get_loop(musicInstanceCurrent)
    
    var musicSoundAveragePosition = audio_sound_get_average_position(musicInstanceCurrent)
    var secretLength = audio_sound_length(roomSecretMusic.song)
    
    musicInstanceSecret = audio_play_sound_on(musicEmitter, roomSecretMusic.song, true, 0)
    audio_sound_set_track_position(musicInstanceSecret, musicSoundAveragePosition * secretLength)
    audio_sound_gain(musicInstanceSecret, 1, musicFadeTime / 2)
    
    musicStop(musicFadeTime / 2)
    exit
}

if musicInstanceSecret != undefined
{
    
    if musicLastAsset != -1
        musicPlay(musicLastAsset, musicFadeTime / 2, musicLastPosition, musicLastLoop)
    
    audio_sound_gain(musicInstanceSecret, 0, musicFadeTime / 2)
    musicDebris.add(musicInstanceSecret)
    musicInstanceSecret = undefined
    exit
}

if musicShowtime
    exit

if roomMusic == undefined
    exit

if global.panic
    exit

if audio_sound_get_asset(musicInstanceCurrent) == roomMusic.song
    exit 


if !roomMusic.fade || !audio_is_playing(musicInstanceCurrent)
{
    musicPlay(roomMusic.song)
    exit
}

var musicTrackAveragePosition = audio_sound_get_average_position(musicInstanceCurrent)
var musicTrackLength = audio_sound_length(roomMusic.song)

musicPlay(roomMusic.song, musicFadeTime, musicTrackAveragePosition * musicTrackLength)
musicMagnetState = 0