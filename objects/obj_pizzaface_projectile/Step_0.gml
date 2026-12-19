if (!obj_pacer.tick) exit;
    
x += velocityX
y += velocityY

lifeTicks--

var playerTouching = instance_place(x, y, obj_player)
var parryTouching = instance_place(x, y, obj_parry_box)

if parryTouching and !parried
{
    
    with parryTouching.player
        scr_player_parry(other.x, other.y)
    
    velocityX = -velocityX
    velocityY = -velocityY
    parried = true
}

if parried && instance_exists(obj_pizzaface) && obj_pizzaface.extreme && obj_pizzaface.state != PizzaStates.DOOR && obj_pizzaface.state != PizzaStates.RECOVERING
{
    var projectileSpeed = point_distance(0, 0, velocityX, velocityY)
    var homeDirection = point_direction(x, y, obj_pizzaface.x, obj_pizzaface.y)
    
    velocityX = lerp(velocityX, lengthdir_x(projectileSpeed, homeDirection), parriedHoming)
    velocityY = lerp(velocityY, lengthdir_y(projectileSpeed, homeDirection), parriedHoming)
}

if parried
{
    var pizzafaceTouching = instance_place(x, y, obj_pizzaface)
    
    if pizzafaceTouching != noone && pizzafaceTouching.extreme
    {
        var stunned = false
        
        with pizzafaceTouching
            stunned = scr_pizza_parried_hit(other.id)
        
        if stunned
        {
            instance_destroy()
            exit
        }
    }
}

if (playerTouching != noone) and !parried
{
    
    if !array_contains(playerDestroyStates, playerTouching.stateCurrentEnum)
    {
        with (playerTouching) scr_player_hurt(id);
    }
    
    instance_destroy()
    return;
}

var camera = view_camera[0]
var viewLeft = camera_get_view_x(camera)
var viewTop = camera_get_view_y(camera)
var viewRight = viewLeft + camera_get_view_width(camera)
var viewBottom = viewTop + camera_get_view_height(camera)
var viewInRectangle = point_in_rectangle(x, y, viewLeft - offscreenMargin, viewTop - offscreenMargin, viewRight + offscreenMargin, viewBottom + offscreenMargin)

if point_in_rectangle(x, y, viewLeft, viewTop, viewRight, viewBottom)
    seenOnScreen = true
else if seenOnScreen && !viewInRectangle && !parried
{
    instance_destroy(id, false)
    exit
}

if lifeTicks > lifeTicksMax
    instance_destroy(id, false)