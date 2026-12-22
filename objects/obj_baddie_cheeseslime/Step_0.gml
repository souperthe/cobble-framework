if !obj_pacer.tick
    exit

scr_rigid_body_step()
scr_baddie_step()

var player = instance_nearest(x, y, obj_player)

if (elite)
{
    var check = (scaleX > 0) ? (player.x > x && player.x < (x + 200)) : (player.x < x && player.x > (x - 200))
    
    if (stateCurrent == BaddieStates.WALK)
    {
        if (check && (y <= (player.y + 60) && y >= (player.y - 60)))
        {
            if (stateCurrent != BaddieStates.RAGE && ragebuffer <= 0)
            {
                stateCurrent = BaddieStates.RAGE
                sprite_index = spriteRage
                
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
        }
    }
}