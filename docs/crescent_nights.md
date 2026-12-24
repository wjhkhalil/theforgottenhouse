# Ramadan and Eid Event: Nights of the Crescent (story outline)

Status: **story approved.** **All four rooms are built and tested on a computer.** They still need a test on a phone.
Live Feb 25 to Mar 14, 2027. Store card due about **Feb 11**.
4 rooms, 35 things to find (8, 9, 9 and 9; keys that open something in the same room are counted).
House id (planned): `crescent_nights`, title `"Ramadan Special: Nights of the Crescent"`.

## 1. The idea

Lantern Lane is a street of twelve doors in an old walled city. For thirty years, on every night of
Ramadan, somebody has left a lit lantern and a covered basket at one of its doors. Nobody has ever seen who.
The lane calls them **the Night Neighbour**.

Tonight is the 29th night. The new moon may be seen, and tomorrow may be Eid. But no lantern has come.
Zoya, who is nine, asks the player to find out why.

**The last line is the surprise:** the Night Neighbour is not one person any more. It is the whole lane.

## 2. The truth (the writer's secret)

- **Karim** is the lantern maker, at door twelve. He lives alone, and he is the Night Neighbour.
- He began the winter that **Amina**, Zoya's grandmother, lost her husband. He left a lantern at her door
  because he did not know what to say.
- He cuts a tiny crescent into the base of every lantern. Over the years four neighbours noticed it:
  Amina, **Yusuf** the baker, **Bano** the bangle seller and **Salim** the postman. Each of them kept quiet.
- Last autumn Karim began to lose his sight. He told nobody, and he stopped going out at night.
- The four guessed. They took over in secret, seven nights each, so that he would not feel replaced.
- So Karim thinks that the lanterns stopped, and the four think that he does not want to talk about it.
  **Everyone is keeping a kind secret from everyone else.**
- Seven nights for four people is 28. Nobody wrote a name beside the 29th. Each thought that another had it.
- In thirty years, no lantern has ever been left at door twelve. Nobody thought of it until Zoya counts the doors.
- Tonight Karim is on the roof, finishing one last lantern by touch.

**Theme:** the person who looks after everyone needs somebody at their door too.

**Tone:** warm, quiet and a little funny. No villain, no crime, no ghosts and nothing frightening.

## 3. Rules that keep it respectful

- **Nothing sacred is a game piece.** No Quran, prayer beads, prayer mat or verses as objects, clues or
  decoration, and no mosque interior. A far-off minaret on the skyline is fine.
- **No writing in the pictures.** Picture tools produce false Arabic and Urdu letters, which could be offensive.
- **Food is ready, and nobody eats before sunset.** All four rooms are after sunset.
- **The game never says which day Eid is.** It depends on the moon, and on the country. The story says only
  "if the moon is seen".
- **Karim is not a figure of pity.** He still works, by touch, and he ends the story as a teacher.
- **The city has no name.** Its food, clothes and customs are South Asian. No snake charmers, no genies, no magic carpets.
- **It stands alone.** No spoilers for the main houses. One small wink: an order in Karim's book from Ashworth Manor.
- **Before release**, somebody who keeps Ramadan should read every line and look at every picture.

## 4. The four rooms

| # | Room | Light | Twist | Script |
|---|---|---|---|---|
| 1 | **The Night Bazaar** | dark, the player's own lantern | things show only in the lantern's light | `lantern_darkness.gd` |
| 2 | **The Lantern Maker's Workshop** | one lamp, coloured glass | four things have a look-alike beside them | `look_alikes.gd` |
| 3 | **The Courtyard Kitchen** | firelight and steam | wipe the steam away to see | `steam_fog.gd` |
| 4 | **The Rooftop** | moonless blue, lanterns | the breeze puts lanterns out, and a trunk has a code lock | `candle_lights.gd` |

All four twists already exist. The look-alikes and the steam were also in the Winter House, so their settings and the
room around them must feel different.

### Room 1: The Night Bazaar

**Intro:** *"The stalls have closed for the night, and Lantern Lane has no lantern. Zoya has lent you hers.
Move it about to see, and find the 8 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Unlit Lantern | in the dark under the sweet stall | The wick is cold. A tiny crescent is cut into the base, where nobody would look. |
| Zoya's Map | rolled up behind a window shutter | Twelve doors in the lane. She has ticked eleven that had a lantern. Door twelve has no tick. |
| Glass Bangles | at the bottom of the bangle stall, behind the rail | 'Put by for Zoya, for Eid. Paid.' Bano will not say who paid. |
| Drumstick | under the cloth stall, behind its front leg | The drummer wakes the lane before dawn. He says that he has never seen the Night Neighbour. He smiles when he says it. |
| Henna Cone | between the rolls of cloth | For the night the moon is seen. It is still full: nobody is ready yet. |
| Embroidered Cloth | on a basket behind the cart wheel | It covered every basket for thirty years. The mending is in four different threads. |
| Purse of Coins | spice chest (opens) | 'For new shoes. Door four.' It is Salim the postman's writing. |
| Workshop Key | behind one of the hanging tin lanterns | The tag has no writing on it, only a crescent that you can feel with your thumb. |

