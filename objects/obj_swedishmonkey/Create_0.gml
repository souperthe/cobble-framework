scr_rigid_body_create()
scr_baddie_create()

stateCurrent = BaddieStates.WALK

spriteIdle = spr_swedishmonkey_idle
spriteWalk = spr_swedishmonkey_walk
spriteStun = spr_swedishmonkey_stun
spriteGrabbed = spr_swedishmonkey_stun
spriteDead = spr_swedishmonkey_dead
spriteScared = spr_swedishmonkey_scared

image_speed = 0.3

bananReset = 0

scr_baddie_define_states()

stateLibrary[BaddieStates.THROWOBJECT] = function()
    {
        scr_baddie_state_throwobject()
        
        if (bananReset <= 0 && floor(image_index) == 15)
        {
            bananReset = 320
            sprite_index = spr_swedishmonkey_eat
            
            super_sound_oneshot_emitter(emitter, sfx_enemyprojectile)
            
            if (elite)
            {
                with (instance_create_depth(x, y, depth, obj_evilbanana))
                {
                    baddieInstance = other.id
                    image_xscale = other.scaleX
                    velocityX = -other.scaleX * 4
                    velocityY = -5
                }
            }
            else
            {
                with (instance_create_depth(x, y, depth, obj_slipnslide))
                {
                    baddieInstance = other.id
                    image_xscale = other.scaleX
                    velocityX = -other.scaleX * 4
                    velocityY = -5
                }
            }
            
            with (obj_slipnslide)
            {
                if (baddieInstance == other.id)
                    banana += 1
            }
            
            with (obj_evilbanana)
            {
                if (baddieInstance == other.id)
                    banana += 1
            }
        }
    }