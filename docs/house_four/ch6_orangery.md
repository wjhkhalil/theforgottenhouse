# House Four, Chapter Six: The Orangery

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/orangery/`. To change one, replace it there and run
`python3 -B tools/install_orangery_art.py`.

Story outline: `docs/house_four_crane_house.md`. Straight after the Library, a little after midnight.

The game reads its text from `resources/levels/orangery_level.tres` and `resources/objects/*.tres`.

## Numbers

| | The Library | The Orangery |
|---|---|---|
| Objects | 28 | **29** |
| Locked layers | 24 | **25** (18 containers: 5 need an object, 2 need a code) |
| Hint wait | 155 s | **160 s** |
| Hint circle (radius / offset) | 420 / 225 | **430 / 230** |
| Code hints after | 17 and 20 | **18 and 21** |

## The twist: `scripts/shadow_play.gd`

Eight things lie in the dark and have no name in the list, only "a shadow on the glass". Each one throws a
big shadow on the glass wall. One lamp stands on a rail along the floor; a tap on the rail sends it there.
A shadow always falls away from the lamp, and comes to rest right behind the thing when the lamp is in front
of it. A thing can only be taken when the lamp is close. Trying it in the dark does not count as a wrong tap.

When the last object is found, a ninth shadow walks along the glass and lifts its hand: Walter. The player
meets him for the first time in this ending.

## What the player learns

- Edith wrote to Walter for twenty-five years. Lavinia told the gardener to burn the letters. He buried them instead.
- In June 1965 Walter bought two tickets to Halifax. He did not come. The next year Edith went to Hollowmere.
- Vane's draught was made from white poppies grown here. Walter has not swallowed a drop for a month.
- The gardener carried the seven coffins in 1985: "These were the wrong weight."
- Lavinia has ordered an eighth wreath, and it reads EDITH.

## Texts

**Intro:** The bells have stopped. One low lamp stands on a rail along the floor. Eight things in here you know only by their shadows on the glass. Tap the rail to send the lamp along it: a shadow always falls away from the light. Bring the lamp close to a thing before you take it. Find the 29 hidden objects.

**Hook:** The shadow on the glass was a man. He stands in the doorway, barefoot, with a lantern in his hand. The hand is burnt. Toby has never seen the face, but he knows the hands. 'She's awake,' says Walter Crane. 'Be quiet. Mrs Penny is taking her some hot milk.'

**Letter, "Never Read":**

Walter,

This is my last letter. You have not answered one in twenty-five years, so I expect I shall manage.

Your mother telephoned. She called me 'my dear'. If I bring the seven to her, she says, there is a place for me at last.

I know what I have done. I know all their names. I never said them aloud, because then I would have had to stop.

I still think about the napkin ring. You had it made before I had ever sat down to dinner.

If you had stood up from that table just once, I would never have needed the chair.

Come to the halt. Stand where I can see you.

*- Edith*

**Journal, "Toby remembers":** Sam used to do shadow animals on the ward wall, when the night lamp was low. A dog, a swan, a rabbit for Winnie. One night he did a man with his arms held out. He said, 'Who's that, then?' and nobody knew. I did. I just couldn't think where I'd seen him.

## Locks

| Container | Needs |
|---|---|
| Orange tub | Potting Trowel |
| Fountain | Fountain Key |
| Floor grate | Grate Hook |
| Seed cabinet | Seed Cabinet Key |
| Stove | Stove Key |
| Vanity box | code **1961** |
| Fruit box | code **4207** |

## Objects

| Object | Where | Clue |
|---|---|---|
| Tub Label | in the room | 'Edith's oranges. DO NOT DIG.' It is in the gardener's writing. Walter has dug up every tub but this one: he could not read it in the dark. |
| Old Thermometer | in the room | It is falling. Nobody has fed the stove since the bells rang. For the first time in years, this house is not being looked after. |
| Fallen Orange | in the room | Lavinia counts them every morning. Toby puts it in his pocket. 'Let her count that,' he says. |
| Dented Watering Can | in the room | It smells sweet and bitter. Walter poured his cup away in here too. Not one plant near it is still alive. |
| Garden Shears | in the room | There is one bright new notch in the blade. Somebody has tried to cut through a chain with them, down at the vault. |
| Empty Bird Cage | in the room | 'Edith's finch. Let go in 1961.' On the day she came to live upstairs, she opened the cage. |
| Hand Fork | in the room | Now you know what wore out the fingers of Walter's gloves. He has been digging in here at night, tub by tub. |
| Wire Crane | in the room | They even taught the ivy to grow into a crane. It has strangled everything but the beak. |
| Wedding Glass | in the room | 'E. & W.' There were two of them. This one was used. Lavinia sent the other back to the shop. |
| Cupid's Arrow | in the room | It broke off the statue in the fountain. He is still aiming at the chair where Edith used to sit. |
| Straw Hat | in the room | The band says 'Head Gardener'. He was sent away the week after the fire. He left his hat, and a few other things, for someone to find. |
| Planting List | Seed box | 'Fig 7. Lime none. Orange 4. Lemon 2.' He was a careful man. He wrote everything down, and hid most of it. |
| Stove Key | Flower pot | It opens the stove. It was at the bottom of a flower pot, which is not where you keep a stove key. |
| Potting Trowel | Bench drawer | The gardener's own, wrapped in an oily rag. Walter never found it. He dug with his hands. |
| Seed Cabinet Key | Glove box | A label is tied to it: 'White poppies, top row. For the doctor only.' |
| Florist's Card | Flower bucket | 'Seven wreaths as before, and one more. The new one to read: EDITH.' It was ordered on Monday. |
| Medicine Bottle | Wicker chair | 'Mr W. Crane. One spoonful at 21.45. R. Vane.' It is still nearly full. He has not swallowed a drop for a month. |
| Picnic Photograph | Hamper | 'Mill families' picnic, 1979.' Walter is sitting on the grass with a little boy on his knee. Toby looks at it. 'That's me,' he says. |
| Fountain Key | Tool chest | It empties the fountain. It hasn't been turned since something was thrown into the water. |
| Grate Hook | Soil bin | It lifts the grate in the floor. The gardener used the space under it for things that Mrs Crane wanted burnt. |
| House Rules | Plant stand | Added in ink: 'Mrs Walter Crane may use the orangery from two until three, if we have no guests.' |
| Blue Cup | Nest box | Toby knows this cup. Mrs Penny has sent something hot down to Walter. This time she has put nothing in it. |
| Unopened Letters | Orange tub | Twenty-five years of letters, from Edith to Walter. 'Burn these,' Lavinia had told the gardener. He couldn't. |
| Walter's Ring | Fountain | 'E. & W. 1961.' His mother took it off his finger while he slept. He has been looking for it ever since. |
| Two Boat Tickets | Floor grate | 'Two to Halifax, June 1965. Mr and Mrs W. Crane.' She stood on the quay until dark. The next year she went to Hollowmere. |
| Poppy Seeds | Seed cabinet | 'White poppy, for R.V.' So Dr Vane's draught began in here, among the oranges. |
| Half-Burnt Note | Stove | 'Mother, either my wife sits at this table or I do not.' It was written in 1961. He lit the match himself. |
| Lavinia's Promise | Vanity box | 'My dear Edith. Bring me all seven, and you shall have your place. L.' It came with white lilies. Nobody had ever sent her flowers. |
| Gardener's Note | Fruit box | 'April 1985. I carried seven coffins down to the vault. I have carried coffins before. These were the wrong weight.' |

## Test

`godot --path . --disable-vsync --max-fps 120 res://tests/crane_finale_test.tscn -- --room=orangery`
