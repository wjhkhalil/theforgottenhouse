# House Four, Chapter One: Crane Halt — Chapter Script

Status: **writing done, not yet built.** Story outline: `docs/house_four_crane_house.md`.
Date in the story: the night after Hollowmere, autumn 1952.

---

## Numbers (one step up from Ward Seven)

| | Ward Seven | **Crane Halt** |
|---|---|---|
| Objects | 23 | **24** |
| Locked layers | 14 (12 containers, 2 code locks) | **15** (12 containers, 2 code locks, 1 key lock) |
| Room size | two screens wide | **two screens wide** (a long platform) |
| Hint wait | 130 s | **135 s** |
| Hint circle | 370 / 200 | **380 / 205** |
| Code hints after | – | **10 and 13 wrong tries** (verify against Ward Seven's codes when building) |

## The twist: the shunting train (`shunting_train.gd`)

A small goods engine shunts three open wagons up and down the siding, all the time.
- **5 objects** ride in the wagons. They can only be clicked while their wagon is on screen and **stopped**. A click on a moving wagon does nothing: steam puffs and a short whistle play, but it is not counted as a miss.
- One cycle: pull in (6 s), stop (8 s), pull out (6 s), out of sight (6–10 s, random).
- The wagons stop in front of the waiting room, so the player sees the pattern from the first pass.
- Inspector settings: wagon stop positions, timings, which objects ride in which wagon.
- Phone: a drag while a wagon passes is still a look-around, never a click.
- Notice on the first click at a moving wagon: **"Too Fast"** — *"Wait for the wagons to stop."*

## Room texts

**room_name:** `Crane Halt`

**intro_message:**
> Edith tore up eight tickets to the coast: she meant to take the seven "some other way". The
> railway's books show one special that night, from Hollowmere's goods siding to a stop on no
> public timetable, with no town for it to serve. Rain on the gas lamps, a goods engine
> shunting in the dark. The platform is two screens long: look left and right. Things ride in
> the wagons, so wait for them to stop. Find the 24 hidden objects.

**chapter_title:** `House Four - Chapter One Complete`

**chapter_hook:**
> On the hill above the halt, a motor car's headlamps sweep across the trees and stop at a pair
> of iron gates. Beyond them, in a great dark house, one window is lit.

## Locks

| Lock | Type | Answer | Where the answer is |
|---|---|---|---|
| Stationmaster's office door | code | **0250** | the arrivals slate: *"Special from Hollowmere. Arr. 02.50. FOR THE FAMILY."* (0125 is already the Matron's Office code) |
| Parcels safe | code | **1908** | the brass plaque: *"Crane Halt. Built for the Crane family, 1908."* |
| Lost-property cage | key | the **cage key** | in the stationmaster's office |

**Code hints, office door:** 1st *"A special train was due here the night Ward 7 emptied. When did it arrive?"* · 2nd *"The slate by the waiting room door gives the time. Leave out the dot."*
**Code hints, parcels safe:** 1st *"The safe is as old as the halt."* · 2nd *"Read the brass plaque on the station wall."*

## Containers (12)

1. Ticket window drawer
2. Waiting room bench locker
3. Fire bucket (under the sand)
4. Porter's trolley trunk
5. Lamp-room cupboard
6. Signal-box lever cabinet
7. Milk churn
8. Stationmaster's office door (**code 0250**)
9. Stationmaster's desk drawer (inside the office)
10. Parcels safe (**code 1908**)
11. Lost-property cage (**cage key**)
12. Mail sack in wagon two (opens only while the wagon is stopped)

## The 24 objects

Each clue points somewhere: a later object, a lock, the letter or a later chapter (→).

### Out on the platform (8)
| # | Object | Description | Clue (shown on pickup) | Hint |
|---|---|---|---|---|
| 1 | **Special Train Pass** | A railway pass, damp. | *"'Special. Hollowmere goods siding to Crane Halt. Eight persons.' This was Edith's 'other way'."* → House Three's torn tickets | Caught in the edge of the platform, by the lamp post. |
| 2 | **Brass Plaque Rubbing** | A pencil rubbing on thin paper. | *"'Crane Halt. Built for the Crane family, 1908.' A station for one family."* → safe code | Tucked behind the noticeboard. |
| 3 | **Arrivals Slate** | A small chalk slate. | *"'Special from Hollowmere. Arr. 02.50. FOR THE FAMILY.' No other train is written on it."* → door code | Leaning by the waiting room door. |
| 4 | **Gas Lamp Key** | An iron key with a T handle. | *"For turning lamps on and off. Someone put out every lamp at the far end last night."* → letter (lamps out) | Hanging on a hook on the lamp post. |
| 5 | **Car Tyre Print** | A plaster cast of a tyre track. | *"A heavy motor car waited in the lane. Its tracks go up the hill road."* → the hook | In the mud past the gate, at the right end. |
| 6 | **Porter's Cap** | A cap with a faded badge. | *"'Crane Halt'. There's no porter here now. The cap has been on the peg a long time."* → no porters | On the bench in the waiting room. |
| 7 | **Rain-Soaked Glove** | A woman's black kid glove. | *"Good leather and a monogram: L.C. Not a glove anyone loses on purpose."* → Lavinia | Beside a puddle under the canopy. |
| 8 | **Pocket Watch Chain** | A broken gold chain. | *"The watch is gone. The fob is a little crane bird in gold."* → the family | Under the edge of the porter's trolley. |

