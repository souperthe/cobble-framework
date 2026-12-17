if !obj_pacer.tick
    exit

fade = approach(fade, 0, 0.03)

if fade >= 0
    exit
    
instance_destroy()
