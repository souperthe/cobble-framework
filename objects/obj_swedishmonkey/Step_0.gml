if !obj_pacer.tick
    exit

scr_rigid_body_step()
scr_baddie_step()

bananReset--

if (stateCurrent != BaddieStates.THROWOBJECT && bananReset <= 0 && grounded)
{
    if (stateCurrent == BaddieStates.WALK)
    {
        image_index = 0
        sprite_index = spr_swedishmonkey_eat
        stateCurrent = BaddieStates.THROWOBJECT
    }
}