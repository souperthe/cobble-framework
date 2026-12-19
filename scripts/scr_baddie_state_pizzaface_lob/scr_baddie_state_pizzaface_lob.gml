/// @self obj_baddie
function scr_baddie_state_pizzaface_lob()
{
    sprite_index = spriteStun
    
    if !lobLanded
    {
        if !lobArmed
        {
            velocityY = min(velocityY + grav, gravMax)
            x += lobVelocityX
            y += velocityY
            
            if velocityY > 0 && y >= lobTargetY - lobArmHeight && !scr_solid(x, y)
            {
                lobArmed = true
                moveAndCollide = true
                velocityX = lobVelocityX
            }
            
            if y > lobTargetY + 600 || y > room_height + 200
                instance_destroy(id, false)
            
            return;
        }
        
        if !grounded
        {
            velocityX = lobVelocityX
            return;
        }
        
        lobLanded = true
        velocityX = 0
        super_sound_oneshot_emitter(emitter, sfx_groundpound, 1.2)
        scr_effect_create("land", x, y, scaleX)
        obj_camera.shake(3, 0.3)
    }
    
    velocityX = approach(velocityX, 0, 1)
    
    lobStunTimer--
    
    if lobStunTimer > 0
        return;
    
    var player = instance_nearest(x, y, obj_player)
    
    if player != noone
    {
        scaleX = 1
        
        if player.x < x
            scaleX = -1
    }
    
    image_xscale = scaleX
    stateCurrent = stateNormal
    return;
}
