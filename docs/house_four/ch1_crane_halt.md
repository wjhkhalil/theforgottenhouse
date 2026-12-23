# House Four, Chapter One: Crane Halt

Status: **playable, with final artwork and sound.**

The full-size pictures are in `art_source/house_four/crane_halt/`. To change one, replace it there and run
`python3 tools/install_crane_halt_art.py`.
Story outline: `docs/house_four_crane_house.md`. Set around 1991, the night after Hollowmere.

The game reads its text from `resources/levels/crane_halt_level.tres` and `resources/objects/*.tres`.

## Numbers

| | Ward Seven | Crane Halt |
|---|---|---|
| Objects | 23 | **24** |
| Locked layers | 19 | **20** (13 containers: 5 need a key, 2 need a code) |
| Hint wait | 130 s | **135 s** |
| Hint circle (radius / offset) | 370 / 200 | **380 / 205** |
| Code hints after | 12 and 15 | **13 and 16** |
| Room | 2024 wide | **2560 wide** |

## The twist: `scripts/shunting_train.gd`

A goods engine shunts three wagons in and out: 6 s in, **8 s stopped**, 6 s out, 6 to 10 s away.
Five objects ride in the wagons and can only be taken while they stand still. Clicking a moving one
says "Too fast" and does not count as a wrong tap. Hints point at where the wagon will stop.
Why it runs at night: the Cranes are clearing out the burnt mill before the police come.

## Texts

**Intro:** Edith tore up eight tickets to the coast. Her real train was coming here, to a station on no timetable. The platform is two screens long: look left and right. A goods train shunts in and out, so wait for it to stop before you reach in. Find the 24 hidden objects.

**Hook:** High on the hill a motor car turns in at a pair of iron gates, and its headlamps go out. Behind the gates stands a great dark house with one window lit. Toby has not let go of the boot.

**Letter, "Instructions to the Stationmaster":**

Mr Pruitt,

A special will stop at the halt tonight, at ten minutes to three. You will not be needed.

My car will meet it. There are to be no porters, and the lamps at the far end are to be out. There will be eight passengers. None of them will require a return.

Enter nothing in your book. If anyone should ask, there was no train.

You have had a house on our land for thirty years, Mr Pruitt. I am sure you would like another thirty.

*- Unsigned, on Crane House notepaper*

**Journal, "Toby remembers":** We lived at 4 Mill Row. Mum was on the late shift, East Floor, and I took her supper up in a tin. I was on the stairs when I smelled the smoke. I ran for the fire door and it would not open. There was a chain on it. I told the doctor about the chain. I told him because he was a doctor.

## Locks

| Container | Needs |
|---|---|
| Ticket drawer | booking office key |
| Trolley trunk | bale hook |
| Lamp cupboard | gas lamp key |
| Lever cabinet | signal box key |
| Office door | code **0250** |
| Parcels safe | code **1908** |
| Property cage | cage key |

## Objects

| Object | Where | Clue |
|---|---|---|
| Special Train Pass | platform | 'SPECIAL. Hollowmere goods siding to Crane Halt. Eight persons.' So this was Edith's 'some other way'. |
| Plaque Rubbing | platform | 'Crane Halt. Built for the Crane family, 1908.' A whole railway station for one family. |
| Arrivals Slate | platform | 'Special from Hollowmere, due 02.50. FOR THE FAMILY.' Nothing else is written on it. |
| Lamplighter's Key | platform | It works the lamps and the lamp room too. Someone put out every lamp at the far end last night. |
| Muddy Tyre Track | platform | A heavy motor car waited here for hours, then went back up the hill without its passengers. |
| Black Kid Glove | platform | Two letters are stitched inside the cuff: 'L.C.' She came down here herself, in the rain, to wait. |
| Mill Badge | wagon 1 | 'CRANE'S MILL. East Floor. J. HALE.' Toby holds it for a long time. 'That's my mum's.' |
| Bale Hook | wagon 1 | From the mill, and black with soot. Good for prising things open. Somebody is clearing out the ruins, by night. |
| Blank Coffin Plate | wagon 2 | No name on it yet. The seven were given theirs six years ago. So who is the eighth one for? |
| Mail Sack Tag | wagon 2 | 'To be called for by THE HOUSE.' No name and no street. Nobody here needs to ask which house. |
| Folded Blankets | wagon 3 | Hollowmere's laundry mark, and a number on every one, from 1 to 7. They were sent on ahead. |
| Booking Office Key | Bench locker | Tagged 'Ticket Window'. No ticket has been sold here in years, but the key is shiny with use. |
| Signal Box Key | Sand bucket | The tag says 'Signal Box'. Nobody drops a key into a fire bucket and smooths the sand by accident. |
| Return Halves | Ticket drawer | Seven return halves to Hollowmere, all stamped 'NOT REQUIRED'. |
| Thermos Flask | Trolley trunk | Sweet tea, with something bitter under the sugar. Toby knows the smell: it is Dr Vane's draught. |
| Box of Lamp Wicks | Lamp cupboard | Not one of them used. The lamps at the far end did not fail. They were put out. |
| Signal Orders | Lever cabinet | 'Special to have a clear road all the way. Make no entry in the book.' The order came from the house. |
| Dairy Ticket | Milk churn | 'Crane House. Usual order.' No extra milk and no extra bread. Eight guests, and nobody told the kitchen. |
| Lost Property Key | Office door | The block says 'Lost Property'. Underneath, someone has scratched: 'Forgive me. Pruitt.' |
| Stationmaster's Log | Desk drawer | '2 a.m. Mrs Crane on the telephone again. Is it done? I said there was no sign of the train.' |
| Cut Wedding Photograph | Parcels safe | 'Walter Crane, 1961.' The groom is smiling at someone. The scissors have taken her away. |
| Child's Boot | Property cage | 'Found on the mill stairs, April 1985. Not claimed.' Toby puts his foot beside it. 'I was nine,' he says. |
| Watch Chain | Clock case | The fob is a crane with one leg raised. The family put its bird on everything it owned. |
| Lavinia's Card | Parcel hamper | 'Mrs Augustus Crane, Crane House.' On the back: 'Edith. The car will meet you. Bring them all. L.' |
