/// @self obj_player
function scr_player_parry(hitX, hitY)
{
    
    var parrySprites = ["parry1", "parry2", "parry3"]
    var parrySprite = array_random(parrySprites)
    
    var hitDirection = sign(hitX - x)
    
    if hitDirection != 0
        scaleX = hitDirection
    
    stateSwitch(PlayerStates.PARRY)
    super_sound_oneshot_emitter(emitter, sfx_parry, random_pitch())
    scr_effect_create("parry", hitX, hitY)
    
    obj_camera.shake(8, 1)
    
    sprite_index = spriteGet(parrySprite)
    image_index = 0
    image_speed = 0.35
    
    moveSpeed = 8
    
    if instance_exists(parryBox)
        instance_destroy(parryBox)
    
    static effects = ["supertaunt_1", "supertaunt_2", "supertaunt_3", "supertaunt_4", "supertaunt_5"]
    var effectsLength = array_length(effects)
    
    for (var index = 0; index < effectsLength; index++)
    {
        var effect = effects[index]
        var effectX = x + irandom_range(-25,25)
        var effectY = y + irandom_range(-10,35)
        
        scr_effect_create(effect, effectX, effectY)
        continue
    }

    return
}