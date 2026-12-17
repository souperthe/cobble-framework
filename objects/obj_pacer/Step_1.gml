fpsCapTimer += delta_time / 1000000

if fpsCapTimer >= 1
{
    fpsCapTimer = 0
    fpsCapUpdate()
}

if !drawRan
    advance()

drawRan = false
