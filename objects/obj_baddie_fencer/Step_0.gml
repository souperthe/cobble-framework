if !obj_pacer.tick
    exit

scr_rigid_body_step()
scr_baddie_step()

var player = instance_nearest(x, y, obj_player)

if ((player.x > (x - 400) && player.x < (x + 400)) && (y <= (player.y + 60) && y >= (player.y - 60)))
{
    if (stateCurrent != BaddieStates.RAGE && ragebuffer == 0 && elite && (stateCurrent == BaddieStates.WALK || stateCurrent == BaddieStates.CHARGE))
    {
        stateCurrent = BaddieStates.RAGE
        sprite_index = spr_fencer_rage
        
        if (x != player.x)
            scaleX = -sign(x - player.x)
        
        ragebuffer = 160
        image_index = 0
        image_speed = 0.3
        
        eliteAfterimage--
        
        if eliteAfterimage < 0
        {
            var afterimage = scr_afterimage_blur()
            afterimage.shader = undefined
            eliteAfterimage = 5
        }
    }
    else if (x != player.x && grounded)
    {
        if (stateCurrent == BaddieStates.WALK && charging == false)
        {
            super_sound_oneshot_emitter(emitter, sfx_charge)
            
            scr_baddie_hurtbox(30, 22, 25)
            
            charging = true
            stateCurrent = BaddieStates.CHARGE
            moveSpeed = 5
            velocityY = -7
            sprite_index = spr_fencer_chargestart
        }
    }
}

if (stateCurrent == BaddieStates.STUN || stateCurrent == BaddieStates.WALK)
{
    charging = false
    moveSpeed = 0
}

if (sprite_index == spr_fencer_chargestart && is_sprite_finished())
    sprite_index = spr_fencer_charge

if (stateCurrent == BaddieStates.WALK || stateCurrent == BaddieStates.RAGE || stateCurrent == BaddieStates.CHARGE)
    scr_baddie_hurtbox(30, 22, 25)