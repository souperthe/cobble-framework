scr_rigid_body_create()
scr_baddie_create()


stateCurrent = BaddieStates.WALK


spriteIdle = spr_slimeidle
spriteWalk = spr_slimemove
spriteDead = spr_slimedead
spriteGrabbed = spr_slimegrabbed
spriteStun = spr_slimestun
spriteScared = spr_slime_scared
spriteRage = spr_slime_rage

eliteAfterimage = 0

image_speed = 0.3
scaleX = -1

scr_baddie_define_states()

stateLibrary[BaddieStates.RAGE] = function()
    {
        if (floor(image_index) > 10)
        {
            velocityX = scaleX * 8
            
            scr_baddie_hurtbox(30, 22, 25)
        }
        else
        {
        	velocityX = 0
        }
        
        if is_sprite_finished()
        {
            stateCurrent = BaddieStates.WALK
            sprite_index = spriteWalk
        }
    }