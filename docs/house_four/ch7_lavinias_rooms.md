# House Four, Chapter Seven: Lavinia's Rooms

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/lavinias_rooms/`. To change one, replace it there and run
`python3 -B tools/install_lavinias_rooms_art.py`. The wall safe is the one from the Library.

Story outline: `docs/house_four_crane_house.md`. The same night, about half past twelve.

The game reads its text from `resources/levels/lavinias_rooms_level.tres` and `resources/objects/*.tres`.

## Numbers

| | The Orangery | Lavinia's Rooms |
|---|---|---|
| Objects | 29 | **30** |
| Locked layers | 25 | **26** (19 containers: 5 need an object, 2 need a code) |
| Hint wait | 160 s | **165 s** |
| Hint circle (radius / offset) | 430 / 230 | **440 / 235** |
| Code hints after | 18 and 21 | **19 and 22** |

## The twist: `scripts/noise_meter.gd`

Everything makes a noise, and noise fills a bar. It empties again with time.

| What | Noise |
|---|---|
| Taking an object | 16 |
| Opening something | 26 |
| Trying a locked thing | 20 |
| A wrong tap | 40 |

A full bar wakes Lavinia: a light goes on under her door, and nothing can be touched for seven seconds. She
never comes in, and nothing is lost. The ear trumpet from Chapter Five pays off here: in the left half of the
room every noise counts half. The mantel clock strikes every 40 seconds, and while it does she hears nothing.

## What the player learns

- The voice on the telephone was Lavinia's. "Is it done?" was meant for Edith.
- The padlock key from the mill doors is on her gold chain. **Closes the thread from Chapter Three.**
- She plans to leave by the boat train in the morning, and to have Walter signed for before she goes.
- Walter telephones the police at Hollowmere. The special still has eight seats, and they will come in it.

## Texts

**Intro:** Walter keeps watch by the door. His mother is dozing in the next room, and every sound you make fills the bar. Be slow, and it empties again. She is deaf on her left, so you can be a little bolder in the left half of the room. When the clock strikes, she hears nothing at all. Find the 30 hidden objects.

**Hook:** Walter lifts the telephone. His burnt hands are quite steady. 'Hollowmere,' he says. 'I want the police. There is a special train still standing in your goods siding. It has eight seats. You will need them all.' Then he gives you the iron key. 'Go down and count them,' he says. Behind the bedroom door, the bed creaks.

**Letter, "Is It Done?":**

I rang Hollowmere twice last night.

The first time, it rang and rang. The second time somebody picked it up and did not speak. I said, 'Edith? Edith, is it done?' I could hear breathing. Edith would have said, 'Yes, Mrs Crane.'

So it is not done.

I have been very patient with everybody. I gave Walter a nursery. I gave Edith a profession. I gave seven people six years more than they were entitled to.

Nobody has ever thanked me.

I leave by the boat train in the morning. I shall miss the view.

I must remember to have Walter signed for before I go.

*- L.C.*

**Journal, "Toby remembers":** She came to Hollowmere once. An old lady with grey gloves. She walked down the ward counting the beds. I said, 'Please, miss, is my mum all right?' She stopped and looked all round the room, to see where the noise was coming from. Then she went on counting.

## Locks

| Container | Needs |
|---|---|
| Jewel case | Jewel Case Key |
| Bureau | Bureau Key |
| Dressing table | Dressing Table Key |
| Prayer stool | Ivory Knife |
| Mirror | Mirror Catch |
| Telephone cupboard | code **4170** |
| Wall safe | code **1907** |

## Objects

| Object | Where | Clue |
|---|---|---|
| Silver Handbell | in the room | One ring of this, and the whole house used to stand up. Walter has stuffed a sock inside it. |
| Mourning Brooch | in the room | It is her husband's hair. Augustus built the lock on the vault himself. He told nobody how it turns, except his son. |
| Crumpled Telegram | in the room | 'EDITH CRANE IN CUSTODY STOP ALL SEVEN SAFE STOP.' It came at breakfast. She has told nobody in the house. |
| Family Bible | in the room | On the first page: 'Lavinia, born 1907.' On the last: seven names, under Deaths, in pencil. Pencil rubs out. |
| Field Glasses | in the room | They are pointed at the ruins of the mill. She has had that view for six years, and she has never drawn the curtain. |
| Telephone Card | in the room | 'Hollowmere, 4170. Ring until she answers.' So the voice on the matron's telephone came from this room. |
| Place Card | in the room | 'Mrs Walter Crane.' It was written for a dinner in 1961. The corners are as sharp as new. It was never put out. |
| White Lily | in the room | It is from the bunch that she sent to Edith. She kept one back, to see how long they would last. |
| Silk Slippers | in the room | Both are worn through at the toes. She stands at that window for hours. She has not been sleeping well either. |
| Glass of Milk | in the room | There is something bitter under the sugar. Mrs Penny has waited six years to carry this tray upstairs. |
| Travelling Case | in the room | 'Mrs A. Smith. Boat train, 07.15.' She isn't going to wait for anyone, not even Walter. |
| Walter's Drawing | Lamp table | 'Me and Mother.' She has kept it for fifty years, in the drawer she opens most. She does love him. That is the worst of it. |
| Jewel Case Key | Powder box | She hides it in the powder. There is a print of her finger in there, very neat. |
| Funeral Veil | Wardrobe | She bought it for seven funerals. The price is still pinned to it. She didn't go to one. |
| Mirror Catch | Hat box | It has been unscrewed from the back of a mirror. A mirror that opens has something behind it. |
| Chauffeur's Note | Letter tray | 'Madam. I waited with you until six and no train came. I would rather not do it again tonight.' |
| Letter to the Engraver | Writing desk | 'You may fill in the eighth plate now. EDITH CRANE, 1991.' It was to go with the morning post. |
| Ivory Knife | Work basket | For cutting the pages of books, and stitches. Something in this room has been sewn up more than once. |
| Dressing Table Key | Footstool | The middle drawer is the only one in here with a new lock. |
| Insurance Claim | Window chest | 'Crane's Mill, total loss by accident: 90,000 pounds.' It was paid in June 1985. So she was even paid for the fire. |
| Bureau Key | Grey urn | The label is in her writing: 'After I am gone.' She is going at 07.15. |
| Ironmonger's Bill | Tea caddy | 'One chain, twelve feet. One padlock. 4 February 1985. Sold to Mrs Crane.' She went and bought it herself. |
| Dismissal List | Paper rack | The butler, the nurse, two footmen, the gardener: all who were awake that night. 'Penny' is crossed out twice, then: 'No. She can cook.' |
| The Chain Key | Jewel case | It fits the padlock that was never opened. For six years she has worn it to dinner. |
| Vault Key | Bureau | The tag says: 'Not to be used again until there are eight.' |
| False Passport | Dressing table | It is Lavinia's photograph, and the name is 'Ada Smith'. Dr Vane once had one just like it made for himself. |
| Mrs Hale's Letters | Prayer stool | Seventy letters, and all of them ask one thing: 'When can I see my boy?' Each has a neat tick. None has an answer. |
| Committal Paper | Mirror | 'Walter Crane is of unsound mind and will be kept from today.' It needs one more signature. It is dated tomorrow. |
| Call Slips | Telephone cupboard | 'Hollowmere, 01.40: no reply. Hollowmere, 02.10: somebody picked it up, and breathed.' That was you. |
| Safety Report | Wall safe | 'Unlock the east floor doors, or people will burn.' She has written on it: 'A watchman costs 60 pounds a week. A chain costs 4.' |

## Test

`godot --path . --disable-vsync --max-fps 120 res://tests/crane_finale_test.tscn -- --room=lavinias_rooms`
