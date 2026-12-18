if speedlinesActive
    draw_sprite_ext(spr_effect_speedlines, speedlinesFrame, x, y, scaleX, 1, 0, c_white, 1)

if superslamActive
    draw_sprite_ext(spr_effect_superslam, superslamFrame, x, y, 1, 1, 0, c_white, 1)

var spriteAlpha = 1

if invincibleTimer >= 0
{
    if invincibleFlash
        spriteAlpha = 0.2
}

spriteAlpha = spriteAlpha * alpha

if chargeActive
{
    var chargeOffset = scaleX * 5
    draw_sprite_ext(spr_effect_charge, chargeFrame, x + chargeOffset, y, scaleX, 1, 0, c_white, 1)
}


shader_set(global.shaderPalette)
pal_swap_set(paletteSprite, paletteIndex)
draw_sprite_ext(sprite_index, image_index, x, y + drawOffsetY, scaleX * scaleVisual, scaleY * scaleVisual, angle, c_white, spriteAlpha)
shader_reset()




//
//var debugData = {
    //"STATE" : stateCurrent.stateName,
    //"SPRITE" : sprite_get_name(sprite_index),
    //"MOVESPEED" : floor(moveSpeed),
    //"VELOCITY X": string_real(floor(velocityX)),
    //"VELOCITY Y": string_real(floor(velocityY))
//}
//var debugString = ""
//var debugDataKeys = struct_get_names(debugData)
//var debugDataKeysLength = array_length(debugDataKeys)
//
//for (var index = 0; index < debugDataKeysLength; index++)
//{
    //var key = debugDataKeys[index]
    //var value = debugData[$ key]
    //var stringKey = string(key)
    //var stringValue = string(value)
    //
    //debugString = debugString + string_upper(stringKey) + " : " + string_upper(stringValue) + "\n"
    //continue
//}
//
//draw_set_font(global.fontSmall)
//draw_set_colour(c_white)
//draw_set_halign(fa_center)
//draw_set_valign(fa_bottom)
//draw_text(x, y - 50, debugString)