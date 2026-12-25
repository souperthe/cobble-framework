collected = []



onCollect = function(collectable)
{
    var collectData = {
        x: collectable.x,
        y: collectable.y,
        sprite: collectable.sprite_index,
        spriteFrame: collectable.image_index,
        spriteNumber: collectable.image_number,
        spriteSpeed: collectable.image_speed,
        spriteAlpha: 0.5,
    }
    
    array_push(collected, collectData)
    return
}

global.signalCollected.connect(onCollect)