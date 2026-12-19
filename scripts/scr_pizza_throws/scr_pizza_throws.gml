function scr_pizza_throw_projectile()
{
    
    var throwDirection = scr_pizza_throw_aim()
    var throwX = lengthdir_x(throwSpeed, throwDirection)
    var throwY = lengthdir_y(throwSpeed, throwDirection)
    
    velocityX -= throwX * 0.6
    velocityY -= throwY * 0.6
    
    var throwProjectile = instance_create_depth(x, y, depth + 1, obj_pizzaface_projectile)
    throwProjectile.velocityX = throwX
    throwProjectile.velocityY = throwY
    throwProjectile.scaleX = (throwX < 0) ? 1 : -1
    throwProjectile.killedFromX = x
    throwProjectile.killedFromY = y

    return true
} 