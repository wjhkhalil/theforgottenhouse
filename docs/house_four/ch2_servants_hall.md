# House Four, Chapter Two: The Servants' Hall

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/servants_hall/`. To change one, replace it there and run
`python3 tools/install_servants_hall_art.py`.

Story outline: `docs/house_four_crane_house.md`. The same night as Crane Halt.

The game reads its text from `resources/levels/servants_hall_level.tres` and `resources/objects/*.tres`.

## Numbers

| | Crane Halt | The Servants' Hall |
|---|---|---|
| Objects | 24 | **25** |
| Locked layers | 20 | **21** (14 containers: 5 need a key, 2 need a code) |
| Hint wait | 135 s | **140 s** |
| Hint circle (radius / offset) | 380 / 205 | **390 / 210** |
| Code hints after | 13 and 16 | **14 and 17** |

## The twist: a list of shadows

`objective_silhouettes` in the level file turns the object list into a grid of black shapes. A name
appears only when the object is found. The room is full of ordinary kitchen things that match no
shape (`CLUTTER` in `scripts/servants_hall_art.gd`), and taking one counts as a wrong tap.

**For the final art:** every object needs a clear outline that can't be mistaken for another one,
and the painted clutter must not match any shape in the list. The shape is made from the object's
own picture, so no extra shadow pictures are needed.

## Texts

**Intro:** Mrs Penny, the cook, opens the back door before you can knock. 'Take what you need,' she whispers. 'Only be quick.' Tonight your list has no names, only shadows. Find the 25 things that match them, and leave the rest of the kitchen alone.

**Hook:** Far above, a bell that should not ring gives one dull knock. Mrs Penny looks at the ceiling. 'That's the nursery,' she says. 'He's awake.'

**Letter, "From the Cook's Drawer":**

To whoever comes in by my door,

In 1961 Mr Walter brought Edith up those front steps as his wife. Madam looked her over and said, 'She may sit at my table when she has earned it.' Then she went in to dinner.

Edith spent thirty years trying to earn that chair. I think it is why she did what she did.

I am no better. In April 1985 they brought seven people into my kitchen, all smoke and blankets, and sat them on the long bench. I gave them hot milk. The doctor handed me something to put in it.

I put it in.

One of them was a little boy. He said thank you.

*- Dorcas Penny, cook*

**Journal, "Toby remembers":** They didn't take us to a hospital after the fire. They took us to a big kitchen, and we sat in a row on a bench. A lady gave me hot milk in a blue cup. I told her about the chain, and she cried. Then I was very sleepy. When I woke up I was Seven.

## Locks

| Container | Needs |
|---|---|
| Linen press | linen press key |
| Butlers cupboard | butlers key |
| Tin trunk | tin trunk key |
| Hearthstone | kitchen poker |
| Food lift | dumbwaiter crank |
| Housekeepers desk | code **1955** |
| Key cupboard | code **2145** |

## Objects

| Object | Where | Clue |
|---|---|---|
| Copper Jelly Mould | in the room | The Crane bird again. Even the puddings in this house had to show who they belonged to. |
| Housemaid's Cap | in the room | The name tape says 'E. VANE'. Before Edith was a Crane, she scrubbed these floors. |
| Nursery Bell | in the room | Its label says 'NURSERY'. No child has lived here for fifty years, but the clapper is wrapped in cloth, to keep it quiet. |
| Boot Brush | in the room | Red clay, still damp: the same clay as in the lane by the halt. Somebody was told to clean her boots tonight. |
| Rolling Pin | in the room | There is no flour on it. Mrs Penny keeps it beside her at night. She is afraid of someone in this house. |
| Chamber Candlestick | in the room | The wax is still soft. Somebody goes up the back stairs in the dark, and does not want a light seen. |
| Invalid's Cup | in the room | 'Mr Walter' is painted on the base. There is a bitter crust inside. They give him what they gave the seven. |
| Kitchen Poker | in the room | Its hooked end is scratched bright. It has been lifting stone, not coal. |
| Staff Photograph | in the room | 'Christmas 1955.' At the end of the row a new housemaid is laughing. It is Edith, her first winter here. |
| Silver-Topped Stick | in the room | It is wet. The lady of the house came in by the servants' door tonight, so that nobody would see her. |
| Jam Jar | in the room | 'Mill Row brambles, 1984.' Toby picked them. 'We used to bring them up to the kitchen door,' he says. |
| Linen Press Key | Flour bin | Blue ribbon is for the linen press. A cook has no reason to hide it in the flour. |
| Butler's Keys | Boot box | There has been no butler since the fire. Lavinia sent away everyone who had been awake that night. |
| Tin Trunk Key | Sugar crock | A paper tag says 'E.V.' Thirty years, and Mrs Penny never gave it back to anyone. |
| Roll of Banknotes | Bread crock | 'With thanks for your discretion. L.C.' It is dated April 1985. Not one note has been spent. |
| Scorched Supper Card | Warming oven | 'Mr Walter. Tray to the nursery. His cup at 21.45, every night, without fail. L.C.' |
| Embroidery Scissors | Table drawer | A sliver of photograph is caught in the hinge: a scrap of white veil. |
| Napkin Ring | Laundry basket | You can still feel the letters: 'EDITH'. Walter had it made for her. Someone took a hammer to it. |
| The Other Half | Linen press | The bride is Edith, in a borrowed veil, with her hand on an arm that has been cut away. Mrs Penny saved her from the fire. |
| Lift Handle | Butlers cupboard | It winds the little food lift. The lift goes to one room only: the nursery. |
| Nursing Certificate | Tin trunk | 'Edith Crane, 1966. Fees paid by Mrs A. Crane.' Lavinia paid to have her taught how to keep patients. |
| Cook's Notebook | Hearthstone | 'April 1985. Mr Walter came in at midnight, black with soot, his hands all burnt. Madam says I dreamed it.' |
| Wooden Crane | Food lift | It came down with the empty plates. Under the wing, in a grown man's writing: 'I AM NOT ASLEEP.' |
| Wages Book | Housekeepers desk | 'E. Vane, housemaid.' In 1961 there is one line in red: 'Left our service. Married my son.' |
| Nursery Key | Key cupboard | The nursery locks from the outside. |
