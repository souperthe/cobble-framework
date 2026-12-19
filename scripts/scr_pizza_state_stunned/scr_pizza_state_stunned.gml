/// @self obj_pizzaface
function scr_pizza_state_stunned()
{
    knockY = min(knockY + stunGravity, stunGravityMax)
    
    if scr_pizza_grid_box_blocked(x, y, stunBodyHalf)
    {
        x += knockX
        y += knockY
    }
    else
    {
        if scr_pizza_grid_box_blocked(x + knockX, y, stunBodyHalf)
        {
            scr_pizza_stun_bump(knockX)
            knockX = -knockX * stunBounce
        }
        else
            x += knockX
        
        if scr_pizza_grid_box_blocked(x, y + knockY, stunBodyHalf)
        {
            scr_pizza_stun_bump(knockY)
            
            if knockY > 0
                knockX *= stunFriction
            
            knockY = -knockY * stunBounce
            
            if abs(knockY) < stunBounceMin
                knockY = 0
        }
        else
            y += knockY
    }
    
    velocityX = 0
    velocityY = 0
    speedCurrent = 0
    
    stateTimer--
    
    if stateTimer > 0
        return;
    
    state = PizzaStates.RECOVERING
    stateTimer = recoverTicks
    sprite_index = spr_pizzaface_recovering
    image_index = 0
    image_speed = 0.35
    pathTimer = 0
    
    super_sound_oneshot_emitter(emitter, sfx_pizzaface_stun_recover)
    return;
}
