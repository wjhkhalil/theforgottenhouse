# Easter Event: The Egg Hunt at Ashworth Gardens (story outline)

Status: **four rooms agreed (2026-12-26).** **All four rooms are built and tested on a computer** (not on a phone yet).
The four effects are built. All 56 pictures are done. Test: `tests/easter_test.gd`.
Live Mar 20 to Apr 11, 2027 (Easter Sunday is Mar 28). Store card due about **Mar 6**.
4 rooms, 35 things to find (8, 9, 9 and 9; keys that open something in the same room are counted).
House id (planned): `easter_gardens`, title `"Easter Special: The Egg Hunt at Ashworth Gardens"`.

## 1. The idea

Easter Sunday, 29 March 1970. Every year Mr Wren, the gardener, hides twelve painted eggs and one gold one, and
the village children come at noon to find them. This morning not one egg is where he put it.

The player has until noon to find the eggs, and to find out who has been moving them.

**The last line is the surprise:** there is one more egg than anybody knows about.

## 2. The truth (the writer's secret)

- **Mr Wren** hid the eggs on Saturday night. He put them high up, because last year the little ones found
  them all in four minutes.
- **Pip Marlow** is eight, and walks with a stick and a leg brace. Last year every egg was up a ladder or in
  a tree. He went home with an empty basket and said that he did not mind. This year he has said that he is "busy".
- **Eleanor and Mara**, the twins of the house, are seven. At dawn they moved every egg low down, where Pip could
  reach it. They told nobody, because Pip would be cross.
- Pip was not busy. He was in the chapel porch before it was light, with a flask and field glasses, and he saw them do it.
- He was cross. Then he moved every egg **again**, to the places that nobody looks: underneath and behind.
  Nobody knows those places better than somebody who has to sit down a lot.
- He put the gold egg back in Mr Wren's own prize box, because nobody looks for a lost thing in the place where it belongs.

**Theme:** do not make the game easier for somebody. Ask them to play.

**Tone:** sunny and funny, a small whodunnit. No villain, no crime, no ghosts and nothing sad for long. It comes straight
after two quiet, tender events, so it should be the one that makes people smile.

## 3. Rules that keep it safe

- **No spoilers for the main houses.** It never mentions Greaves, the lake or what happened to Mara.
- **No spoilers for Valentine's.** Its last line is who the twins' parents are. Here they are only "Mother" and "Father", and
  the gardener is only "Mr Wren". Nobody calls him Grandfather.
- **Pip is not a figure of pity.** He is the cleverest person in the story, and he wins. No illness is named.
- **Nothing sacred is a game piece.** No cross, altar, Bible or hymn book as an object, a clue or a hiding place.
  The chapel is a sunny place with flowers and doves in it.
- **It is a different chapel** from the Island Chapel in House Two: a tiny one in the manor's own garden.
- **They are different gardens** from Valentine's: a walled kitchen garden and a working greenhouse, not the rose garden and the conservatory.

## 4. The four rooms

| # | Room | Light | Twist | Script |
|---|---|---|---|---|
| 1 | **The Walled Garden** | early spring sun | five painted eggs to collect as well as the objects | `egg_hunt.gd` (new, small) |
| 2 | **The Greenhouse** | sun and cloud | some things can be taken only while the sun is on them | `sweeping_beam.gd` |
| 3 | **The Hen House** | dusty sunbeams through the slats | four hens sit on things: when a hen clucks and stands up, take what is under her before she sits down | `bell_board.gd` as hens |
| 4 | **The Garden Chapel** | sun through plain coloured glass | doves sleep in the roof: careless clicks wake them. A code lock | `bat_colony.gd` as doves |

**The eggs** are in all four rooms: 5, 3, 2 and 2. They are one line in the list, "Painted Eggs", with a count.
None of these four twists has been in an event before.

### Room 1: The Walled Garden

**Intro:** *"Mr Wren hid his Easter eggs last night, and this morning somebody has moved them all. Find the 5 painted
eggs and the other hidden objects: 8 in all."*

| Object | Where | Clue |
|---|---|---|
| Painted Eggs (5) | all over the garden | Mr Wren hid these up high. Every one of them is now underneath something. |
| Empty Nest | in the fork of the apple tree | He made it out of straw, for an egg. It is too high to reach without standing on something. |
| Milking Stool | behind the wheelbarrow | This is what they stood on. Two pairs of small muddy feet, side by side. |
| Wellington Boot | under the potting table, behind its leg | 'E' is inked inside. Its owner went home with an 'M' boot on the other foot. |
| Tin of Gold Paint | on the potting table, behind the flowerpots | There is only enough for one egg. He paints that one last, when nobody is looking. |
| Hen's Egg | nesting box (opens) | This one is real. One of the hens has been using the wrong box. |
| Rubber Stick Tip | in the earth behind the low box hedge | It is off the end of a walking stick, and worn on one side. Mr Wren does not use a stick. |
| Greenhouse Key | on a nail, behind the climbing pear | It is always on the top nail. Today it is on the bottom one. |