**Letter, "Pinned to the Sweet Stall":**
> To the Night Neighbour,
> It is the 29th night and you have not come. Are you ill? Are you cross with us?
> Grandmother says not to worry, but she has looked out of the window six times.
> I am not trying to catch you. I only want to know that you are all right.
> *- Zoya, door one*

**Hook:** *At the end of the lane, the lantern maker's door is not locked. His bench is still warm.*

### Room 2: The Lantern Maker's Workshop

**Intro:** *"Karim's tools are in perfect order, and Karim is not here. Some things have a twin that is not
quite right, so look twice. Find the 9 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Tin Snips (look-alike: plain scissors) | tool rack | A notch is filed in the handle. He finds them by touch. |
| Crescent Punch (look-alike: star punch) | on the bench, behind the vice | It fits the mark on the unlit lantern exactly. So the lanterns are his. |
| Blue Glass (look-alike: green glass) | in the glass rack under the window | He has scratched one line on the blue panes and two on the green. He could not tell them apart any more. |
| Thick Spectacles (look-alike: thin pair) | on the shelf, behind the last oil tin | The third new pair since autumn. There is dust on them. They did not help. |
| Knotted String | on a nail by the door, behind the apron | A knot for every door. He was counting his way along the lane in the dark. |
| Tool Chest Key | small cabinet under the bench (opens) | It was under a card from the eye hospital. The card has been folded very small. |
| Eye Doctor's Card | the same cabinet | 'Little more can be done.' It is dated last autumn. He has told nobody. |
| Order Book | tool chest (opens with its key) | 'One lantern for Ashworth Manor, England.' The writing grows bigger every month, and then it stops. |
| Courtyard Key | the same chest | 'Amina's kitchen. In case of need.' She gave it to him thirty years ago. He has never used it. |

**Letter, "Not Given to Amina":**
> Amina,
> I did not take the lanterns out this year. I got as far as the third door and could not find the step.
> Thirty years, and I have let them stop. The children will think that they were forgotten.
> I should have told you. But you would have been kind about it, and I could not have borne that.
> *- Karim*

**Hook:** *But the lanterns did not stop. There was one every night until last night. So who left them?*

### Room 3: The Courtyard Kitchen

**Intro:** *"Tomorrow may be Eid, and every pot is on the fire. Wipe the steam away to see. Find the 9
hidden objects, and find out what Amina's kitchen is hiding."*

| Object | Where | Clue |
|---|---|---|
| Covered Plate | on the long table | One plate is always kept for Karim. He always says that he has eaten. |
| Baker's Apron | on a hook | Yusuf's. There is lantern oil on the pocket. |
| Muffled Bicycle Bell | on the window sill | It is wrapped in wool, so that it can't ring. Salim has been out on his bicycle very late. |
| Bano's Bracelet Box | on the shelf, behind the last oil jar | All her bangles are in it. She takes them off when she does not want to be heard. |
| Bottle of Rosewater | among the oil jars | For the Eid sweets. She has bought enough for twelve houses. |
| Larder Key | rice jar (opens) | Amina hides everything in the rice. The whole lane knows. |
| The First Lantern | larder (opens with its key) | Thirty years old, and polished every week. 'The winter I lost him, this was at my door.' |
| The Rota | the same larder | 'Yusuf 1 to 7. Salim 8 to 14. Bano 15 to 21. Amina 22 to 28.' Beside 29 there is no name. |
| Rooftop Key | between the bread boards | The roofs of the lane all join. Somebody has gone up already, and left the inner door open. |

**Letter, "Inside the Rota":**
> Yusuf, Salim, Bano,
> He must not find out. If he knew that we knew, he would be ashamed, and he has nothing to be ashamed of.
> Use his old lanterns from the store. Walk softly. Do not all use the same basket.
> When he is ready, he will tell us himself.
> *- Amina*

**Hook:** *There is a light on the roof of door twelve. It goes out, and somebody patiently lights it again.*

### Room 4: The Rooftop

**Intro:** *"All the roofs are waiting for the moon. The breeze keeps putting the lanterns out: click one to
light it again. Find the 9 hidden objects, and open Karim's trunk."*

