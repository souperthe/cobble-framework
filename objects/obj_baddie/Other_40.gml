if !obj_pacer.tick
    exit

if stateCurrent == BaddieStates.THROWN
    instance_destroy()