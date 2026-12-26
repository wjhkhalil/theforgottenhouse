# Valentine's Event: The Lovers' Letters (story outline)

Status: **built and tested on a computer.** Still to do: a play-through on a phone, and uploading the 5 room packs. Live Feb 1 to Feb 16, 2027. Store card due about **Jan 18**.
5 rooms with 8 or 9 objects each (43 in all: where a key opens something, the key counts too).
House id (planned): `lovers_letters`, title `"Valentine's Special: The Lovers' Letters"`.

## 1. The idea

Two people wrote to each other in secret at Ashworth Manor. In January 1961 the letters stopped, and
each believed that the other had given up. Neither had. Somebody was tearing the letters up.

The player finds the pieces, mends the letters, and learns who tore them, and who mended the last one.

**The last line is the surprise:** the lovers are the parents of Eleanor and Mara, the twins of House One.

## 2. The truth (the writer's secret)

- **Clara Wren** is the gardener's daughter. She writes in rhymes. She is the "Mother" of House One.
- **Henry Ashworth** is the son of the house. His father has forbidden the match.
- They leave letters under the **sundial** in the rose garden through 1960.
- **Constance Ashworth**, Henry's older sister, finds the hiding place. In January 1961 she starts
  taking the letters and tearing them up. She tells herself that she is protecting the family.
- She cannot burn them. She keeps the pieces in her writing desk (one letter blows away in the rose garden), because long ago a letter was kept
  from *her*, and she never found out what it said.
- Henry looks in the tin at dawn and Clara at dusk, so they never meet there.
- Constance finds Clara a post far away, and Clara, hearing nothing, accepts it. Her train is on the morning of **14 February 1961**.
- On the last night Constance reads Henry's final letter, mends it, and puts it under Clara's door.
- Clara does not take the train. They marry that spring. The twins are born on 6 June 1962.

**Theme:** what is torn can be mended, if somebody is brave enough to say "it was me".

**Tone:** warm and a little sad. No crime and no villain, so it is a rest between the main houses.

## 3. Rules that keep it safe

- **No spoilers.** New players can open the event before House One. It never mentions Greaves, or
  what happened to Mara. The last letter gives only the twins' names and birthday.
- **The romance is Clara and Henry's.** The calendar says "the Ashworth sisters' secret romance", but in
  the game "the sisters" means the twins, so that wording should not go on the store card.
- **It explains things that House One already shows:** Mother's rhymes (Kitchen), the silver swallow
  brooch (Ice House), the twins' double knot (Staircase, Washroom) and *The Lake Song* (Living Room).

## 4. The five rooms

| # | Room | Light | Twist | Script |
|---|---|---|---|---|
| 1 | **The Rose Garden** | blue dusk, one lamp | a letter torn into 4 pieces | `torn_pieces.gd` |
| 2 | **The Gardener's Cottage** | firelight | the draught blows Clara's loose papers about | `wind_gusts.gd` |
| 3 | **The Conservatory** | warm lamps, rain on glass | the list shows Clara's rhymes, not names | `objective_riddles` |
| 4 | **Henry's Room** | one desk lamp | his father walks the corridor with a lamp: keep still while it shines in | `patrol_lantern.gd` |
| 5 | **The Writing Room** | candles only | candles blow out, a code lock, and the last torn letter | `candle_lights.gd` + `torn_pieces.gd` |

All five twists already exist, so no new mechanic has to be written. None of them is in the Winter House.

### Room 1: The Rose Garden

**Intro:** *"Someone has left a lamp burning by the sundial. Under it is a scrap of a love letter, torn in
four. Find the pieces and the other hidden objects: 8 in all."*

| Object | Where | Clue |
|---|---|---|
| Mended Letter (4 pieces) | all over the garden | 'C., the sundial at six. I will wait however long it takes. H.' It was torn before she ever saw it. |
| Pruning Shears | rose bed | 'J. Wren, Head Gardener' is burnt into the handle. |
| Blue Ribbon | rose arch | Tied in a double knot. It meant: 'There is a letter for you.' |
| Lady's Glove | in the grass, behind the bird bath | Grey silk, and far too fine for a gardener's daughter. Someone else came here. |
| Small Tin | stone hatch at the foot of the sundial (opens) | Their letter box. It is empty, and the lid has been forced. |
| Pressed Rose | in the same hatch | 'The first one of June, 1960. H.' She kept it in the tin with his letters. |
| Garden Diary | under the wooden bench | '20 January. My Clara goes out to the sundial every evening, and comes back with nothing.' |
| Cottage Key | bird bath | 'Wren' is painted on the tag. The gardener's cottage is just past the wall. |

