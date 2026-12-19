if !obj_pacer.tick
    exit

audio_emitter_position(musicEmitter, obj_camera.centerX, obj_camera.centerY, 0)

if !audio_exists(musicInstanceCurrent)
    exit


var pitchStep = 0.01
var pitchTarget = 1

if secretEntering || showtimeEntering
    pitchTarget = 0.1

musicInstanceSecretPitch = approach(musicInstanceSecretPitch, pitchTarget, pitchStep)

var musicFinalPitch = musicInstancePitch * musicInstanceSecretPitch

audio_sound_pitch(musicInstanceCurrent, musicFinalPitch)


if musicAssetCurrent == -1
    exit

var musicName = audio_get_name(musicAssetCurrent)

if !struct_exists(musicMagnetLibrary, musicName)
    exit

var musicMagnets = musicMagnetLibrary[$ musicName]
var musicMagnetIndex = min(musicMagnetState, array_length(musicMagnets) - 1)
var musicMagnetCurrent = musicMagnets[musicMagnetIndex]

var musicPosition = audio_sound_get_track_position(musicInstanceCurrent)

if musicPosition < 0
    exit

if musicPosition < musicMagnetCurrent.positionEnd && musicPosition >= musicMagnetCurrent.positionStart
    exit

var musicPositionTarget = musicMagnetCurrent.positionStart

if musicPosition >= musicMagnetCurrent.positionEnd
    musicPositionTarget = musicMagnetCurrent.positionLoop + musicPosition - musicMagnetCurrent.positionEnd

var musicInstanceOld = musicInstanceCurrent
musicInstanceCurrent = audio_play_sound_on(musicEmitter, musicAssetCurrent, false, 0, 0)

audio_sound_pitch(musicInstanceCurrent, musicFinalPitch)
audio_sound_gain(musicInstanceOld, 0, musicMagnetCurrent.transitionTime)
audio_sound_gain(musicInstanceCurrent, 1, musicMagnetCurrent.transitionTime)
audio_sound_set_track_position(musicInstanceCurrent, musicPositionTarget)
musicDebris.add(musicInstanceOld)