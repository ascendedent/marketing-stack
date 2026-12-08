---
name: lotgen-voice
description: >
  Anything spoken in LOTGEN — choosing a voice, putting narration over a silent clip,
  making a face say something, and voicing a whole explainer. Use when the user says
  "add a voiceover", "make her say this", "narrate it", "which voices do we have",
  "dub this", "lip sync", "read the script over the b-roll", "use this voice / song as a
  reference", "make it move to this track", or asks why a spoken shot was refused. Two of these passes are free ffmpeg and one is priced by the length of
  the AUDIO rather than the clip; knowing which is the whole skill.
---

# Voice

There are two ways to get a voice onto a picture in this product and they cost
very different amounts. **Most of the time the free one is the right one.**

---

## THE FREE PATH, AND WHY IT EXISTS

`narrate_take` lays a voice track over a rendered clip. It is an **ffmpeg mix,
not a render** — nothing is sent to a provider and nothing is billed.

That is what makes a narrated explainer or a voice-over b-roll shot possible
**without paying a native-audio model to speak**. The sequence:

1. Render the line as a **spoken shot**, on one of the workspace's own voices.
2. Render the picture **silent**, as an ordinary shot.
3. `narrate_take` to mix them. Free.

**Neither side is trimmed.** When the line outlasts the picture the last frame
is held; when the picture outlasts the line it runs to its end and the tail is
silent. The silent take survives, and the export carries both.

`mix_explainer` is the same idea across a whole lot: lay each finished voice
over its finished picture, free, and **idempotent** — re-running replaces
rather than accumulates, so call it again as more takes land. Beats still
missing a half are named rather than silently skipped, so read what comes back
instead of assuming a quiet run means a complete one.

---

## THE PAID PATH, AND WHAT IT IS FOR

`lipsync_take` is for when the **face has to move**. Narration over a shot of
a product does not need it. A person on camera saying the line does.

Two inputs: a face — a still, or a rendered clip from `list_assets` — and a
voice, which is an audio asset, usually a spoken shot rendered in the same lot.

**Two products share one endpoint and the tier decides which:**

| tier kind | what it does | what it leaves behind |
|--|--|--|
| still-to-talking | makes a **still** talk | a **new shot** beside the still — a clip cannot be a take of a photograph, and the still stays a still |
| clip re-voice | re-voices an existing **clip** in place | **another take** of the same shot — this is localisation: same shot, new words |

Those are not interchangeable and they do different things to the lot's
shape. Read which one the tier is before calling, and use `dry_run` — it says
the quote **and whether a shot is about to be added**.

**It is priced per OUTPUT second, and the output's length is not the face's.**
A long script over a short clip costs what the script costs. This is the
single most common pricing surprise here: people quote it against the clip
they can see. An audio asset with no measured duration cannot be quoted at
all.

How the quote reads the length depends on the tier:

- **still-to-talking** (sync_v3_image) is quoted on the audio's length,
  because fal says its output matches the audio.
- **pixverse** (the cheap clip re-voice) is quoted on the voice: its
  output is as long as the audio, and fal bills it in whole seconds with
  five the least. Measured 2026-10-16 (job 3a93c758): a 10.04 s clip and
  4.06 s of voice came back 4.125 s long, and fal billed $0.20, five
  seconds at $0.04. So a short part costs $0.20 whatever clip it goes on,
  and a 6 s part costs seven seconds.
- **sync_v2 and veed_v2** (the other clip re-voices) are quoted on the
  longer of the clip and the voice, which can only over-quote: neither has
  been measured.

---

## ONE VOICE FOR THE WHOLE CUT

A cut where several A-roll shots speak in turn sounds best read as one
line by one voice, not one render per shot: the breaths, the pace and the
room tone carry across the cuts. `lipsync_take` takes a **range** of the
voice for exactly this.

- `audio_start_sec` and `audio_end_sec` are seconds of the audio asset.
  Left out, the range is the whole file; leave out only the end and it runs
  to the voice's end.
- **The quote prices the range, not the file**, and the worker cuts the
  range before it sends, so the provider only ever hears the part quoted.
  The job's prompt names the range ("0s to 4.06s of the voice").
- **Refused, by name, before anything spends:** a voice with no measured
  duration, a range that starts or ends outside the voice, a range under
  0.5 s, or a value that is not a number.