**Letter, "Under the Sundial":**
> H.,
> This is the fourth letter with no answer. I have counted the days on the sundial, which is foolish,
> because there has been no sun.
> If your father has changed your mind, I would rather hear it from you.
> I have left my rhymes in the glasshouse, where we danced. If you still want me, you will know how to
> read them.
> *- C.*

**Hook:** *Past the garden wall, the cottage door is open, and the wind is going in and out.*

### Room 2: The Gardener's Cottage

**Intro:** *"Clara's suitcase is on the bed. The wind gets in under the roof and throws her papers about:
wait for them to land. Find the 8 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Unfinished Letter (blows about) | in the room | 'Dear H., I am not angry.' She has crossed out 'not', and then crossed out 'angry'. |
| Page of Days (blows about) | in the room | One pencil mark for each evening with no letter. She has filled the whole page. |
| Father's Note (blows about) | in the room | 'Go and ask him to his face, my girl. J.W.' She was too proud. |
| Reel of Blue Ribbon | under the table, behind a leg | Four lengths have been cut from it: one for each letter that she left. |
| Book of Rhymes | shelf, behind the other books | 'Look where the bread sleeps.' She has made up riddles since she was small. |
| Bag of Sugar Mice | bread crock (opens) | 'For C., who hides everything. H.' She has saved the last two. |
| Dancing Shoes | under the bed | She could not bring herself to pack them. His scarf is still wrapped around them. |
| Conservatory Key | suitcase (opens with its key) | The label is in rhyme: 'Where summer lives when winter's here.' |

The suitcase key is in the bread crock, under the sugar mice.

**Letter, "On the Kitchen Table":**
> Father,
> There is soup on the stove. Please eat it, and not just the bread.
> I shall be gone before you are up, because if you carry my case to the station I will cry, and then you
> will, and we shall both miss the train.
> You said a rose cut in winter comes back stronger. I hope that you were not only talking about roses.
> *- Clara*

**Hook:** *Across the garden, someone has lit a lamp in the conservatory.*

### Room 3: The Conservatory

**Intro:** *"The lamps are lit and the rain is loud on the glass. Clara left rhymes, not names. Solve them
to find the 8 hidden objects."*

| Object | Rhyme on the list | Clue |
|---|---|---|
| Gramophone Record | I sing when I go round | 'The Lake Song.' They danced to it here, with the sound turned low. |
| Silver Swallow | A bird that never flies away | A brooch in a ring box. 'So that you always come home. H.' He never got to give it to her. |
| Dance Card | Every line, the same dance | Every line says 'Henry', in the same handwriting. |
| Watering Can | I carry rain indoors | Two sets of initials are scratched underneath: C.W. and H.A. |
| Seed Packet | A garden you can post | Forget-me-nots. 'Plant these wherever you go, so that I can find you.' |
| Train Ticket | I leave, but need no legs | 'One, single. 14 February 1961.' Only one. She was going without him. |
| Letter of Employment | Work, in a folded sheet | 'Miss C. Wren is expected on the evening of the 14th.' It is two hundred miles away. |
| Torn Corner | Too small to say goodbye | Henry's writing: '...why do you not answer me?' So he was writing too. |

The swallow is in a locked plant cabinet. Its key is buried in a flowerpot (opens).

**Letter, "A Kind Suggestion":**
> My dear Miss Wren,
> I have heard of a post that would suit you very well. It is a long way off, but I think that is for the best.
> I have written to them myself, and they will expect you on the 14th.
> My brother is young. He will be quite all right.
> Please do not thank me.
> *- Constance Ashworth*

**Hook:** *In the big house a young man's window is lit. Heavy footsteps go past his door, and stop.*

### Room 4: Henry's Room

**Intro:** *"Henry's father walks the corridor at night. When his lamp shines in, keep still and click nothing.
Find the 8 hidden objects."*

| Object | Where | Clue |
|---|---|---|
| Crumpled Drafts | waste basket | 'Dear Clara', nineteen times. He could not get past her name. |
| Father's Order | pushed in under the bedroom door | 'Speak to the gardener's girl again, and you leave this house without a penny.' |
| Bank Book | under the bed, by the edge of the blanket | 'Withdrawn: all of it.' He does not mind about the penny. |
| Jeweller's Receipt | coat pocket (opens) | 'One silver swallow. Paid in twelve parts.' It took him a year. |
| Empty Record Sleeve | wall shelf, against the side | 'The Lake Song.' He left the record where she would find it. |
| Frosty Boots | behind the end of the bed | Mud from the rose garden. He goes at dawn. She goes at dusk. |
| Old Photograph of Two | drawer on the window seat (locked) | 'Constance and Henry, 1946.' She is holding his hand very tightly. She brought him up. |
| Writing Room Key | the same drawer | A child's label: 'Connie's room, for bad dreams.' She never asked for it back. |