**Letter, "Pinned to the Garden Gate":**
> To whoever is up early,
> Last night I hid twelve painted eggs and a gold one, and this morning not one of them is where I put it.
> I am not saying that it was the hens. I have spoken to the hens.
> The children come at noon. Please find what you can, and please do not tell anybody that I have lost
> thirteen eggs in my own garden.
> *- J. Wren, Head Gardener*

**Hook:** *The greenhouse is already warm. Inside, somebody small has been moving the flowerpots.*

### Room 2: The Greenhouse

**Intro:** *"Clouds are crossing the sun. Some things in here are too dim to make out: click them while the sunlight is on
them. Find the 3 painted eggs and the other hidden objects: 9 in all."*

| Object | Where | Clue |
|---|---|---|
| Painted Eggs (3) | all over the greenhouse | Two sets of small fingerprints in the paint. And on top of them, a third. |
| Folding Ruler | behind the seed trays | It is folded to three feet. Somebody has been working out how high a person can reach sitting down. |
| Jam Sandwich | on the shelf, behind a fern | Two bites are gone, from two different ends. |
| Yellow Ribbon | on the handle of the watering can | Tied in a double knot. Only two people in this house tie it like that. |
| Last Year's Photograph | behind the clay pots | 'Egg Hunt, 1969.' All the others are holding up an egg. The boy with the stick holds up an empty basket. |
| Pip's Reply | under the bench, by a sack of soil | 'Thank you, but I am busy on Sunday.' He has gone over the word 'busy' twice. |
| Seed Drawer Key | upside-down flowerpot on the bench (opens) | Mr Wren keeps a key under a pot, in a room with two hundred pots. |
| Egg Plan | seed drawer (opens with its key) | 'Garden 5. Greenhouse 3. Hen house 2. Chapel 2. And one gold.' Beside every one he has written 'high up'. |
| Hen House Key | the same drawer | The label says 'Knock first.' |

**Letter, "A Solemn Promise":**
> We have moved the eggs. We are not sorry.
> Last year they were all up ladders, and Pip got none. He said that he did not mind, and he did.
> So now every egg is low down, and in plain sight, and he will find lots.
> We will not tell him, because he would be cross. We will not tell Mr Wren, because he would be crosser.
> *- Signed twice, E. and M.*

**Hook:** *But not one egg was in plain sight. After the twins had finished, somebody moved them all again. In the hen house, there is a great deal of clucking.*

### Room 3: The Hen House

**Intro:** *"Four hens are sitting on things that are not eggs. When a hen clucks and stands up, take what is under her before
she sits down again. Find the 2 painted eggs and the other hidden objects: 9 in all."*

| Object | Where | Clue |
|---|---|---|
| Painted Eggs (2) | behind the straw bale, and behind the water trough | Somebody has tucked them in very carefully, so that they would not get cold. |
| Hen Book | under Mabel | 'Mabel, Doris, Joan and the Duchess.' Underlined twice: 'Do not move the Duchess.' |
| Crayon Drawing | under Doris | The twins drew it. A boy with a stick is holding a basket, and it is piled up to his chin with eggs. |
| Leather Strap | under Joan | It is off a leg brace. He stopped here to change it for a new one, and carried on. |
| Feed Bin Key | under the Duchess | Naturally. |
| Bag of Corn | behind the water trough | Half empty. Somebody has been paying the hens to keep quiet. |
| Pip's Basket | feed bin (opens with its key) | It is the basket from the photograph, and it is still empty. He has not come to collect eggs. |
| Chalk Slate | the same bin | 'Ten done, three to go.' Two for the chapel, and a gold one. |
| Chapel Door Key | on a nail, behind the ladder | The label says 'Mind the doves.' |

**Letter, "To the Hens":**
> Dear hens,
> Thank you for budging up. Please do not tell Mr Wren. He will ask you. He asks you everything.
> The twins mean it kindly, and that is the trouble. I would rather find one egg that was hard than twelve that
> had been put out for me.
> So I am making it hard. They will be furious. It is going to be the best one ever.
> *- A friend*

**Hook:** *Across the grass, in the chapel porch, somebody who is busy on Sunday is pouring himself a cup of cocoa.*

### Room 4: The Garden Chapel

**Intro:** *"Doves are asleep in the roof. Search gently: careless clicks wake them, and nothing can be picked up while
they fly. Find the 2 painted eggs and the other hidden objects, 9 in all, and open Mr Wren's prize box."*

**Prize box code: 5322.** Prompt: *"This year's eggs: garden, greenhouse, hen house, chapel."*
- 1st hint: *"Mr Wren wrote all four numbers on his egg plan, in the greenhouse."*
- 2nd hint: *"Garden 5, greenhouse 3, hen house 2 and chapel 2: 5322."*

