scr_rigid_body_create()
scr_baddie_create()

stateCurrent = BaddieStates.WALK


spriteIdle = spr_fencer
spriteWalk = spr_fencer
spriteDead = spr_fencer_dead
spriteGrabbed = spr_fencer_stun
spriteStun = spr_fencer_stun
spriteScared = spr_fencer_scared

charging = false
moveSpeed = 0

eliteAfterimage = 0

image_speed = 0.3
scaleX = -1

scr_baddie_define_states()

stateLibrary[BaddieStates.CHARGE] = function()
    {
        if (grounded || grounded && !place_meeting(x, y, obj_platform))
            velocityX = scaleX * moveSpeed
        else 
        	velocityX = 0
        
        if (((scr_solid(x + 1, y) && scaleX == 1) || (scr_solid(x - 1, y) && scaleX == - 1)) && !place_meeting(x + sign(velocityX), y, obj_slope))
            scaleX *= -1
    }

stateLibrary[BaddieStates.RAGE] = function()
    {
        var thespeed = 0
        
        if (image_index > 7)
            thespeed = 12
        
        velocityX = scaleX * thespeed
        
        if is_sprite_finished()
        {
            scr_baddie_hurtbox(30, 22, 25)
            
            charging = true
            stateCurrent = BaddieStates.CHARGE
            moveSpeed = 5
            velocityY = -7
            sprite_index = spr_fencer_chargestart
        }
    }