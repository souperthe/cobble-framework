function scr_pizza_grid_add_solid(grid, gridCell, type, instance)
{
    var rectangleRight = max(instance.bbox_left, instance.bbox_right - 1)
    var rectangleBottom = max(instance.bbox_top, instance.bbox_bottom - 1)
        
    mp_grid_add_rectangle(grid, instance.bbox_left, instance.bbox_top, rectangleRight, rectangleBottom)
    return
}

function scr_pizza_grid_add_slope(grid, gridCell, type, instance)
{
    var slopeWidth = max(1, instance.bbox_right - instance.bbox_left)
    var slopeHeight = instance.bbox_bottom - instance.bbox_top
    
    var cellLeft = floor(instance.bbox_left / gridCell)
    var cellRight = floor(instance.bbox_right / gridCell)
    var cellTop = floor(instance.bbox_top / gridCell)
    var cellBottom = floor(instance.bbox_bottom / gridCell)
    
    for (var cellX = cellLeft; cellX <= cellRight; cellX++)
    {
        var cellOffset = (cellX + 0.5) * gridCell
        var cellCenter = clamp(cellOffset, instance.bbox_left, instance.bbox_right)
        var cellAlong = (cellCenter - instance.bbox_left) / slopeWidth
        var cellSurface = instance.bbox_top + cellAlong * slopeHeight
        
        if instance.image_xscale > 0
            cellSurface = instance.bbox_bottom - cellAlong * slopeHeight
        
        for (var cellY = cellTop; cellY <= cellBottom; cellY++)
        {
            if (cellY + 0.5) * gridCell < cellSurface
                continue;
            
            mp_grid_add_cell(grid, cellX, cellY)
            
            continue
        }
        
        continue
    }
    return
}


/// @param {Id.MpGrid} grid
/// @param {Real} cellSize
/// @param {Enum.CellType} type
/// @param {Id.Instance} instance
function scr_pizza_grid_add(grid, gridCell, type, instance)
{
    
    var addCallback = undefined
    
    switch (type)
    {
        case CellType.SOLID:
            addCallback = scr_pizza_grid_add_solid
            break;
        case CellType.SLOPE:
            addCallback = scr_pizza_grid_add_slope
            break;
        
    }
    
    if addCallback == undefined
        return;
    
    addCallback(grid, gridCell, type, instance)
    return
}