| Object | Where | Clue |
|---|---|---|
| Painted Eggs (2) | all over the chapel | You only see them if you sit on the floor. |
| Pip's Stick | on the floor, behind the end of the right pew | The rubber tip is missing. He left it here, because without the tip it taps. |
| Flask of Cocoa | behind the pillar | Still warm. Somebody who was 'busy' has been here since before it was light. |
| Field Glasses | on the window ledge, behind the flower jar | They point at the walled garden. He watched the twins move every egg. |
| Flat Cap | on the back of the left pew, behind its end | 'P. Marlow'. There is straw in it, and a smear of blue paint. |
| Two Bunches of Primroses | in the stone basin by the door | They are exactly the same size. He has counted, because twins do. |
| Pip's Map | flower box (opens) | Crosses all over it, and every one of them under something. Beside each he has written 'Nobody looks here'. |
| Prize Rosette | prize box (code) | 'Best Finder.' Somebody has crossed out 'Finder' and written 'Hider'. |
| The Gold Egg | the same box | Nobody looks for a lost thing in the place where it belongs. |

The Gold Egg can be taken only when the other eight have been found.

**On-screen moment:** the bell strikes noon, all the doves fly out of the door at once, and coloured light fills the chapel (`noon_light.gd`).

**Ending:** *"You put them all where I could reach," says Pip. "It was far too easy. So I fixed it." The twins look at each
other. "Will you fix it next year as well?" says Mara.*

**Final letter, "One Year Later":**
> Dear friend,
> The twins said sorry for making it easy. I said sorry for making it impossible. Mr Wren said that he was
> sorry he had ever bought the paint.
> I never wanted the eggs to be lower. I wanted somebody to ask me to play.
> So this year I hid them. You would be surprised what people do not look under.
> They found all twelve, and the gold one, and they have gone in to tea very pleased with themselves.
> I have not told them about the fourteenth.
> *- Pip Marlow, Head Hider*

## 5. What has to be built

- **Merge (done 2026-12-26):** `crescent-event` into `easter-event`. The list of events, `held_back` objects and the settings for
  messages are only on that branch (it includes `valentines-event`). `main` is not touched.
- **Event entry (done):** dates, rooms and menu text in `holiday_event.gd`.
- **Main menu (done):** a new look (`"blossom"`): blossom falling in sunlight. The petals of Valentine's can be reused in white and pink.
- **`egg_hunt.gd` (done):** loose eggs that count towards one object in the list. It works like `torn_pieces.gd`. Hints must
  point at an egg that has not been found yet.
- **`sweeping_beam.gd` (done):** its light and its messages are a lighthouse's. Make both a setting, for warm sun and soft cloud.
- **`bat_colony.gd` (done):** it draws bats. Add a picture setting for doves, and make its messages a setting.
- **`bell_board.gd` (done):** it draws bells and shutters. Add a picture setting for a hen that sits and stands, and make its messages a setting.
- **`noon_light.gd` (done):** the gold egg waits for the other eight, then the bell strikes twelve and the coloured light comes up.
- **Object ids:** `chapel_key`, `old_photograph` and `binoculars` are already used, so these get ids of their own.
- **Pictures, 56** (15, 13, 13 and 15): 4 backgrounds, 31 objects, 4 egg patterns, 1 list picture for the eggs, 12 for the
  6 containers (closed and open), 2 hens and 2 doves. The game recolours the 4 patterns into 12 different eggs.
  The menu and the store card reuse the Walled Garden background.
- **Sound (optional):** birdsong, hens, wings and a small bell.
- **Tests:** a test like `crescent_test.gd`, plus one that the dates of the four events do not overlap.
- **Calendar:** update `events_2027.md` after the merge, because the other branches change the same lines.

**Numbers to keep the same everywhere:** 12 painted eggs (5, 3, 2, 2) and 1 gold, so 13. The hunt is at noon. It is 1970, and the
photograph is from 1969. The twins are seven and Pip is eight.
The four hens are Mabel, Doris, Joan and the Duchess.

## 6. Difficulty

It rises from room 1 to room 4: the wait between hints is 25, 30, 35 and 45 seconds, and the hint circle gets wider (140 to 180).
The prize box gives its first help after 4 wrong codes, and the answer after 7.

## 7. Target dates

| By | What |
|---|---|
| Feb 12 | All 56 pictures made (the Walled Garden first) |
| Feb 26 | Rooms built and tested, also on a phone |
| Mar 6 | Store card sent, room packs uploaded, app version sent for review |
| Mar 20 | Live |

Valentine's (Feb 1) and Crescent (Feb 25) go live first, and their app version must not wait for this.

## 8. Decisions

1. Four rooms (the user, 2026-12-26). The calendar still says 3, and is corrected after the merge.
2. The twins moved the eggs to help Pip, and Pip moved them again because it was too easy.
3. It is set at Ashworth Manor in 1970, with the twins from House One as children.
