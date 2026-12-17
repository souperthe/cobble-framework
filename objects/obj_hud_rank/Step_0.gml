if !obj_pacer.tick
    exit

rankScale = approach(rankScale, 1, 0.2)
collectCurrent = real(obj_hud_score.collectVisual)