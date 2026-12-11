extends Node
## Scene-independent progression. World adapters own proximity and line-of-sight.
signal changed

const MATCHES := {
	"fire_exhibit": "fire_1987",
	"curator_exhibit": "curator_missing",
	"final_exhibit": "escape_future",
}

var inventory: Array[String] = []
var fire_rewritten := false
var curator_rewritten := false
var has_archive_key := false
var archive_entered := false
var final_rewritten := false
var escaped := false
var captured := false
var checkpoint := "lobby"

func _blocked() -> String:
	if escaped:
		return "Your story is complete. Restart to play again."
	if captured:
		return "Choose Retry checkpoint or Restart."
	return ""

func collect_card(card_id: String) -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not card_id in MATCHES.values():
		return "Unknown description."
	if card_id == "curator_missing" and not fire_rewritten:
		return "Reach the curator's gallery through the fire passage first."
	if card_id == "escape_future" and not archive_entered:
		return "Enter the archive to find this description."
	if card_id in inventory:
		return "You already have this description."
	inventory.append(card_id)
	changed.emit()
	return "Description collected. You can read it again at any time."

func place_card(exhibit_id: String, card_id: String) -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not MATCHES.has(exhibit_id):
		return "Unknown exhibit."
	if MATCHES[exhibit_id] != card_id:
		return "This description belongs to a different exhibit."
	if card_id not in inventory:
		return "Collect the matching description first."
	match exhibit_id:
		"fire_exhibit":
			if fire_rewritten:
				return "The fire exhibit has already been rewritten."
			fire_rewritten = true
			checkpoint = "lobby"
		"curator_exhibit":
			if not fire_rewritten:
				return "Reach the curator's gallery first."
			if curator_rewritten:
				return "The office is already revealed."
			curator_rewritten = true
			checkpoint = "office"
		"final_exhibit":
			if not archive_entered:
				return "Enter the archive first."
			if final_rewritten:
				return "The exit is already unlocked."
			final_rewritten = true
			checkpoint = "archive"
	changed.emit()
	return "Exhibit rewritten. " + objective()

func take_key() -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not curator_rewritten:
		return "Reveal the curator's office first."
	if has_archive_key:
		return "You already have the archive key."
	has_archive_key = true
	checkpoint = "office"
	changed.emit()
	return "Central archive key collected."

func enter_archive() -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not has_archive_key:
		return "The archive door needs the curator's key."
	if archive_entered:
		return "You have already opened the archive."
	archive_entered = true
	checkpoint = "archive"
	changed.emit()
	return "The final exhibit describes you. Read the alternate account on the desk."

func collector_active() -> bool:
	return fire_rewritten and not escaped

func capture() -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not collector_active():
		return "The Collector is inactive."
	captured = true
	changed.emit()
	return "The Collector found you. Your story is not finished."

func retry() -> String:
	if not captured:
		return "There is no capture to retry."
	captured = false
	changed.emit()
	return "Retry at the %s checkpoint. Committed progress is retained." % checkpoint

func exit_museum() -> String:
	if not _blocked().is_empty():
		return _blocked()
	if not final_rewritten:
		return "The lobby exit is locked. Rewrite your future first."
	escaped = true
	changed.emit()
	return "You escaped. Your place in the collection stays empty."

func restart() -> String:
	inventory.clear()
	fire_rewritten = false
	curator_rewritten = false
	has_archive_key = false
	archive_entered = false
	final_rewritten = false
	escaped = false
	captured = false
	checkpoint = "lobby"
	changed.emit()
	return "A new visit begins."

func objective() -> String:
	if escaped:
		return "You escaped."
	if captured:
		return "Retry checkpoint or restart."
	if final_rewritten:
		return "RUN. Get back to the lobby exit!"
	if archive_entered:
		return "Rewrite your future using the alternate description."
	if has_archive_key:
		return "Find and open the hidden archive somewhere in the curator gallery."
	if curator_rewritten:
		return "Collect the key from the office desk."
	if fire_rewritten:
		return "Find the curator's record and reveal the office."
	return "Find a way beyond the eastern gallery."
