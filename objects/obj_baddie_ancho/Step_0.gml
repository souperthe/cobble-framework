// Inherit the parent event
event_inherited();

if (stateCurrent == BaddieStates.WALK && y > ystart && !scr_solid(x, y - 1))
    y--

if (stateCurrent == BaddieStates.WALK && y < ystart && !scr_solid(x, y + 1))
    y++

if (stateCurrent == BaddieStates.KNOCKED)
    grav = 0.5
else 
	grav = 0

if stateCurrent != BaddieStates.CHARGE
    scr_baddie_scream_check()

if (sprite_index == spr_ancho_chargestart && is_sprite_finished())
{
    scr_baddie_hurtbox(30, 22, 25)
    
    sprite_index = spr_ancho_charge
    moveSpeed = 10
}

var player = instance_nearest(x, y, obj_player)

if ((player.x > (x - 400) && player.x < (x + 400)) && (y <= (player.y + 60) && y >= (player.y - 60)))
{
    if (stateCurrent != BaddieStates.RAGE && ragebuffer <= 0 && elite && (stateCurrent == BaddieStates.WALK || stateCurrent == BaddieStates.CHARGE))
    {
        stateCurrent = BaddieStates.RAGE
        sprite_index = spr_ancho_rage1
        
        if (x != player.x)
            scaleX = -sign(x - player.x)
        
        ragebuffer = 200
        image_index = 0
        image_speed = 0.5
        
        scr_baddie_hurtbox(48, 56, 25)
    }
    else if (x != player.x && stateCurrent != BaddieStates.CHARGE && y == ystart)
    {
        if (stateCurrent == BaddieStates.WALK)
        {
            super_sound_oneshot_emitter(emitter, sfx_charge)
            image_index = 0
            scaleX = -sign(x - player.x)
            stateCurrent = BaddieStates.CHARGE
            sprite_index = spr_ancho_chargestart
        }
    }
}

if (stateCurrent == BaddieStates.KNOCKED || stateCurrent == BaddieStates.WALK)
    moveSpeed = 0

if (stateCurrent == BaddieStates.SCREAM && sprite_index == spriteScared)
    velocityY = 0

if (stateCurrent == BaddieStates.CHARGE)
    scr_baddie_hurtbox(30, 22, 25)