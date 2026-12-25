if !obj_pacer.tick
    exit

scr_rigid_body_step()

if (scr_solid(x, y + 1))
    velocityX = 0

if (banana == 2 || !instance_exists(baddieInstance))
{
    instance_destroy()
}