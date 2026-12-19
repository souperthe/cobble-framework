if !obj_pacer.tick
    exit

var imageIndex = floor(image_index)

if (!grounded)
    image_speed = 0;
else if imageIndex != 8
    image_speed = 0.35;
else
    image_speed = 0;

scr_rigid_body_step()