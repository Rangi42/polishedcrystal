dexnav_ChooseWildEncounter:
    farcall Setbadgebaselevel
    ld a, [wtimeofday]
    cp EVE