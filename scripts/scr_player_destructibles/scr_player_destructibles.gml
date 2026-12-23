/// @self obj_player
/// @param {Bool} horizontal
/// @param {Real} directionY
/// @returns {Bool}
function scr_player_can_break_destructible(horizontal, directionY)
{
    static horizontalStates = [
        PlayerStates.MACH3, 
        PlayerStates.SUPLEXDASH, 
        PlayerStates.MACH2, 
        PlayerStates.MACHROLL,
        PlayerStates.CHAINSAWDASH,
        PlayerStates.CHAINSAWJUMP,
        PlayerStates.CHAINSAWNORMAL,
        PlayerStates.CHAINSAWATTACK,
        PlayerStates.TUMBLE,
        PlayerStates.SLIPBANAN
    ]
    static verticalStates = [
        PlayerStates.SJUMP,
        PlayerStates.WALLCLIMB,
        PlayerStates.FREEFALL,
        PlayerStates.PILEDRIVER,
        PlayerStates.SLIPBANAN
    ]
    
    if stateCurrentEnum == PlayerStates.NOCLIP || stateCurrentEnum == PlayerStates.TRICKJUMP || sprite_index == spriteGet("dive")
        return true;
    
    if horizontal
        return array_contains(horizontalStates, stateCurrentEnum);
    
    if array_contains(verticalStates, stateCurrentEnum)
        return true;
    
    if directionY < 0 && (stateCurrentEnum == PlayerStates.JUMP || stateCurrentEnum == PlayerStates.UPPERCUT)
        return true;
    
    return false;
}

/// @self obj_player
/// @returns {Bool}
function scr_player_can_break_ratblock()
{
    static ratStates = [PlayerStates.CHAINSAWDASH, PlayerStates.CHAINSAWATTACK, PlayerStates.TUMBLE, PlayerStates.NOCLIP]
    
    return array_contains(ratStates, stateCurrentEnum);
}

/// @self obj_player
/// @param {Real} checkX
/// @param {Real} checkY
/// @returns {Bool}
function scr_player_break_at(checkX, checkY)
{
    var horizontal = checkY == y
    var directionY = sign(checkY - y)
    var broke = false
    
    if scr_player_can_break_destructible(horizontal, directionY)
    {
        
        repeat (4)
        {
            var destructibleTouching = instance_place(checkX, checkY, obj_destructible)
            
            if destructibleTouching == noone
                break
            
            instance_destroy(destructibleTouching)
            broke = true
        }
    }
    
    if horizontal && scr_player_can_break_ratblock()
    {
        var ratTouching = instance_place(checkX, checkY, obj_ratblock)
        
        if ratTouching != noone
        {
            ratTouching.hitX = x
            instance_destroy(ratTouching)
            broke = true
        }
    }
    
    return broke;
}

/// @self obj_player
function scr_player_destructibles()
{
    
    if velocityX != 0
        scr_player_break_at(x + velocityX, y)
    
    if velocityY != 0
        scr_player_break_at(x, y + velocityY)
    
    if stateCurrentEnum == PlayerStates.JUMP
        scr_player_break_at(x, y - 1)
    
    if velocityX != 0 && velocityY != 0
        scr_player_break_at(x + velocityX, y + velocityY)
    
    return;
}