The pattern:

1. Write every shot's line in cut order and render them as **one** spoken
   shot. One voice, one per-character bill.
2. Find where each shot's words fall in that voice. The API has the word
   timings at `GET /v1/assets/:id/words` (each word with its start and end,
   in milliseconds). **No MCP tool returns them yet**, so from an MCP
   session take the boundaries from listening, or from the silences
   between lines, and cut halfway through each pause so the parts tile the
   file with nothing dropped. The LOTGEN Premiere panel does this step
   itself, by word.
3. For each A-roll shot whose mouth is on screen, `lipsync_take` with its
   clip, the one voice, and that shot's range. `dry_run` first: each quote
   is that part's own. A shot with no face in it (hands, the product, an
   empty room) needs no lipsync: its part of the voice simply plays under
   it, which is also the only way such a shot sounds like the others.
4. Lay the one voice under the whole cut in the editor, and mount each
   re-voiced take on its shot with `select_variant`. A re-voiced take keeps
   its own sound track beside the clip, so it can also play on its own.

A part longer than the picture it goes on cannot fit that picture; give the
shot the time or move the cut, before spending on it.

---

## ONE PERSON, ONE VOICE, ONE ACCENT

A clip model that makes its own sound (Seedance with `with_audio`) invents a
new voice on every clip. Across a twelve-row family ad (2026-11-18 to 20) the
grandmother sounded different in every row. A voice changer was then run over
the approved clips to even them out, and it flattened the light
Mexican-American accent her persona called for. The person asked for the
original reads back, and the cut ended up with two voices for one woman.

- **Lock the voice before the second clip renders**, not after the tenth,
  and lock it from the model's own first take. Render the character's first
  speaking take alone, with the voice described in words (age, region,
  accent, texture); when it is approved, its speech becomes the voice track
  for every later take of that character (below). A voice the clip model made
  sits in the room it was rendered in, which a voice laid on from a voice
  provider does not. An audition from a voice provider (`list_voices`, a
  spoken shot) is the fallback when no take's voice is right, and a voice
  changer over a finished take is the last resort.
