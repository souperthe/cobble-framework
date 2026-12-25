if !obj_pacer.tick
    exit

scr_rigid_body_step()
scr_baddie_step()


if (elite && ragecooldown <= 0)
{
    var player = instance_nearest(x, y, obj_player)
    var check = (scaleX > 0) ? (player.x > x && player.x < (x + 400)) : (player.x < x && player.x > (x - 400))
    
    if (stateCurrent = BaddieStates.WALK)
    {
        if(check && (y <= (player.y + 60) && y >= (player.y - 60)))
        {
            scaleX = -sign(x - player.x)
            sprite_index = spr_forknight_ragestart
            image_index = 0
            stateCurrent = BaddieStates.RAGE
            ragedash = 80
            
            eliteAfterimage--
        
            if eliteAfterimage < 0
            {
                var afterimage = scr_afterimage_blur()
                afterimage.shader = undefined
                eliteAfterimage = 5
            }
        }
    }
}

if (ragedash > 0 && stateCurrent == BaddieStates.RAGE)
    ragedash--

if (ragedash == 0 && stateCurrent == BaddieStates.RAGE)
{
    stateCurrent = BaddieStates.WALK
    sprite_index = spriteWalk
    ragecooldown = 100
}

if (stateCurrent == BaddieStates.WALK || stateCurrent == BaddieStates.RAGE)
    scr_baddie_hurtbox(30, 22, 25)