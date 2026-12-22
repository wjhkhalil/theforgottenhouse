# House Four, Chapter Three: The Nursery

Status: **playable, with stand-in art drawn in code.** Still needed: final artwork and sound.
Story outline: `docs/house_four_crane_house.md`. The same night, shortly before midnight.

The game reads its text from `resources/levels/nursery_level.tres` and `resources/objects/*.tres`.

## Numbers

| | The Servants' Hall | The Nursery |
|---|---|---|
| Objects | 25 | **26** |
| Locked layers | 21 | **22** (15 containers: 5 need a key, 2 need a code) |
| Hint wait | 140 s | **145 s** |
| Hint circle (radius / offset) | 390 / 210 | **400 / 215** |
| Code hints after | 14 and 17 | **15 and 18** |

## The twist: `scripts/clockwork_toys.gd`

Six wind-up toys wander the floor, each carrying an object. Click a toy to catch it, then click the
object to take it. A caught toy wriggles free after 4 seconds, and only one can be held at a time.
A toy that has lost its object runs down. Catching a toy is never a wrong tap.
In the story, Walter wound them so that his mother, listening below, would think he was playing.

## Texts

**Intro:** The door was locked from the outside. The room is moving: Walter has wound up every toy he owns. Six of them are carrying something. Catch a toy, then take what it holds before it wriggles free. You can only hold one at a time. Find the 26 hidden objects.

**Hook:** Behind the cupboard a small door stands open, and cold air comes through it. There are footprints in the dust: a grown man's, with no shoes on. On the main stairs a board creaks. It is almost midnight.

**Letter, "Under the Rocking Horse":**

I don't know who will read this. Nobody comes up here but Mother.

There was a chain on the east floor door. I told her in March that somebody would die of it. She said I was tired.

On the night, I found a saw. It takes eleven minutes to cut through a chain. I know, because I have counted them every night since.

Seven came out. I carried the boy. I thought I had saved them.

Then Mother sent for Robert Vane. In the morning she told me all seven had died of the smoke. I wept, and they gave me a cup of something.

Tonight I heard her on the telephone. She said, 'All seven.'

The dead do not take trains.

*- Walter*

**Journal, "Toby remembers":** I got one thing wrong. I said nobody came. But I could hear a saw on the other side of the door. It went on for ages. Then the door opened, and a man put his arms right through the fire and got hold of me. His sleeves were burning. I never saw his face. I always thought I had dreamed him.

## Locks

| Container | Needs |
|---|---|
| Wardrobe | wardrobe key |
| Money box | code **1936** |
| Toy box | toybox key |
| Dolls house | tiny latchkey |
| Toy theatre | clockwork key |
| Rocking horse | button hook |
| Strongbox | code **2240** |

The money box code is a small sum: he was six in 1942, so he was born in 1936.

## Objects

| Object | Where | Clue |
|---|---|---|
| Alphabet Blocks | in the room | They are turned to face the drive: H, E, L, P. In six years, nobody who looked up ever said a word. |
| Height Chart | in the room | 'Walter, six years old today. 1942.' There is a mark for every birthday since. The top one is from this year. |
| Dead Fern | in the room | The soil smells bitter. It was the fern that drank Walter's cup every night, not Walter. |
| Ball of Kite String | in the room | He has been measuring the drop from the window. Thirty-one knots. |
| Button Hook | in the room | For small tight things: boots, gloves, and stitches that somebody has sewn up in a hurry. |
| Wardrobe Key | carried by the mouse | Walter is fifty-five. They still lock up his clothes, so that he can't dress to go out. |
| Toy Box Key | carried by the duck | The paint is new on the handle and worn off the teeth. He opens that box often. |
| Manager's Badge | carried by the elephant | 'CRANE'S MILL. W. CRANE, MANAGER.' It was not taken from him. He tore it off. |
| Clockwork Key | carried by the drummer | Every toy was wound within the hour. Whoever is listening downstairs thinks that Walter is playing. |
| Window Catch | carried by the clown | He gave up on the window. There are bars outside, painted white so that they look like a pattern. |
| Folded Message | carried by the engine | 'Edith. Whatever she has promised you, do not get on that train. W.' It never left this room. |
| Rope of Ties | Window seat | Twenty feet of it. The string has thirty-one knots. He was eleven feet short. |
| Stuffed Nightcap | Bedcovers | From the door it looks like a sleeping man. The blankets are still warm. |
| Anniversary Card | Bedside drawer | 'To Edith. Thirty years. I should have stood up from the table.' He writes one every year, and has nowhere to send it. |
| Burnt Coat | Wardrobe | It hangs among the sailor suits. Both sleeves are burnt to the elbow. He put his arms into the fire. |
| Ark Animals | Noahs ark | A name is pencilled on each: Toby, Ruth, Albert, Ivy, Sam, Dora, Winnie. He thinks he is mourning them. |
| Tiny Latchkey | Button tin | It fits a front door four inches high. |
| Mill Time Card | Money box | 'W. Crane. Friday 12 April 1985. Out: 22.40.' The night of the fire. So he was there. |
| Cotton Gloves | Toy drum | A doctor gives you these for burns. The fingertips are worn right through. He has been digging at something. |
| Toy Mill | Toy box | He has tied the little doors of the east floor shut with black thread. He wanted somebody to see it. |
| Little Floor Plan | Dolls house | The doll's house is this house. Behind the nursery cupboard there is a small door, into the Long Gallery. |
| Copybook | School desk | 'There was no chain. There was no chain. There was no chain.' Five hundred times, in a grown man's hand. |
| Paper Queen | Toy theatre | She has Lavinia's face, cut from a photograph. Her strings run down to a little paper boy. |
| Manager's Keys | Rocking horse | Every door in the mill has a key here, and a label. There is none for the chain. His mother kept that one. |
| Night Check Card | Dolls pram | 'Ten: asleep. Eleven: asleep.' The next line is midnight, and it is blank. She will be up here soon. |
| Cut Chain | Strongbox | The padlock never opened. One link has been sawn through, from the outside. This is how the seven got out. |
