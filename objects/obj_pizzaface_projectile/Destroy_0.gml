super_sound_oneshot(x, y, sfx_killenemy, 1)

var deadObject = instance_create_depth(x, y, depth, obj_baddie_dead)
deadObject.sprite_index = sprite_index
deadObject.velocityX = sign(x - killedFromX) * random_range(10, 15)

obj_camera.shake(6, 6)
scr_effect_create("bangeffect", x, y)
scr_debris_explosion(6, x, y, spr_debris_baddie, 5, 10)
scr_debris_explosion(6, x, y, spr_debris_slapstar, 10, 10)