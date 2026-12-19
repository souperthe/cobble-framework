musicDebris = instance_create_depth(0, 0, depth, obj_music_debris)

musicLibrary = {}
musicSecretLibrary = {}

musicInstanceCurrent = -1
musicAssetCurrent = -1
musicInstancePitch = 1
musicInstanceSecretPitch = 1
musicInstanceJohn = -1
musicFadeTime = 800
musicLastPosition = 0
musicLastAsset = -1
musicLastLoop = false
musicInstanceSecret = undefined
musicEmitter = audio_emitter_create()
audio_emitter_bus(musicEmitter, global.busMusic)

secretEntering = false
showtimeEntering = false
musicShowtime = false
musicShowtimeFadeTime = 1500

musicMagnetLibrary = {}
musicMagnetState = 0

volumeJohn = 0
volumeJohnMusic = 1

/// @param {Asset.GMRoom} targetRoom
/// @param {Asset.GMSound} targetSong
/// @param {bool} songFade
musicLibraryAddEntry = function(targetRoom, targetSong, songFade)
{
    var roomName = room_get_name(targetRoom)
    musicLibrary[$ roomName] = new MusicEntry(targetSong, songFade)
    return
}

/// @param {Asset.GMRoom} targetRoom
/// @param {Asset.GMSound} targetSong
/// @param {bool} songFade
musicLibraryAddSecretEntry = function(targetRoom, targetSong, songFade)
{
    var roomName = room_get_name(targetRoom)
    musicSecretLibrary[$ roomName] = new MusicEntry(targetSong, songFade)
    return
}

/// @param {Real} fadeTime
musicStop = function(fadeTime = 0)
{
    if !audio_exists(musicInstanceCurrent)
    {
        musicInstanceCurrent = -1
        musicAssetCurrent = -1
        return
    }
    
    if fadeTime <= 0
    {
        audio_stop_sound(musicInstanceCurrent)
    }
    else
    {
        audio_sound_gain(musicInstanceCurrent, 0, fadeTime)
        musicDebris.add(musicInstanceCurrent)
    }
    
    musicInstanceCurrent = -1
    musicAssetCurrent = -1
    return
}

/// @param {Asset.GMSound} song
/// @param {Real} fadeTime
/// @param {Real} trackPosition
/// @param {Bool} loop
/// @return {Id.Sound}
musicPlay = function(song, fadeTime = 0, trackPosition = 0, loop = true)
{
    musicStop(fadeTime)
    
    if fadeTime <= 0
    {
        musicInstanceCurrent = audio_play_sound_on(musicEmitter, song, loop, 0)
    }
    else
    {
        musicInstanceCurrent = audio_play_sound_on(musicEmitter, song, loop, 0, 0)
        audio_sound_gain(musicInstanceCurrent, 1, fadeTime)
    }
    
    musicAssetCurrent = song
    audio_sound_set_track_position(musicInstanceCurrent, trackPosition)
    return musicInstanceCurrent
}

scr_music_data()
scr_music_magnets_data()

lapMusic = [
    mu_pizzatime,
    mu_lap2,
    mu_tarragon
]

musicShowtimeEnter = function()
{
    musicStop()
    return
}

musicShowtimeStart = function()
{
    showtimeEntering = false
    musicShowtime = true
    musicInstanceSecretPitch = 1
    
    musicPlay(mu_showtime)
    musicMagnetState = 0
    return
}

musicPanicStart = function()
{
    if musicShowtime
        return;
    
    var panicMusic = lapMusic[0]
    
    musicPlay(panicMusic)
    musicMagnetState = 0
    return
}

musicPanicStartLap = function()
{
    
    if musicShowtime
        return;
    
    var lapIndex = global.panicLap
    var lapMusicLength = array_length(lapMusic)
    
    if lapIndex >= lapMusicLength
    {
        return
    }
    
    var lapSong = lapMusic[lapIndex]
    
    musicPlay(lapSong, 500)
    return
}
