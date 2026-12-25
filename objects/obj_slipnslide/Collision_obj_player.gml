with(other)
{
    if (!scr_player_can_break_ratblock())
    {
        stateSwitch(PlayerStates.SLIPBANAN, "frombanan")
    }
    
    instance_destroy(other)
}