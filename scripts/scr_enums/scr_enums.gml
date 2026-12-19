function scr_enums()
{
    
    enum PlayerStates {
        UNINITIALIZED,
        NORMAL,
        JUMP,
        CLIMB,
        SUPLEXDASH,
        MACHROLL,
        MACHSLIDE,
        MACH2,
        MACH3,
        SLIPBANAN,
        SJUMP,
        SJUMPPREP,
        SJUMPLAND,
        TAUNT,
        WALLCLIMB,
        UPPERCUT,
        BUMP,
        FREEFALL,
        FREEFALLLAND,
        HITSUN,
        HAULING,
        FINISHINGBLOW,
        PILEDRIVER,
        DOOR,
        ENTERLEVEL,
        CHAINSAWSTART,
        CHAINSAWNORMAL,
        CHAINSAWPOGO,
        CHAINSAWATTACK,
        CHAINSAWDASH,
        CHAINSAWJUMP,
        CHAINSAWBUMP,
        CHAINSAWTURN,
        HURT,
        TRICKJUMP,
        NOCLIP,
        CROUCH,
        BACKTOHUB,
        PARRY,
        TIMESUP,
        _length
    }
    
    enum BaddieStates {
        IDLE,
        TURN,
        WALK,
        LAND,
        HIT,
        STUN,
        THROWOBJECT,
        GRABBED,
        PUMMEL,
        KNOCKED,
        RAGE,
        SCREAM,
        THROWN,
        CHASE,
        ATTACK,
        ESCAPESPAWN,
        PIZZAFACEORBIT,
        PIZZAFACELOB
    }
    
    enum BackgroundType {
        BACKGROUND,
        FOREGROUND,
        BACKROUNDZIGZAG,
        BACKROUNDSTILL,
        BACKGROUNDSCROLL,
        UNDEFINED,
        _length
    }
    
    enum AfterImageType {
        MACH,
        SUPERTAUNT,
        BLUR,
        COLOR,
        _length
    }
    
    enum TvStates {
        off,
        enter,
        normal,
        transition
    }
    
    enum CameraStates {
        normal
    }
    
    enum ComboStates {
        DROPIN,
        SETTLE,
        HOLD
    }
    
    enum OptionType {
        TOGGLE,
        MULTIPLE,
        PRESS,
        SLIDE,
        NEWLINE,
        HEADER,
        _length
    }
    
    enum MenuType {
        OPTIONS,
        AUDIO,
        VIDEO,
        GAME,
        CONTROLS
    }
    
    enum MenuAnchor {
        CENTER,
        LEFT
    }
    
    
    enum PizzaStates {
        INTRO,
        DOOR,
        CHASE,
        PHASEWINDUP,
        PHASING,
        SWARMWINDUP,
        SWARM,
        DODGE,
        STUNNED,
        CATCH,
        RECOVERING
    }
    
    enum CellType {
        SOLID,
        SLOPE
    }
    
    enum Challenge
    {
        NONE,
        SHOWTIME
    }

    return;
}