### Riding in the wagons (5, only while stopped)
| # | Object | Description | Clue | Hint |
|---|---|---|---|---|
| 9 | **Mill Badge** | A tin badge on a pin. | *"'Crane's Mill, East Floor, No. 112.' Toby goes very quiet. 'That's mine.'"* → mill, ch 4 | In the first wagon, among the coal. |
| 10 | **Bale Hook** | A rusted mill hook. | *"The kind the mill workers carried. Someone has filed off the owner's mark."* | In the first wagon, by the side boards. |
| 11 | **Coffin Plate** | A small brass plate, blank. | *"New, never engraved. There were seven more like it in the wagon's empty crate."* → the vault, ch 8 | In the second wagon. |
| 12 | **Mail Sack Tag** | A canvas label. | *"'To be called for: The House.' Not a name. Just The House."* | In the second wagon, on the mail sack. |
| 13 | **Pair of Blankets** | Grey blankets, folded tight. | *"Hollowmere's laundry mark. They were sent on ahead, for eight people."* → House Three | In the third wagon. |

### Locked away (11)
| # | Object | Found in | Description | Clue |
|---|---|---|---|---|
| 14 | **Lamp Wick Box** | lamp-room cupboard | A tin of new wicks. | *"Bought new, and never used. Whoever put the lamps out last night meant to light them again tonight."* |
| 15 | **Signal Card** | signal-box lever cabinet | A card of signal orders. | *"'Special to stop at Crane Halt. All signals clear. No entry in the book.'"* |
| 16 | **Sand-Covered Key Tag** | fire bucket | A wooden tag, no key. | *"'Office.' Someone took the key and left the tag. The office door has a lock with numbers too."* → office door |
| 17 | **Milk Ticket** | milk churn | A dairy delivery ticket. | *"'Crane House. Extra milk, 8 persons, from Saturday.'"* → eight |
| 18 | **Thermos Flask** | porter's trolley trunk | Still a little warm. | *"Sweet tea, laced with something bitter. The smell is the same as in the dispensary at Hollowmere."* → Vane's laudanum, ch 6 |
| 19 | **Ticket Stubs** | ticket window drawer | Seven return halves. | *"Seven tickets back to Hollowmere, never handed out. No one was meant to go back."* |
| 20 | **Stationmaster's Log** | desk drawer (office) | A ledger, open. | *"Last night: 'Special ordered by the House. Car to meet. Lamps out. Mrs Crane by telephone.'"* → the telephone, ch 7 |
| 21 | **Cage Key** | office, on the wall board | A small iron key. | *"Labelled 'Lost Property'."* → the cage |
| 22 | **Wedding Photograph** | parcels safe | Half a photograph, cut. | *"A groom outside a church: Walter Crane. The bride has been cut away."* → ch 2 |
| 23 | **Visiting Card** | parcels safe | A cream card. | *"'Mrs Augustus Crane, Crane House.' Written on the back: 'Edith. The car will be there. L.'"* → Lavinia |
| 24 | **Child's Shoe** | lost-property cage | A worn small boot. | *"Mill children wore boots like this. A label: 'Found at the Mill, 1946. Not claimed.'"* → the fire, ch 4 |

## Toby's memory (journal entry, unlocked on finish)

> I worked at Crane's Mill from when I was twelve. On the east floor you could hear the trains
> stop at the halt below. We used to say the trains were for the family and the stairs were
> for us. The night of the fire, I heard the whistle, and then I heard the doors.

## Final letter

**final_letter_title:** `Instructions to the Stationmaster`

**final_letter_text:**
> Mr Pruitt,
>
> A special will stop at the halt tonight at a little before three. You will not be needed.
>
> The car will meet the carriage. There are to be no porters, and the lamps at the far end are
> to be out. There will be eight passengers. None will need a return.
>
> Enter nothing in your book. If anyone asks, there was no train.
>
> You have had a house on our land for thirty years, Mr Pruitt. I trust you will want another
> thirty.

**final_letter_signature:** *(none: written on Crane House notepaper, unsigned)*

## Before building: checks

- [x] House Three: the eight tickets were to the coast and torn up (`eight_tickets.tres`); Crane Halt is the "other way". Matches.
- [ ] Check the new numbers pass `tests/gameplay_test.gd` against Ward Seven.
- [x] 0250 and 1908 are not used by any lock in Houses One to Three.
