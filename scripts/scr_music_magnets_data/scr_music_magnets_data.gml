/// @self obj_music
function scr_music_magnets_data()
{
    

    musicMagnetLibrary[$ mu_pizzatime] = [
        new Magnet(0, 171.25, 1000),
        new Magnet(171.25, infinity, 5000)
    ]
    
    musicMagnetLibrary[$ mu_showtime] = [
        new Magnet(0, 121.50139583, 60, 1.5)
    ]

    return
}