- **The accent lives in the read.** Write it into every clip's voice line in
  the same words (*"a warm, slightly husky voice with a light
  Mexican-American accent"*). A changer over a finished clip is a gamble on
  the accent: listen to the result for accent, not only for timbre, and never
  use one to add an accent the read did not have.
- **For the same voice on every clip, word for word**, render the pictures
  silent and voice them from one workspace voice that already has the accent
  (`list_voices`, then the free mix or `lipsync_take` above). That is the only
  path where the voice cannot drift.
- **Turning the approved take into the track.** `isolate_voice` on the
  take's clip keeps the speech and drops music and noise; it lands as an
  audio take of the same shot (`list_assets`). Pass its `get_asset_url` to
  `set_scene_refs` on each later shot, where it is stored as reference audio.
  A track is 2 to 30 s, and **one track holds one person**: a track with two
  voices in it gives its first voice to whoever speaks first in the new take
  (three attempts on Seedance 2.5 and MAGI-2, 2026-12-03, each man came out
  in the other's voice). From a two-person take, `trim_take` (with
  `mount: false`, or the cut replaces the shot's take) to a stretch where
  only that person speaks. Then either attach the cut's own sound directly
  (its audio asset in `list_assets`, an m4a: `set_scene_refs` converts it to
  mp3 on the way in, room tone and all, 2 s or more), or run
  `isolate_voice` on the cut first for speech without the room (that needs
  4.6 s of sound or more). With no 2 s stretch of that person alone, render a
  short take of them speaking alone.
- **Name the track in the prompt** on every row: *"`@Audio1` is Dana's
  voice: she speaks in exactly the voice of the audio reference, the same
  timbre, age, pitch and accent, but says only the words above, not the
  words in the reference."* Two people, two tracks, attached in the order of
  their numbers: *"`@Audio1` is Dana's voice and `@Audio2` is Ray's voice …
  only the person speaking moves their lips."* MEASURED 2026-12-03 on
  Seedance 2.5 (EvoLink, 720p) and MAGI-2 (Sand AI direct) with 13.7 s
  voice-provider auditions as the tracks: by one listener's ear every voice
  matched its track closely, row to row and in a two-person row, and the
  spoken words were the prompt's. Whatever the track holds is copied,
  accent included (one stock voice read with an accent nobody asked for, and
  every row followed), so listen to the track before it goes on a row. A
  track cut from a rendered take the same way (5 s of Wan 3.0 speech with the
  room in it, through `isolate_voice`) held the voice on two MAGI-2 rows with
  new lines, by the same listener's ear.
- **A second character keeps their own voice**, chosen the same way. One
  changer pass over a two-person clip turns both of them into one voice.

---

## VOICES: CHECK THE WORKSPACE HAS ANY

`list_voices` groups by whose they are — the customer's own cloned voices,
ones added from the provider's library, and the ones that ship as standard.

**Read the source field before trusting the list.** If it says the workspace
is seeing the shipped list only, that workspace has **never synced** and the
customer's own voices are not in what you just read. Call `refresh_voices`,
then ask again. Choosing a voice from an unsynced list means telling a
customer they do not have the voice they cloned last week.

---

## WHICH SPEECH MODEL

A spoken shot runs on Eleven v3 (`model: "eleven_v3"`) unless you set the shot's `model`.
`list_provider_models` (provider `eleven`) lists the rest, and one row's
`pricing_note` says it is **the newest speech model**: today that is
Eleven v4 (ElevenLabs, 2026-09-28).

- **A person on camera, or any read a listener called robotic: set
  `model: "eleven_v4"`** with `update_scene` before rendering the line.
  ElevenLabs calls it a net upgrade on v3 in almost every case and its most
  faithful to a cloned voice.
- **It costs what v3 costs**, one credit a character; v4 Turbo
  (`model: "eleven_v4_turbo"`) is half. Both are published rates, **not measured here yet**: read the first
  line's actual cost against its quote.
- **No `style` and no `speed` on v4.** ElevenLabs removed both controls, so
  they are not sent; `stability` and `similarity` still are. Pace a v4 read
  with punctuation and tags, not a number.
- **Audio tags work**, in square brackets, as on v3 (`[whispering]`,
  `[sigh]`, `[soft chuckle]`). ElevenLabs says the model does not always
  follow them, so listen.
- **A voice made with Voice Design may sound worse on v4** than on v3
  (ElevenLabs' own note). Audition a designed voice on both before a job;
  a cloned voice is where v4 is strongest.
- **Speaking another language, v4 drops the voice's own accent** and speaks
  the target language natively. That is deliberate on their side. An accent
  the persona needs must already be in the voice and the line's language.
- The default stays v3 because the caption timing and the faceless voice
  settings were measured on it. Word timing on v4 is unmeasured.

---

## AN EXPLAINER'S VOICE

`voice_explainer` renders **every beat's narration line in one call**, as
ordinary spoken renders — quoted, capped and provenanced like anything else.
Priced **per character**, so the script length is the bill and it can be known
exactly before spending.

It **skips beats with no line or no voice chosen, and names them.** That list
is the thing to read: a silent beat is usually a script gap rather than a
choice, and it is cheaper to notice before the mix than after.

Then `mix_explainer`, which is free. Voice first, mix second, and the mix can
be run again as later takes land.

---

## THE ORDER, FOR A TALKING SHOT

1. `list_voices` — and `refresh_voices` first if the workspace has never
   synced.
2. Write the line. A spoken shot's script is the thing being billed on the
   per-character passes, so it is worth tightening before rendering, not after.
3. Render the spoken shot with `render_scene`. This spends.
4. Render the picture, silent.
5. Free mix with `narrate_take`, **or** paid `lipsync_take` if the face has to
   move.
6. `get_job` to follow either. `select_variant` if the new take should be the
   shot's answer.

---

## WHAT REFUSES, AND WHY IT IS RIGHT TO

- **A capture style that records nobody speaking** refuses a talking-head
  script by name, before anything is created. Six of them do — three record
  nobody speaking and three have the operator's face behind the lens. That is
  a real conflict between what the camera IS and what the shot is doing, not a
  quirk to work around: pick a different capture style or a different shot.
- **An unmeasured audio asset** cannot be quoted for lipsync, and a
  lipsync range outside the voice, or under 0.5 s, is refused.
- **A beat with no line or no voice** is skipped and named by
  `voice_explainer`.

Read the refusal. Every one of them names the gap.

---

## A TRACK THE CLIP SHOULD FOLLOW: REFERENCE AUDIO ON SEEDANCE

A third way, and it is not a voice pass at all: an mp3 or wav attached to the
shot as **reference audio**, which Seedance 2.0 and 2.5 and MAGI-2 render the
clip from.
A voice to speak in, a song to move to, a sound to sync with.

- **Only Seedance 2.0 and 2.5** (EvoLink, fal, ARK direct) **and MAGI-2**
  (EvoLink, Sand AI direct) **take it**, at no extra charge. Any other model
  refuses the render by name rather than ignoring the track. Measured on
  Seedance 2.5 on EvoLink and MAGI-2 on Sand AI (2026-12-03, see "lock the
  voice" above); the other routes are unrun.
- **Wan 3.0 takes no track here, but a fixed seed held its voice.** Three
  rows with different lines, the same `seed`, the same reference picture and
  the voice described in the same words (2026-12-03, Wan 3.0 on the direct
  Alibaba key): one listener heard the same person in all three. Three rows,
  one voice; the seed is the lever, so keep it and the voice words identical
  on every row of that character.
- **Attach it like any reference**: `set_scene_refs` with the file's URL,
  `import_from_drive` into the shot, or the editor's reference strip. At most
  15 MB (12 MB through the editor's upload).
- **2.0** takes up to 3 tracks of 2 to 15 s, 15 s in all, and only beside a
  reference picture or clip. **2.5** takes up to 10 of 2 to 30 s, 30 s in
  all, and a track alone is fine.
- **Turn `with_audio` on** if the clip should come back with sound, and say
  in the prompt what the track is for (*"she speaks in the voice of the audio
  reference"*, *"the cuts land on the beats of the music in the audio
  reference"*; on fal cite it as `@Audio1`).
- **It guides, it does not paste.** The model generates the clip and its sound
  under the track's influence; whether the output carries the track itself,
  word for word, has not been measured (2026-11-18). When the exact recording
  has to be heard, render silent and use the free mix (`narrate_take`) or
  `lipsync_take` as above.
- A track is not a voice-change source or a music bed. Those arrive through
  their own doors and are never sent to the model as reference audio.

---

## A SONG IS NOT A BED

When the song IS the content (a jingle, a music video, a product song),
that is `lotgen-song`: Suno, through EvoLink. Music under a voice, an ad or
an explainer stays here, on ElevenLabs; never send a bed to Suno.

---

## MUSIC, EFFECTS, AND A CLEAN VOICE

The same ElevenLabs key makes more than speech.

- **A bed or an effect is a sound shot.** `add_scene` with kind audio and
  `sound` set: music with its length in seconds (the cut's length; 3 to
  300, instrumental unless you say otherwise), or an effect (0.5 to 30
  seconds, or let the model pick). The prompt describes the sound ("warm
  acoustic guitar, slow, hopeful"; "a drawer slides shut") and is not read
  aloud. `render_scene` makes it; dry_run quotes first. Both bill the
  workspace's ElevenLabs plan credits: an effect 10 a second (measured
  2026-10-15), music about 900 a minute (ElevenLabs names no cost for
  music, so the job shows no actual cost; the account's usage page does).
- **A clip scored with music it was told not to have** keeps its picture:
  `isolate_voice` on the take returns the speech alone as a sound take of
  the same shot, at 1000 plan credits a minute of the take (measured). Lay it on the dialogue
  track in the editor.
- **An episode's assembly does not take a generated bed.** Its disclosure
  says the music is not generated, so `assemble_episode` names the
  difference and waits; upload a licensed track for an episode, or lay the
  generated bed in Premiere. A song that IS the content is the one exception:
  `song_asset_id` (`lotgen-song`).

---

## CHECKLIST

1. Does the face need to move? If not, the free path is the answer.
2. Has this workspace ever synced its voices?
3. For lipsync: is the price read against the right length (the voice's for a still and for pixverse, the longer of clip and voice for sync_v2 and veed_v2)?
   On a voice-over, does each shot's range cover its words, and nothing more?
4. For an explainer: did `voice_explainer` name any skipped beats?
5. Did you re-run `mix_explainer` after the last take landed?
6. A person who speaks in more than one clip: one voice locked before the
   second clip, with its accent written into every read, and nothing
   re-voiced afterwards that the accent was not checked on?
