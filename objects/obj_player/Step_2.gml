if !obj_pacer.tick
    exit

scr_collide()

if grabbedBaddie != -1 && instance_exists(grabbedBaddie) && grabbedBaddie.stateCurrent == BaddieStates.GRABBED
{
    with (grabbedBaddie)
        scr_baddie_grabbed_follow()
}

signalPerformedCollide.fire()