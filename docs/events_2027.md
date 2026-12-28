# The Forgotten House: 2027 Event Calendar

Each event is a date-gated house (same system as `scripts/holiday_event.gd`) plus a
Play Console **Promotional Content** card. Submit each card about **2 weeks** before it starts
(at least 4 days early). One card can run for at most 4 weeks.

| # | Dates | Event | Rooms | Store card |
|---|---|---|---|---|
| 1 | Dec 24 – Jan 10 | Holiday Special: The Winter House | 5 (already built) | Limited-time event |
| 2 | Feb 1 – Feb 16 | Valentine's: The Lovers' Letters | 5 | Limited-time event |
| 3 | Feb 25 – Mar 14 | Nights of the Crescent (Ramadan → Eid, ~Mar 9–10) | 4 (built, not released) | Limited-time event |
| 4 | Mar 20 – Apr 11 | Easter: The Egg Hunt at Ashworth Gardens (Easter is Mar 28) | 4 (all built) | Limited-time event |
| 5 | May | House Four launch | full house | Major update |
| 6 | Jun 15 – Aug 31 | Summer: The Sixteenth Horse (the fair and the seaside hotel; opens Jun 15, Jul 13 and Aug 10) | 5 (all built) | 3 cards (4-week limit each) |
| 7 | Oct 1 – Nov 2 | Halloween: The Haunted Wing ⭐ | 4–5 | Limited-time event |
| → | Dec 24 | Winter House returns | +1 new room | Limited-time event |

## Event notes

- **Valentine's: The Lovers' Letters**: **built, 5 rooms.** Two young people write to each other in
  secret at Ashworth Manor, until somebody starts tearing up the letters. See `valentines_lovers_letters.md`.
- **Nights of the Crescent**: night bazaar, rooftop at iftar. Moonlit darkness, with items
  visible only under lanterns. Starts after Valentine's ends, to avoid overlap (Ramadan begins ~Feb 8).
- **Easter: The Egg Hunt at Ashworth Gardens**: garden, greenhouse, hen house, chapel. Eggs hidden in every room.
  See `easter_egg_hunt.md`.
- **House Four**: the next main house.
- **Summer: The Sixteenth Horse**: somebody has stolen the best horse from the carousel on Gullhaven pier. Fairground, fortune
  teller's tent, hotel lobby, pier at low tide, lighthouse ball. Opens in three parts. See `summer_missing_horse.md`.
- **Halloween: The Haunted Wing**: the manor's sealed east wing, crypt, séance room. Ghost patrol
  (`patrol_lantern.gd`), bats (`bat_colony.gd`), candles blown out (`candle_lights.gd`).
  The most important event of the year.

## Build order

1. Valentine's (due first)
2. Nights of the Crescent
3. Easter
4. Halloween (start early in summer)
5. Summer event
6. House Four alongside, for the May launch
