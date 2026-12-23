// Inherit the parent event
event_inherited();

stateCurrent = BaddieStates.WALK


spriteIdle = spr_ancho
spriteWalk = spr_ancho
spriteDead = spr_ancho_dead
spriteGrabbed = spr_ancho_stun
spriteStun = spr_ancho_stun
spriteScared = spr_ancho_scared

image_speed = 0.3
scaleX = -1

grav = 0

scr_baddie_define_states()

stateLibrary[BaddieStates.CHARGE] = function()
    {
        velocityX = scaleX * moveSpeed
        
        if(place_meeting(x + velocityX, y, obj_solid))
        {
            stateCurrent = BaddieStates.KNOCKED
            sprite_index = spriteStun
            knockedTimer = 100
        }
    }

stateLibrary[BaddieStates.RAGE] = function()
    {
        velocityX = 0
        
        if (sprite_index == spr_ancho_rage1)
            velocityY = 0
        
        if (sprite_index == spr_ancho_rage2)
            super_sound_loop_emitter(emitter, sfx_groundpound)
            velocityY = 10
        
        if (is_sprite_finished() && sprite_index == spr_ancho_rage1)
            sprite_index = spr_ancho_rage2
        
        if (grounded && sprite_index ==  spr_ancho_rage2)
        {
            super_sound_oneshot_emitter(emitter, sfx_groundpound)
            
            obj_camera.shake(10, 0.5)
            
            image_index = 0
            sprite_index = spr_ancho_rage3
        }
        
        if (is_sprite_finished() && sprite_index == spr_ancho_rage3)
        {
            stateCurrent = BaddieStates.WALK
            image_speed = 0.3
            sprite_index = spr_ancho
        }
    }

stateLibrary[BaddieStates.WALK] = function()
    {
       sprite_index = spriteWalk
    
        if scr_baddie_scream_check()
            return
        
        return
    }