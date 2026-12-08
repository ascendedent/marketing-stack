---
name: lotgen-models
description: >
  Choosing which provider and which model a shot renders on — the judgement this product
  deliberately does not make for you. Use when the user says "which model should I use",
  "what should this render on", "is fal cheaper than going direct", "compare the
  providers", "can this do twelve seconds", "which one makes audio", "why did it come
  back 16:9", "why is the face missing from my render", "why was that quote unknown", or
  names a model and you need to know what it will change about the shot. Choosing costs
  nothing. Read this before pointing a lot at a provider, and long before rendering one.
---

# Choosing a model

**Nothing in this document spends money.** Listing providers, listing models,
quoting a shot and reading the workspace are all free and all read-only. Money
moves at `render_scene`, at `render_project`, and at the paid post passes —
nowhere else. So there is never a reason to guess: quote the two candidates and
read the answer.

Every number below is an **illustration of an axis**, not a lookup. Rates,
limits and shelves change; the tools answer at runtime. What is worth carrying
in your head is which axis decides, and what a mismatch does to a shot you have
already paid for.

---

## THE FOUR QUESTIONS, AND THE THREE TOOLS PEOPLE MERGE

| question | call |
|--|--|
| what CAN this provider do, and is there a working key? | `list_providers` |
| which models can this key run, and which are switched on? | `list_provider_models` |
| what does it CHARGE for this shot, and what will it change? | `estimate_render` |
| how has it behaved **for us**? | `get_provider_health` |

**`list_providers` reports capability, not price.** That is the confusion this
section exists for. A provider being able to make a ten-second 1080p clip with
audio says nothing about whether it is the cheapest, the dearest or the only
one that can. Price is a separate question with a separate call, and the answer
depends on the shot.

`get_provider_health` is success rate and p50/p90 latency **from this
workspace's own jobs**. A provider the workspace has never used is absent from
it — which means unknown, not bad. Do not report an empty health row as a
warning.

---

## A MARKETPLACE ROW'S CAPABILITY IS A UNION

The single most expensive misreading here.

fal, EvoLink and Runway are **gateways**: one stored key runs many labs' models,
and each model is a row of data describing how to spell one request rather than
an adapter of its own. When `list_providers` reports what such a provider
supports, it reports the **union across the whole shelf** — the longest
duration any row reaches, every resolution tier anything publishes, the highest
reference count on the list. **Nothing you can actually run does all of it.**

So a marketplace's headline capability is a promise no single model keeps. Ask
per model instead: `list_provider_models` for the rows, and `estimate_render`
with `model` set, which narrows to that row's own limits before it prices
anything.

A direct provider does not have this problem in the same way, but two of them
have a smaller version of it: one vendor key can run more than one model family
— BytePlus ARK runs two Seedance generations off a single key, and they differ
by a factor in price and by a spread of seconds and resolution tiers in what
they accept. **One lab is not one model.** `list_provider_models` returns an
empty list only where the provider genuinely runs one thing.

---

## DIRECT FIRST, GATEWAYS AS THE FALLBACK

**Render a model on its own direct provider.** That is the product's default,
and the owner's (2026-10-26):

| the model | its direct provider |
|--|--|
| Gemini Omni | omni |
| Kling | kling |
| Seedance | seedance (BytePlus ARK) |
| MiniMax Hailuo | minimax |
| Wan 2.7 and 3.0, HappyHorse, HappyWan | alibaba |
| Grok Imagine | xai |
| FLUX video | bfl_video |
| Runway's own Gen-4.5 and Aleph | runway |
| Nano Banana, GPT Image, Seedream, FLUX stills | nano, openai, seedream, bfl |

**Veo is legacy: new work renders on omni.** Google shut down every Veo 3.1
model on the Gemini API on 2026-10-22 and named Gemini Omni Flash as the
replacement, so the veo provider refuses by name; Google's pricing page lists
no Veo, and fal's Veo 3.1 Fast says it retires on 2026-11-17. The omni provider
renders Gemini Omni 1.2 Flash since 2026-11-12 (Google moves every 1.1 request
to 1.2 on 2026-12-03), about $0.07 a second at 720p. Reach for Veo 3.1 (fal's
Lite and Fast rows, or Runway) only when the user names it or Omni cannot do
the shot (Omni renders 720p only, 3 to 15 seconds, up to three reference
pictures, and cannot end on a frame), and say which.

