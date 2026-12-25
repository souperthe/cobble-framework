if (grounded)
{
    with(obj_player)
        scr_player_hurt(other.id)
    
    instance_destroy()
}