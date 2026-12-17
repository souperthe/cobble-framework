/// @self obj_player
/// @param {Real} dropVelocityX
/// @param {Real} dropVelocityY
/// @param {Real} dropStaggeredTime
function scr_player_drop_baddie(dropVelocityX, dropVelocityY, dropStaggeredTime)
{
    
    if grabbedBaddie != -1 && instance_exists(grabbedBaddie)
    {
        with (grabbedBaddie)
        {
            stateCurrent = BaddieStates.STAGGERED
            staggeredTimer = dropStaggeredTime
            invincibleTimer = 30
            velocityX = dropVelocityX
            velocityY = dropVelocityY
            sprite_index = spriteStun
            depth = grabbedDepth
        }
    }
    
    grabbedBaddie = -1
    return
}