if (place_meeting(x, y, obj_secretblock_big))
    visible = false
else 
	visible = true

if (place_meeting(x, y, obj_destructible))
    depth = 102
else 
	depth = 11

if image_alpha != 1
    exit

if (abs(distance_to_object(obj_player)) < 25 && !place_meeting(x, y, obj_destructible))
{
    if (!floatToward)
        instance_create_depth(0, 0, depth, obj_ghostcollectibles)
    
    floatToward = true
}

if (floatToward)
{
    move_towards_point(obj_player.x, obj_player.y, floatSpeed);
    floatSpeed++;
}