**Several references (a person AND a product):** Kling 4.0 takes up to ten,
on the direct Kling key (`kling-4.0`), on fal (`kling/v4`), on EvoLink and on
Runway; Seedance 2.5 US on fal takes thirty. Kling 3.0 on fal and direct takes
one, so a two-picture pack on it sends only the first.

**HappyWan (Alibaba, 2026-12-07) renders 2 to 45 seconds in one take,** with
sound, a first and a last frame, and up to fifty reference pictures: direct as
`happywan` on the alibaba key, or `happywan-1.0` on EvoLink. Both quote from
the published per-second rate; neither has been measured against a bill.

**fal, EvoLink and Runway's third-party shelf are the fallback,** taken only
for one of these reasons, and the user is told which one:

- the direct provider has no key, or its key has `key_error` set
  (`list_providers` says both);
- the direct route refuses the input: ARK refuses a person it did not make
  (the next section), and ARK is not available in the US;
- the direct route lacks the model, the feature or the limit the shot needs:
  Wan 3.0, MiniMax H3, a 4K tier, or a length or reference count past the
  direct cap;
- the direct route cannot be quoted while the workspace's `unpriced_policy`
  blocks it (Alibaba, until its international billing has been opened once).

**A cheaper gateway quote is not, on its own, a reason to leave the direct
route.** Among the gateways that carry the model, choose by the quote. The
three consequences below are how that choice goes wrong.

**1. The same model sits on several shelves at different prices, and the
ordering is not consistent.** One gateway carries a video model at roughly
three times the direct rate on the vendor's own key; the same gateway carries
another at about half what the vendor charges directly. Both are true at once.
This is why some catalogue rows ship **switched off** with the price comparison
that decided it attached to the row — never a bare flag, because "off" with no
reason is a decision nobody can audit. It stays a default and never a gate: an
override turns it back on, and naming the model explicitly always works.
**Compare with `estimate_render` on the same shot, never by reputation.**

**2. An uncatalogued model still submits, and cannot be quoted.** Paste a slug
the catalogue has no row for and a gateway will send it with a generic body —
prompt, duration, aspect, and the first reference as an opening frame — but the
estimate comes back **unknown** rather than invented. That is deliberate: a
wrong price corrupts the dry run, the kept-versus-discarded meter and the spend
cap all at once. What happens next is the workspace's `unpriced_policy`, on
`get_workspace`: `block` refuses it, `allow` runs it and it spends against a cap
it could not be counted against in advance. Decide that deliberately with
`update_workspace` before pointing anything at a slug the product does not know
— and note that one direct provider quotes unknown for **everything** until its
international billing has been opened once, so it needs `allow` to render at
all.

**3. Whether the bill is ever measured is a property of the provider.** Some
report what a job actually cost and the workspace's spend is reconciled against
it; one large gateway returns no per-request cost at all, so every row on it is
billed on our estimate forever. That is not a failure to reconcile, and it is
the reason a total from `get_usage` can be part measured and part estimated.

---

## A PERSON ON SEEDANCE 2.x: ARK REFUSES A FACE IT DID NOT MAKE

Seedance 2.5 and the 2.0 series on the direct ARK key (provider `seedance`)
refuse any picture that looks like a real person: an opening frame, a chained
last frame, a creator plate sent as a reference. The job fails in seconds with
"the input image ... may contain real person" (ARK's
`InputImageSensitiveContentDetected.PrivacyInformation`), nothing is charged,
and re-sending or rewording does not change it. A photorealistic generated
person counts. The quote does not warn yet, so this is on you.

ARK makes three exceptions (BytePlus's portrait asset guide,
docs.byteplus.com/en/docs/ModelArk/seedance-portrait-asset-guide, updated
2026-11-02, read 2026-11-12):

1. **Its own outputs, on the same ARK account, untouched, within 30 days.** A
   Seedance 2.x video with a face, **the last frame ARK hands back with it**, and
   a Seedream 5.0 **text-to-image** picture. Cross-platform, cross-account,
   edited, compressed or expired files lose the trust.
   **Text-to-image means NO reference pictures of any kind, product photos
   included.** BytePlus trusts "Seedream 5.0 lite/pro/flash text-to-image"
   only; image-to-image is not on the list. The 2026-11-12 bake-off hit it
   twice: S5's Seedream still (a woman holding the spray can, made on the same
   key WITH the can's ref pack) was refused as an opening frame, unedited,
   minutes old. BytePlus also warns that "compressing or forwarding files may
   invalidate trust".
