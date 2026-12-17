if !obj_pacer.tick
    exit

scr_rigid_body_step()
scr_baddie_step()


if stateCurrent != BaddieStates.WALK
    exit;

scr_baddie_hurtbox(30, 28, 25)