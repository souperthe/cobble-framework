if !obj_pacer.tick
    exit

with (other)
{
    if !check_input("up", false)
        exit
    other.climbEnter(self)
}