**Trunk code: 1229.** Prompt: *"How many doors there are. Then which night it is."*
- 1st hint: *"Zoya drew every door on her map. The rota ran out before tonight."*
- 2nd hint: *"Twelve doors, on the 29th night: 1229."*

| Object | Where | Clue |
|---|---|---|
| Walking Stick | against the parapet, behind the water tank | New, and still in its paper. He has not wanted anyone to see it. |
| Glass of Tea | on the low wall, behind the marigolds | Two glasses were poured, and one is untouched. He was hoping that somebody would come up. |
| Brass Spyglass | on the rope bed, behind the quilt | He looks for the moon every year. This year the cap is still on the lens. |
| Red Kite | on the washing line, behind the sheet | Zoya's. He mended it for her in spring, with very small stitches. |
| Wool Shawl | over the stair rail, behind its post | Amina's stitching. She left it on his stair, and did not say so. |
| Lantern Matches | pigeon box (opens) | Eleven are burnt. He lit the lanterns again every time they went out, by the sound. |
| Bundle of Thank-Yous | trunk (code) | Thirty years of notes, left in the empty baskets. The newest are not opened. He can't read them. |
| List of Doors | the same trunk | Eleven doors, and what each one needs. He has not written down his own. |
| The Last Lantern | in Karim's place, behind his stool | Finished tonight, by touch. The crescent on it is perfect. |

The Last Lantern can be taken only when the other eight have been found.

**On-screen moment:** the lanterns of Lantern Lane light one after another, eleven of them, and then the twelfth, at
Karim's own door. Above the roofs there is a thin new moon.

**Ending:** *"What does it look like?" says Karim. Zoya thinks about it. "Like your mark," she says. "Somebody has
cut it very small, where nobody would look."*

**Final letter, "One Year Later":**
> Dear friend,
> You asked what happened to the Night Neighbour.
> There was a lantern at every door that Eid, and one at door twelve. Karim stood and held it for a long
> time. Then he said that whoever had made the handle should be ashamed of themselves. It was me.
> So now I go to his workshop after school. He says that my corners are terrible. He can tell with his thumb.
> It is the first night again, and there is a lantern on the step. I know who left it. It was Yusuf. Or
> Bano. Or Salim, or Grandmother, or Karim, or me.
> We have stopped keeping count.
> *- Zoya, door one*

## 5. What has to be built

- **First:** merge `valentines-event` into `crescent-event`. The list of events is only on that branch.
- **Event entry:** dates, rooms and menu text in `holiday_event.gd`.
- **Main menu:** a new look (`"lanterns"`) with slowly swinging lanterns, in place of snow or petals.
- **`candle_lights.gd`:** it draws candles. Add a hanging lantern, and make its messages a setting.
- **`look_alikes.gd` (done):** a look-alike can have a picture of its own (`decoy_textures`).
- **Object ids:** `workshop_key` is already used, so Karim's key needs its own, such as `lantern_shop_key`.
- **Rooftop:** the last object waits for the other eight; the row of lanterns lights up; the moon appears.
- **Pictures, 57:** 4 backgrounds, 35 objects, 4 look-alikes, and 14 for the 7 containers (closed and open).
  The menu and the store card reuse the Night Bazaar background.
- **Sound (optional):** a quiet drum, night street and breeze. No call to prayer as a sound effect.
- **Tests:** a test like `valentines_test.gd`, plus one that the dates of the three events do not overlap.
- **Calendar:** update `events_2027.md` after the merge, because the Valentine's branch changes the same lines.

**Numbers to keep the same everywhere:** 12 doors, 30 years, 4 helpers with 7 nights each, tonight is the 29th.
Zoya lives at door one and Karim at door twelve.

## 6. Difficulty

It rises from room 1 to room 4: the wait between hints is 25, 30, 35 and 45 seconds, and the hint circle gets wider
(140 to 180). A lantern goes out every 8 to 11 seconds. The trunk gives its first help after 4 wrong codes, and the answer after 7.

## 7. Target dates

| By | What |
|---|---|
| Dec 31 | Story approved, picture prompts written |
| Jan 20 | All 57 pictures made (the Night Bazaar first) |
| Jan 29 | Rooms built and tested, also on a phone |
| Feb 11 | Store card sent, room packs uploaded, app version sent for review |
| Feb 25 | Live |

Valentine's opens on Feb 1 and must not wait for this. If this event is late, it gets its own app version.

## 8. Decisions for you

1. The story: Karim is the Night Neighbour, and the lane has been covering for him.
2. The city has no name, with South Asian customs. It could be a real city instead, such as Lahore.
3. The order from Ashworth Manor in Karim's book: keep it, or leave the main story out completely.
