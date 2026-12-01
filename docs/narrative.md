# Narrative and exhibit script

## Story premise

The museum began as an institution for preserving history. Its curators discovered that an exhibit's description could change the event it recorded. Each revision reshaped the building and gradually erased the people inside it. The Collector preserves the collection, including visitors whose disappearance has already been catalogued.

The player is the last visitor after closing. A prepared exhibit predicts that they will become part of the collection. The curator left an alternate account of a visitor escaping, giving the player a way to change their future. Do not explain the Collector's origin in a cutscene; let its appearance and the records imply the threat.

## Opening

Display after the player reaches the lobby and can look around:

> The closing announcement ended ten minutes ago. The front doors will not open. Somewhere beyond the galleries, a display light switches on.

Lobby placard:

> Welcome to the Museum of Tomorrow. History is never finished. Read carefully before making a correction.

First objective: “Find a way beyond the eastern gallery.”

Interaction tutorial at the first card: “Collect a description. Read it. Place it on the matching exhibit to change what happened here.”

## Exhibit descriptions

### The Great Museum Fire — 1987

Card ID: `fire_1987`. Exhibit ID: `fire_exhibit`.

> A devastating fire consumed the eastern gallery in 1987. The heat weakened the wall beside the locked gallery door until it collapsed, leaving a passage into the curator's gallery. The cause of the fire was never established.

Before rewrite plaque: “The eastern gallery has remained intact since opening day.”

After rewrite caption: “The eastern wall remembers the fire.”

Optional scorched note: “We replaced the record. Why does the smoke remain?”

### The Disappearance of the Curator

Card ID: `curator_missing`. Exhibit ID: `curator_exhibit`.

> The curator was last seen in a private office adjoining this gallery. The office door stood on the eastern wall. On the desk lay the key to the central archive. No record of the curator's departure was ever discovered.

Before rewrite plaque: “No office was ever built beside this gallery.”

After rewrite caption: “A doorway appears where the wall was blank.”

Office note:

> I thought we were correcting history. Then the museum corrected us. It obeys the latest description, even when the event has not happened yet. I left another account on the archive desk. If your name is in the collection, use it.

Key pickup caption: “Central archive key collected.”

### The Last Visitor

Exhibit ID: `final_exhibit`. Display the visitor identity as “You”; do not collect a real name.

Original prediction:

> The last visitor entered after dusk and never left. By morning, the museum had prepared a place for them. Their disappearance completed the collection.

Replacement title: The Visitor Who Left. Card ID: `escape_future`.

> The last visitor refused the museum's account. They crossed the galleries, opened the southern lobby doors, and stepped into the morning. The Collector remained inside. The visitor's place in the collection stayed empty.

After rewrite caption: “The exit unlocks. Your place in the collection is empty.”

Objective: “Return to the lobby and leave.”

## Capture and ending

Capture: “The Collector found you. Your story is not finished.” Buttons: Retry checkpoint; Restart.

Ending, only after crossing the lobby exit:

> Morning reaches the steps of the museum. Behind you, a display light goes dark. For the first time, the label inside says nothing about tomorrow.

Buttons: Restart; Quit. Fade out ambient danger audio. Avoid a final jump scare that contradicts the successful escape.

## Writing and accessibility rules

Keep critical clues in these visible text objects; optional audio may reinforce them. Allow rereading and never time out a card. Use the same room and object names in objectives, labels and inventory. Required clues name the target location directly; optional lore must not introduce additional keys, rooms or solutions. The prototype content file contains the three usable cards and opening/ending strings; remaining plaque and environmental text is ready for scene integration from this document.
