/// @self obj_rigid_body
function scr_collide()
{
    grounded = false;
    
    if (!moveAndCollide) return;
    
    if (!collide)
    {
        y += velocityY;
        x += velocityX;
        velocityY += grav
        return;
    }
    
    scr_collide_push_out();
    
    var horizontalDirection = sign(velocityX);
    var verticalDirection = sign(velocityY);
    var maximumSlopeClimbHeight = 4;
    
    if (sign(velocityXCarry) != horizontalDirection)
        velocityXCarry = 0;
    
    if (sign(velocityYCarry) != verticalDirection)
        velocityYCarry = 0;
    
    var moveX = velocityX + velocityXCarry;
    var moveY = velocityY + velocityYCarry;
    var pixelsX = floor(abs(moveX));
    var pixelsY = floor(abs(moveY));
    
    velocityXCarry = moveX - (horizontalDirection * pixelsX);
    velocityYCarry = moveY - (verticalDirection * pixelsY);
    
    repeat (pixelsX)
    {
        var wallAhead = scr_solid(x + horizontalDirection, y);
        
        if (wallAhead && !is_undefined(collideBreak) && collideBreak(x + horizontalDirection, y))
            wallAhead = scr_solid(x + horizontalDirection, y);
        
        if (wallAhead)
        {
            for (var slopeAscentStep = 1; slopeAscentStep <= maximumSlopeClimbHeight; slopeAscentStep++)
            {
                if (!scr_solid(x + horizontalDirection, y - slopeAscentStep))
                {
                    y -= slopeAscentStep;
                    wallAhead = false;
                    break;
                }
            }
        }
        else if (!scr_solid(x + horizontalDirection, y + 1))
        {
            for (var slopeDescentStep = 1; slopeDescentStep <= maximumSlopeClimbHeight; slopeDescentStep++)
            {
                if (scr_solid(x + horizontalDirection, y + (slopeDescentStep + 1)))
                {
                    y += slopeDescentStep;
                    break;
                }
            }
        }
        
        if (wallAhead)
        {
            velocityX = 0;
            velocityXCarry = 0;
            break;
        }
        
        x += horizontalDirection;
    }
    
    if (pixelsY == 0 && verticalDirection != 0)
    {
        var blockedProbe = scr_solid(x, y + verticalDirection);
        
        if (blockedProbe && !is_undefined(collideBreak) && collideBreak(x, y + verticalDirection))
            blockedProbe = scr_solid(x, y + verticalDirection);
        
        if (blockedProbe)
        {
            velocityY = 0;
            velocityYCarry = 0;
            
            if (verticalDirection > 0)
                grounded = true;
        }
    }
    
    repeat (pixelsY)
    {
        var blockedVertical = scr_solid(x, y + verticalDirection);
        
        if (blockedVertical && !is_undefined(collideBreak) && collideBreak(x, y + verticalDirection))
            blockedVertical = scr_solid(x, y + verticalDirection);
        
        if (blockedVertical)
        {
            velocityY = 0;
            velocityYCarry = 0;
            
            if (verticalDirection > 0)
                grounded = true;
            
            break;
        }
        
        y += verticalDirection;
    }
    
    if (velocityY < gravMax)
        velocityY += grav;
    
    if (!grounded)
        grounded = scr_solid(x, y + 1);
    
    return
}

/// @self obj_rigid_body
/// @param {Real} maximumPushDistance
/// @returns {bool}
function scr_collide_push_out(maximumPushDistance = 32)
{
    if (!scr_solid(x, y)) return false;
    
    var sideDirection = (velocityX != 0) ? -sign(velocityX) : ((image_xscale < 0) ? 1 : -1);
    
    for (var pushDistance = 1; pushDistance <= maximumPushDistance; pushDistance++)
    {
        if (!scr_solid(x, y - pushDistance))
        {
            y -= pushDistance;
            if (velocityY > 0) { velocityY = 0; velocityYCarry = 0; }
            return true;
        }
        
        if (!scr_solid(x + (sideDirection * pushDistance), y))
        {
            x += sideDirection * pushDistance;
            if (sign(velocityX) == -sideDirection) { velocityX = 0; velocityXCarry = 0; }
            return true;
        }
        
        if (!scr_solid(x - (sideDirection * pushDistance), y))
        {
            x -= sideDirection * pushDistance;
            if (sign(velocityX) == sideDirection) { velocityX = 0; velocityXCarry = 0; }
            return true;
        }
        
        if (!scr_solid(x, y + pushDistance))
        {
            y += pushDistance;
            if (velocityY < 0) { velocityY = 0; velocityYCarry = 0; }
            return true;
        }
        
        for (var diagonalIndex = 0; diagonalIndex < 4; diagonalIndex++)
        {
            var diagonalX = ((diagonalIndex & 1) ? -sideDirection : sideDirection) * pushDistance;
            var diagonalY = ((diagonalIndex & 2) ? pushDistance : -pushDistance);
            
            if (!scr_solid(x + diagonalX, y + diagonalY))
            {
                x += diagonalX;
                y += diagonalY;
                return true;
            }
        }
    }
    
    return false;
}
