/// @self obj_player
/// @param {Real} dropVelocityX
/// @param {Real} dropVelocityY
/// @param {Real} dropKnockedTime
function scr_player_drop_baddie(dropVelocityX, dropVelocityY, dropKnockedTime)
{
    
    if grabbedBaddie != -1 && instance_exists(grabbedBaddie)
    {
        with (grabbedBaddie)
        {
            stateCurrent = BaddieStates.KNOCKED
            knockedTimer = dropKnockedTime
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