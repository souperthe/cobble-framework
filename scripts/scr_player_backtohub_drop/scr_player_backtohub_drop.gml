/// @self obj_player
function scr_player_backtohub_drop()
{
    var camera = view_camera[0]
    var cameraHeight = camera_get_view_height(camera)
    
    backToHubPhase = "falling"
    drawOffsetY = -cameraHeight
    sprite_index = spriteGet("slipbanan1")
    image_index = 10
    image_speed = 0.35
    return;
}