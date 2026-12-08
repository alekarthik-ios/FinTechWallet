# AI Review Log

How I use AI on this project: I write the spec and the red tests first, an AI tool generates
the first draft of the code, and I review it before anything merges. Every mistake the review
or the tests catch is logged here.

| Field | Meaning |
|---|---|
| Ticket | The FTW ticket the change belongs to |
| What the spec asked | The rule the code had to follow |
| What the AI got wrong | The mistake in the generated draft |
| How it was caught | Code review, or which test |
| Root cause | AI error, or a gap in my spec |
| Fix | What changed |

---

## FTW-5: Idempotency key (Dec 7, 2026)

### 1. Editing during an in-flight send could charge twice
- **What the spec asked:** a new key when the user edits the amount or recipient.
- **What the AI got wrong:** it cleared the key on every edit, but the amount and recipient
  fields stayed editable while a payment was sending. Sequence: send with key A → edit
  mid-flight clears A → timeout (server already charged with A) → retry with new key B →
  charged twice.
- **How it was caught:** my code review, walking through the timeout scenario step by step.
- **Root cause:** a gap in my spec. It never said what happens if the user edits during a send.
  The AI implemented the spec exactly, including the gap.
- **Fix:** both TextFields use `.disabled(viewModel.isSending)`.

### 2. The ticket's core scenario had no test
- **What the spec asked:** the fake server saves the charge, then times out; a retry with the
  same key returns the saved transaction.
- **What the AI got wrong:** it implemented the behavior correctly but only tested
  "same key twice". The timeout-then-retry path was untested.
- **How it was caught:** my code review against spec section 2.
- **Root cause:** AI error. It tested the easy path, not the reason the ticket exists.
- **Fix:** `test_timeoutThenRetry_returnsSavedTransaction`. Break test: moving the save below
  the throw turns it red.

### What the AI did well
- Kept key creation in the ViewModel only; the use case and repository pass it through.
- Made the fake server an actor and saved before throwing, as the spec required.
- Replaced four `as!` force casts with a safe cast.

---

## Template for the next entry

### N. <one-line summary>
- **What the spec asked:**
- **What the AI got wrong:**
- **How it was caught:**
- **Root cause:**
- **Fix:**
