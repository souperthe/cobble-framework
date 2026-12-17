var tickLength = 1 / tickRate

var interpolationUseful = display_get_frequency() > tickRate + 5

tickAlpha = 1

if interpolationEnabled && interpolationUseful && room == interpolationRoom
    tickAlpha = clamp(tickAccumulator / tickLength, 0, 1)

if tickAlpha < 1
    interpolate(tickAlpha)

if tick
{
    seedGame = irandom(2147483646)
    seedDraw = irandom(2147483646)
}

random_set_seed(seedDraw)