2. **ByteDance's Digital Character Library**: free preset virtual people,
   picked in the ARK console (Model Playground, Digital Character Library;
   one-time agreement), each picture an id like `asset-20260410114236-8cdfz`,
   sent as `asset://<id>`. BytePlus has no API to browse it, so LOTGEN keeps
   the console's 221 American characters with their tags in English:
   `list_ark_characters` filters them by gender, age, ethnicity, looks, build,
   hair, skin, eyes, facial hair and words (occupation, backstory). Match the
   brief's person and let the user choose: in claude.ai the matches come back
   as a card of portraits with a button each. Always pass the shot's
   `scene_id` (add the shot first): that button then puts the person on the
   shot, with nothing for the user to approve. A user can also paste
   an id from the console. Seen working 2026-11-12: a 40-year-old character
   with the spray can's two-picture pack, direct Seedance 2.5, same face in
   every frame, the label readable, $1.17 billed as quoted. Documented as a
   reference picture only; whether it can open a shot as its first frame is
   not confirmed. The prompt names it "Image 1", never by its id. An OPTION, never
   a requirement: it is ByteDance's stock cast, not the brand's creator, and
   other ARK customers can use the same face. Say that before offering it.
   **First, once per ARK account:** the account owner accepts BytePlus's
   Asset Library terms (ARK console, Model activation, "Open material asset
   library permission"). Until then ARK refuses the character with "Your
   account has not activated the Asset Service", before anything is charged
   (seen 2026-11-12). It is a legal agreement: the owner clicks it, not you.
   **How, in LOTGEN (since 2026-11-12):** pick with `list_ark_characters`
   (or take the user's id), then put the row's asset ids on the shot with
   `ark_characters` on `add_scene` or `update_scene`
   (several people, several ids). Keep the shot on provider `seedance`;
   every other model ignores it and the quote says so. It cannot share a
   shot with an opening frame (the quote blocks that), so describe the scene
   in words and let the pack carry the product. LOTGEN appends which Image
   number the person is. Not yet seen on a paid render: check the first take.
3. **A real person verified in the ARK console**, passed the same way: the
   person scans an invitation, logs in to their own BytePlus account and
   passes face verification; the account needs real-name or enterprise
   verification. Console-only on the free tier. Not sent by LOTGEN yet.

(BytePlus also has a private virtual avatar library for your OWN invented
people, which must not resemble a real person. It needs enterprise
verification and a paid tier for the API, so it is the owner's decision, not
something to suggest mid-lot.)

So for a shot with a person in it on Seedance 2.5:

| the shot | where it renders |
|--|--|
| no person in any picture it sends (product, hands with no face, text only) | ARK, at the ARK price |
| opens on, chains from, or references a person **ARK made on this key** | ARK, if the whole chain stayed on ARK (below) |
| opens on, chains from, or references a person made anywhere else | EvoLink's `seedance-2.5`, which took a generated woman's chained frame on 2026-10-14 (one measurement; its own policy is unpublished) |
| opens on a Seedream still of a person that was made WITH any reference picture (a person holding the product, made with the product's pack) | **not ARK**: refused, 2026-11-12. EvoLink's `seedance-2.5`, or Kling 4.0 with the person and the product as two references (below) |

**A lot with `content_filter_off`** (`update_lot`, `lotgen-cost`) relaxes the
provider's content filter only on EvoLink's Seedance 2.0 and 2.5, at 1.1x.
ARK's Seedance has no such switch, so a shot that needs it renders on EvoLink.

**A motion clip or a reference track** (`set_scene_refs`, `lotgen-refs`):
Seedance 2.0 and 2.5 take both on every route (EvoLink, fal, ARK), on their
reference route. A track goes to no other model: the quote refuses it by name.
A clip also goes to the motion rows (Kling 3.0 Motion Control, Wan Animate
Move and Replace, Wan Motion) and Kling O3 Reference. On Seedance the clip's
seconds are billed; a track costs nothing extra.

**The person-plus-product trap.** The shot an ad needs most, a person holding
the product, is the one ARK cannot open on: the product needs its reference
pictures to come out right, and a still made with reference pictures is not
trusted. Pick one, and tell the user which and why:

- **EvoLink's `seedance-2.5`** for that shot, opening on the still with both
  in it. The default.
- **Kling 4.0** (`kling-4.0` direct, `kling/v4` on fal, EvoLink, Runway) with
  the person and the product as two references, no opening frame.
- **ARK**, opening on a Seedream still of the person made from words alone,
  with the product described in words. Warn first: with no reference picture
  the product's label and shape drift.
- **ByteDance's character library** (exception 2), when the user is happy
  with a stock face: `ark_characters` on the shot, the product's pack as its
  references, no opening frame. Warn that it is not their creator and that
  other ARK customers can cast the same one.

**To keep a person on ARK, make the person on ARK.** Compose the creator plate
as a still on `seedream` from text alone, no
references, and use that file as it came back: no `edit_still`, no upscale,
crop, reframe or text layer on any picture with the face in it. Then render the
first video shot of the chain on ARK, and chain the rest on ARK so each shot
opens on the last frame ARK returned. One shot rendered on EvoLink in the
middle of the chain breaks it for every shot after.

**Measured 2026-10-14:** an ARK take of a photorealistic woman, then a shot
chained from the last frame ARK returned with it, both on Seedance 2.5 on the
same key. LOTGEN stored that frame and sent it back, and ARK accepted it: same
woman, same kitchen, $0.4155 actual = quote. A Seedream 5.0 plate on ARK is
still unmeasured (the image model was not switched on); if ARK refuses the
first shot built on one, the lot's person shots go to EvoLink, and say so.
A character map (lotgen-map) made on `seedream` from words alone, with no
`creator_asset_id`, is the same kind of picture, and cast as the creator it
is the plate.

---

## THE TWO BYTEPLUS ROWS TO KNOW: SEEDREAM 5.5 AND SEEDANCE 2.5 FLASH

Both run on the direct ARK key. Each was rendered once here at its cheapest
setting on 2026-11-24 and billed what it quoted; the other tiers are
published figures. Quote before you render.

**Seedream 5.5 is the default still.** Provider `seedream` with no model
named renders `dola-seedream-5-5-261028` (since 2026-11-24): $0.020 a picture
up to about 2.6 megapixels, $0.035 above, plus $0.008 for every input
picture. Seedream 5.0 Pro (`dola-seedream-5-0-pro-260628`) is $0.045 and
$0.09 with its first reference free, and is chosen by naming it. A person made on 5.5 from words alone
holds on direct ARK Seedance: one such still was accepted as an opening
frame on 2026-11-24 (one face, on Seedance 2.5 Flash), the same exception
the section above describes for 5.0. A character map takes the default too.

**Seedance 2.5 Flash is what the direct key renders when no model is
named** (since 2026-11-24; it was 2.0 Fast). Provider `seedance`, model
`dreamina-seedance-2-5-flash-261115`: $7.00 per million tokens against
Seedance 2.5's $10.70, so a 5-second 720p clip is about $0.76 against $1.16.
What it gives up: 480p and 720p only (no 1080p, no 4K), no draft mode, ten
reference pictures where 2.5 takes thirty. Lengths are the same 4 to 30
seconds. **A shot that must deliver at 1080p or 4K, or needs a draft, names
Seedance 2.5** (`dreamina-seedance-2-5-260628`): on the default, a 1080p ask
is rendered and quoted at 720p. On EvoLink the same
model is `seedance-2.5-flash` ($0.091 a second at 480p, $0.195 at 720p,
published), with reference pictures or one reference clip.
`list_provider_models` shows which default this deployment runs.

---

## MAGI-2: 1080P AT A TENTH OF THE PRICE, AND HOW TO WRITE FOR IT

Sand AI's model (released 2026-11-24), on the EvoLink key: provider
`evolink`, model `magi-2`. Added 2026-11-26.

**There is a direct route, and it renders.** Provider `sand` is MAGI-2 on a
Sand AI key of the workspace's own, $0.08 a second as published. Sand AI
admits API accounts one by one: a key from an account it has not admitted is
stored, and its renders are refused with a sentence saying so, so check
`list_providers` for a `sand` key with no `key_error`. MEASURED on 2026-12-01,
five 5-second reference takes at 1080p 9:16, four submitted together: every
one rendered, in 106 to 278 seconds, delivered 5.2 seconds for a 5-second
ask, and held the referenced person and product. On the same prompts that
garbled print through EvoLink (the table below), all five spelled every line
right, the smallest included, with the product at two thirds, a third and a
sixth of the frame. That is five takes against two a size on EvoLink, so
read it as "much better so far", not a rate. Sand AI reports no charge to
LOTGEN, so the bill is on Sand AI's own Usage page, not in `get_usage`'s
actuals. Sand AI's published limits are per organization, shared by every
key in it: five generations at once (more wait in Sand AI's queue) and 20
new generations a minute. Direct also honours a seed (EvoLink's route has
no seed field). It keeps the same limit as EvoLink on an opening frame
beside references.

**What it costs and what it makes.** $0.08 a second, sound included, and
1080p is the only size. Clips run 4 to 30 whole seconds, so the least a take
costs is $0.32 and a 5-second clip is $0.40. The same 4 seconds at 1080p on
Seedance 2.5 through the same key quoted $2.955: about nine times more.
Measured on 2026-11-26: a 4-second take quoted and billed $0.32 on the text
route and on the image route, a 5-second reference take $0.40, each
delivered 1080x1920 for a 9:16 ask in about 160 seconds. Running several
at once does not slow them: eight submitted together on one key all
finished in 143 to 170 seconds. Under upstream load it is another matter:
some takes took 213 to 523 seconds that day, and on 2026-11-27 three took
about 19 to 21 minutes and still delivered. So a long `rendering` is a wait,
not a failure, and not a reason to stop batching; tell the person it can
take twenty minutes on a bad afternoon rather than cancelling at five.

**What it gives up.** No 480p or 720p, so there is no cheap draft: the cheap
test is a 4-second clip. No draft-and-finalize. No seed and no negative
prompt on the route, so say what you want and leave "no" out except for
sound. It is not a tagged model: see the reference rules below.

**Sound is a switch, and `quick_shot` leaves it off.** A take made with
`quick_shot` came back with no sound track because the shot's `with_audio`
was false, and a quoted line in the prompt does not turn it on. Set
`with_audio: true` with `update_scene` (or on `add_scene`) before rendering
anything with a voice. That is true of every native-audio model here, and
it is the first thing to check when a clip is silent.

**What it carries.**

| You give it | Where it goes | What happened |
|--|--|--|
| Words only | text route | A believable person and room, twice. Both takes reordered the beats (a sip nobody asked for, before the line) and put a small mark on a plain sweatshirt |
| An opening frame (`set_start_frame`) | image route | Opened on the still and kept the face, the room and the prop for all 4 seconds |
| An opening and a closing frame (`continuity_mode: native_flf`) | image route, two pictures | Declared from the route's documentation; not rendered here |
| Two or more reference pictures (up to 10) | reference route | A person from one still and a product from another, placed in a new location, both recognisable |
| A character sheet beside one other reference | reference route | Took the back view, the wardrobe and the shoes from the sheet and matched the face, four takes of four, from a Seedream sheet and from a GPT Image 2 one (lotgen-map) |
| Exactly one reference picture, no frame | image route, as the opening frame | LOTGEN's rule for every gateway model: one picture alone is the first frame, not a likeness. The take opened on the still's own room and then cut to the location the prompt described. Add a second reference, or set it as the frame on purpose |
| An opening frame and references together | image route; the references are dropped | The quote says so. Only Seedance sends a frame beside its references (lotgen-refs) |
| A reference clip or tracks | reference route (one clip, up to 5 tracks of 2 to 30 s) | Declared from the documentation; not rendered here |

One take each, on one invented person and one invented product, so read
the third column as "it can", not "it always does".

**Naming references.** There are no tags. Number the pictures in the order
they are attached and give each one a job and a limit, in a sentence:
"Image 1 is the woman: take her face, hair and sweatshirt from it and
nothing else; its kitchen is not the location. Image 2 is the product, kept
exactly as shown." That wording is what carried both into a new setting.
Without the limit a reference brings its background with it. On a lot with a
reference pack LOTGEN appends its own numbered line; write yours to agree
with it (`get_project` shows the order).

**Writing the prompt.** Sand AI says the finished model fills in less of the
story on its own than its preview did, so state more than you would for
Seedance:

- **Order:** who, where, what happens, the light, the camera, the sound.
  Fixed things first, movement second.
- **One action and one camera move** in a clip under ten seconds. Two linked
  actions up to fifteen. Past fifteen, write a timed shot list: the setting
  and the people once at the top, then a line for each shot with its
  seconds, one framing, one move, one action, its line and its sounds. The
  timings are a guide; the cuts land near them, not on them.
- **A spoken line goes in double quotes with the speaker named**, inside the
  shot it belongs to: `she says, "Okay, this one actually works."` Describing
  what somebody says instead of quoting it is the common mistake. Keep it
  short: about 10 words in a clip under ten seconds. Write the line in the
  language it should be spoken in; do not ask for a translation.
- **Name each sound by its source** and end with `no music` unless you want
  a score. Left unsaid, the model chooses.
- **From a still, write only what changes.** "What moves: ... What stays
  still: ... Camera: ... Sound: ..." The picture already sets the scene, and
  describing it again invites a second version of it. Anything that leaves
  the frame needs a reason (a door, a turn), or it fades out.
- **Where it is weak**, by Sand AI's own account: very fast motion breaks a
  subject's path, a soundscape with many layers comes out thin, and flat 2D
  animation moves too smoothly in wide shots.

The structure and the limits above come from Sand AI's launch notes and
from guides written in the model's first three days. What was run here is
the table above: seven takes on 2026-11-26.

**Against Seedance 2.5** (2026-11-26, the same prompt and the same opening
still, one take each at 1080p 9:16, 4 seconds): from the still, both kept
the person, the room and the prop, and both carried a sound track. From
words alone both made a usable clip; MAGI-2 took more liberties with the
order of the beats, in both of its takes. Nobody has yet compared the voices by ear or the two
models over a long run of takes, so this is "close enough to use where it is
strong", not "equal".

**On real products** (2026-11-26, two products from their own photographs,
MAGI-2 two takes a shot and Seedance 2.5 one, 21 takes in all across both
tests; MAGI-2 $0.32 to $0.40 a take, Seedance $2.955 to $3.694):

| What was asked | MAGI-2 | Seedance 2.5 |
|--|--|--|
| A person from a reference, holding the product | Kept the person's face in every take | Drifted to a younger face in all three reference takes |
| A multi-part object, back and front, from photos | Closest to the photos, parts in the right places, the same in both takes | Right, a little slimmer |
| Printed text, product filling the frame | Correct | Correct |
| Printed text, product small in a person's hands | Garbled the mid-size words; drew the product about half size | Correct, right size |
| Printed text, animated from a still that already held it | Garbled it in the first frames | Kept it legible |
| A physical action in order (plug it in, pull a tape) | One product done backwards with a cut; the other done right but with the camera drifting off a static ask | Done as written, in one move |

The MAGI-2 column is EvoLink's route; the direct `sand` route did not garble
print in its first five takes (above).

So: **MAGI-2 for a talking person and for the product as an object in its
own shot; Seedance 2.5 when the print has to stay readable in somebody's
hands, when the action has to be physically right, or when the shot opens on
an approved still with print on it.** On MAGI-2, give a printed product its
own close shot rather than asking for it beside a face, state its real size
in the prompt, and check every word before mounting the take. Two takes of a
shot on MAGI-2 cost a fifth of one on Seedance, so render two and pick.

Render time through one EvoLink key: MAGI-2 about 160 seconds a take when
the service is quiet (22 takes, eight of them at once) and 213 to 523 at
busier times; Seedance 2.5 a median of 178 seconds over 7 (119 to 266).

**When to choose it.** A 1080p delivery where the price matters, a long
clip (up to 30 seconds in one take), a shot from a still, or a person and a
product from references in a new setting. **When not to:** a shot that must
open on an exact still and also carry maps (Seedance's tagged frame), a
lot that renders on the direct BytePlus key, or a workflow that drafts at
480p first.

---

## SEEDANCE 2.5: WHAT IT ADDS, AND THE WORDS THAT HELD

What follows was seen on one product ad run
(2026-10-27, Seedance 2.5 at 1080p in Higgsfield, with Seedream 5.0 Pro
references), not through LOTGEN's own adapters. Treat each line as measured
there and unmeasured here.

- **It scores the clip.** A clip with no sound described comes back with
  music. The closed sound list held (*"There is no music at all, no score
  and no soundtrack, only these sound effects, in order: ..."*, lotgen-prompt
  has the form), and still failed now and then; `isolate_voice` keeps the
  picture and returns the speech alone.
- **It voices whoever is on screen.** A person in frame with no line gets
  one. *"Her lips stay closed throughout"* held, for a performance under a
  voice-over added in the edit.
- **It cuts inside a clip when told where.** *"N setups joined by hard
  cuts"* in the header and `Shot N (a–b s): ... Hard cut.` per setup gave
  three to eight setups in 5 to 12 seconds, each on its window. That is the
  multi-shot mode in lotgen-prompt, and it is a Seedance mode: on Omni, Wan
  and Runway LOTGEN leads every clip with the vendor's single-shot words.
- **A reference outweighs the text.** An object in a reference comes back
  however the prompt removes it; drop the reference (lotgen-product's
  failure table).
- **A clip can be extended backward from its first frame.** Too short for
  its line, a clip was lengthened in Higgsfield by generating the seconds
  BEFORE its first frame rather than regenerating it, which kept the take
  that had landed. LOTGEN has no one-call extend; the nearest move is a
  lead-in shot that opens on a still you choose and ends on that take's
  opening frame (`set_start_frame`, `set_end_frame` with a still of the
  frame, `continuity_mode: native_flf`; a closing frame alone is refused),
  which Seedance 2.5 renders on ARK and on EvoLink (lotgen-continuity's
  keyframes). Not yet tried as an extend.

---

## ONE KEY, SEVERAL PROVIDERS — AND A KEY THAT LAST FAILED

Keys belong to a **platform**, not to a model. One Google key pays for three
providers here; one ARK key pays for a video provider and a stills one; one
Runway key pays for its video shelf and its stills shelf. So "we have no key for
that" is often wrong, and the provider row says where a borrowed credential
comes from rather than leaving it a surprise.

Two fields decide whether a render can happen at all:

- `key_configured` — a key is stored.
- `key_error` — that key **last failed to render**, in the provider's own
  words: an empty prepaid pack, a rejected credential.

**A stored key with `key_error` set cannot render.** A prepaid Kling pack at
zero is still a configured key, and treating it as ready is how a submit gets
spent on nothing. Pick another provider rather than queueing a job that fails
after it is enqueued.

Read the row's `note` too. It carries the vendor fact that decides the choice
and lives nowhere else — prepaid packs with a high floor, a cheap direct
provider that is **not available in the US** so the gateways are the only route,
a stills model that must be switched on in the vendor's own console first.

---

## THE AXES THAT ACTUALLY DECIDE

A model changes a shot it cannot make as asked. `estimate_render` names every
change before you spend, and the rule behind it is absolute: **no degradation is
ever applied that was not named in a quote.**

| axis | what a mismatch does to your shot |
|--|--|
| **references** | a model that takes none **drops them all** — the creator's face is not in the render, and it succeeds anyway. Over the cap: the first N are sent and the rest stay on the pack. Some rows use a reference as the **literal opening frame**, so a plate in the wrong shape ships letterboxed. A clip-only model refuses the stills and says so, which is different from taking no references at all. A few rows **require** a picture and cannot render without one |
| **duration** | a fixed set snaps to the nearest and is **billed at the nearest** — one provider accepts 4, 6 or 8 seconds and refuses 5, quoting a range that includes it. Over the ceiling comes back short; under the floor is delivered and billed at the floor |
| **resolution** | a tier the model does not offer is quietly **downgraded and billed at the tier that ran** |
| **aspect** | an unsupported shape becomes the nearest of the same orientation. One provider has no aspect parameter at all: text-to-video is 16:9 and image-to-video follows the frame it was given |
| **audio** | some models **always score and cannot be silenced** — the track arrives and is billed whether the shot asked for one or not. Others make none, so a line written for the shot goes unspoken |
| **first frame** | a shot chained to the one before it cannot render on a model that will not start from another shot's last frame |

### Degrade or block

| severity | meaning | what to do |
|--|--|--|
| `degrades` | still the shot, differently | decide, **tell the user**, and pass `accept_degradations` if they agree |
| `blocks` | the reason the shot exists is gone | pick another model. There is no override and there will not be one |

`accept_degradations` answers `degrades` only. A talking head whose creator
reference would be dropped is the wrong model, not a shot somebody consents to.
On `render_project` the refusal applies to the **whole batch** — one degrading
shot stops the other nine — which is why the flag exists on that door too.

**Pass `refs` and `continuity_mode` when you quote.** `estimate_render` prices a
hypothetical shot rather than reading one, so without them the single
incompatibility that costs a real take — a face silently dropped — cannot be
reported, and you get a clean quote for a render that will not contain what you
asked for. Where the shot is driven by a clip, pass `input_video_sec` and
`input_video_fps`: three rows bill in **frames**, so the same clip costs twice
as much at 60fps as at 30, and without the rate they quote unknown rather than
guessing.

### Seeds, and why variants can fail on a working key

Variants are the same shot rendered N times differing only by seed. One provider
**refuses a seed outright**, which fails every variant batch on it; another
drops it silently, so the takes differ but none can be reproduced. If the user
wants a reproducible re-roll, that alone decides the provider — check before
queueing four jobs.

---

## CHOOSING, BY WHAT THE JOB IS

| the job | the axis that decides | how to check |
|--|--|--|
| a talking head, or any shot carrying a creator plate | takes reference images at all | `estimate_render` with `refs` set to the real count |
| a shot that continues the previous one | last-frame chaining | quote it with `continuity_mode` |
| a person on Seedance 2.5 | who made the face: ARK refuses one it did not make | the section above |
| a product across several angles | the reference cap **on that model**, not on the marketplace | `list_provider_models` |
| dialogue or sound inside the clip | makes audio, and whether it can be turned off | `list_providers`, then quote with `with_audio` |
| a clip that follows a voice, a song or a sound you have | takes reference audio: Seedance 2.0 and 2.5 only | attach the track, then `estimate_render` or a dry run |
| a clip that copies the motion of footage you have | takes a reference clip, and bills its seconds on Seedance | attach the clip, then quote with `mode: v2v` and `input_video_sec` |
| a strict 9:16 or 4:5 delivery | the aspect list — several providers refuse 4:3, 3:4 and 4:5 outright | `estimate_render` with `aspect_ratio` |
| anything longer than about ten seconds | the ceiling on the chosen row | `list_provider_models` |
| fixing a clip you already have | this is not a render at all | `list_video_edit_tiers`, and `lotgen-post` |
| a still | the provider's modality — stills are sized by token budget, not pixel height | `list_providers` |
| a spoken line | the speech provider, billed per character | `list_providers` |
| "the cheapest one" | nothing, until you quote it | `estimate_render` on each candidate, same shot |

**A model that fixes a take is a different shelf from a model that makes one.**
`list_video_edit_tiers` rows name a `provider` of their own, and a workspace can
hold a key for one tier and not another. Do not assume the provider a lot
renders on can also edit it.

---

## THE ORDER

```
list_providers          can it, is there a key, did that key last fail
       ↓
list_provider_models    which row — the marketplace union is not a model
       ↓
estimate_render         per candidate, with the REAL shot: refs, continuity_mode
       ↓                read incompatibilities, not just the number
get_workspace           the cap, and the unpriced_policy
       ↓
render_scene            ONE shot first  ← money
       ↓
get_job                 cancel_job if it is wrong
       ↓
render_project          the rest, once the choice is proven
```

**Render one shot before rendering the lot.** The expensive mistake in this
product is not a bad model, it is a bad model applied to six shots at once. One
take on the candidate answers what no capability list can: whether it looks
right.

---

## CHECKLIST

Before you point a lot at a provider:

1. Did you quote the **model**, or only the provider? A marketplace's
   capabilities are a union nothing runs.
2. Did the quote carry the real shot — references, continuity, and the clip's
   length and frame rate where there is one?
3. Did you read the incompatibilities, and is anything `blocks`?
4. Have you told the user what will be degraded, in the provider's own words,
   before asking them to accept it?
5. Does the workspace hold a key that has not just failed, and do you know which
   platform it comes from?
6. Was the model quotable at all — and if not, is `unpriced_policy` set the way
   the user would want?
7. Is this the model's direct provider? If not, which of the four fallback
   reasons forced the gateway, and did you tell the user? Among gateways,
   did you quote each one that carries the model?
8. Is one shot rendered and looked at before the other five are queued?
