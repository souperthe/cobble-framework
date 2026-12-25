scr_rigid_body_create()
scr_baddie_create()


stateCurrent = BaddieStates.WALK

spriteIdle = spr_forknight_idle
spriteWalk = spr_forknight_walk
spriteDead = spr_forknight_dead
spriteGrabbed = spr_forknight_stun
spriteStun = spr_forknight_stun
spriteScared = spr_forknight_scared
spriteTurn = spr_forknight_turn

eliteAfterimage = 0

image_speed = 0.3

scr_baddie_define_states()

stateLibrary[BaddieStates.RAGE] = function()
    {
        image_speed = 0.3
        
        if (sprite_index == spr_forknight_ragestart)
        {
            velocityX = 0
            
            if is_sprite_finished()
            {
                sprite_index = spr_forknight_rageloop
                image_index = 0
            }
        }
        else if (sprite_index == spr_forknight_rageloop)
        {
            velocityX = scaleX * 4 
            
            with (instance_place(x + velocityX, y, obj_destructible))
                instance_destroy()
            
            if (place_meeting(x + velocityX, y, obj_solid) && !place_meeting(x + velocityX, y, obj_destructible) && !place_meeting(x + velocityX, y, obj_slope))
            {
                super_sound_oneshot_emitter(emitter, sfx_bumpwall)
                stateCurrent = BaddieStates.KNOCKED
                sprite_index = spriteStun
                knockedTimer = 100
                velocityY = -8;
                velocityX = -scaleX * 5
            }
        }
    }