The key to the drawer is in the coat pocket, with the receipt.

**Letter, "To Clara, Not Sent":**
> Clara,
> Seven letters, and the tin is always empty. So you are taking them, and you will not answer.
> I asked Constance what I should do. She was very kind. She said that some people simply stop, and that I
> must not make a fool of myself.
> She was crying when she said it. I cannot think why.
> *- H.*

**Hook:** *At the end of the corridor there is candlelight under a door. Someone is sitting up late at a writing desk.*

### Room 5: The Writing Room

**Intro:** *"Constance Ashworth's private room, on the last night. The draught keeps putting her candles out:
click one to light it again. Find the 8 hidden objects, and open her desk."*

**Desk code: 1402.** Prompt: *"The day she leaves. Day first, then month."*
- 1st hint: *"There was a train ticket in the conservatory."*
- 2nd hint: *"The ticket was for the 14th of February: 1402."*

| Object | Where | Clue |
|---|---|---|
| Other Grey Glove | down the side of the armchair | The pair to the one in the rose garden. It was Constance. |
| Ash Pan | between the fireplace and the armchair | It is clean. She laid a fire to burn the letters, and never lit it. |
| Bundle of Pieces | desk (code) | Ten letters, all torn, and every scrap kept. The eleventh blew away from her in the rose garden. |
| Old Envelope | desk (code) | 'Miss C. Ashworth, 1938.' It is empty. On the back: 'Father says it was nothing. What did it say?' |
| Paste Pot | writing table | Still wet. She was not tearing tonight. She was mending. |
| Silver Thimble | sewing box on the writing table (opens) | There is a paper cut on her finger, so she wears it to work. She has been at it for hours. |
| House Slippers | under the round table | Wet through. She has just been out to the gardener's cottage and back. |
| The Last Letter (4 pieces) | all over the room | 'Clara, marry me. If the answer is no, take the train. If it is yes, be in the glasshouse at dawn.' |

**On-screen moment:** when the last piece is found the letter mends itself, and every candle lights at once.

**Ending:** *At dawn the train leaves without her. In the conservatory, two people are dancing.*

**Final letter, "Seventh of June, 1962":**
> Dear Constance,
> You asked me once if I could ever forgive you. I said I would tell you when I knew.
> You tore twelve letters. You mended one. It was the right one.
> So come and see us. Henry is no use at all; he only stands there and smiles. They were born yesterday, two
> girls, and nobody can tell them apart. I have tied a ribbon on one of them, in a double knot.
> We have called them Eleanor and Mara.
> *- Clara Ashworth*

## 5. What had to be built (done, except where it says so)

- **Event dates:** `holiday_event.gd` holds one event only. Change it to a list of events, so that each new
  one is a new entry, and the Winter House can come back in December.
- **Saved progress:** check that Winter House results and journal pages survive once it is not active.
- **`torn_pieces.gd`:** its messages say "hull plan". Make that text a setting.
- **`wind_gusts.gd` and `patrol_lantern.gd`:** their messages name Agnes, Vane and the garden path. Make that text a setting.
- **Main menu:** a Valentine's button and backdrop in place of the snow.
- **Pictures, 66:** 5 backgrounds, 40 objects, 3 extra keys, 18 for containers. Prompts: `docs/valentines_prompts.md`.
  The menu and the store card reuse the Rose Garden background.
- **Sound (not done):** the event uses the game's normal sounds and music. *The Lake Song*, rain and wind would be new.
- **Object ids:** `train_ticket` is already used, so Clara's ticket needs its own, such as `claras_ticket`.
- **Letter count:** Clara wrote 4 and Henry wrote 8 (7, then the last one), 12 in all. Keep this the same everywhere.
- **Tests:** add the event to `holiday_test.gd`.

## 6. Decisions

1. The lovers are the twins' parents, Clara and Henry.
2. Constance tore the letters, and she is forgiven.
3. The final letter names Eleanor and Mara, as a way into House One for new players.

## Difficulty

It rises from room 1 to room 5: the wait between hints is 25, 30, 35, 40 and 45 seconds, and the hint circle gets wider
(140 to 180). Wind every 9 to 12 seconds, the lamp every 13 to 18, a candle goes out every 7 to 10. The desk gives its first
help after 4 wrong codes and the answer after 7.
