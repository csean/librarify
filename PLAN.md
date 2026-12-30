# Plan

**You're in a shop holding a book, record or movie. Librarify tells you whether you own it, and on what medium.**

## What we decided

- **Who it's for.** Someone who collects more than one kind of media, standing in a shop, wondering if they already own the thing in their hand.
- **What counts as owning it.** Any edition. The app always says what you have, medium first ("You own this on CD"), and never says whether to buy.
- **How the collection gets in.** By camera. Scanning never stops to ask questions. Unclear items go to a "needs a look" pile for later.
- **When to trust a "no".** You mark a group as finished, such as "all my vinyl". Until then, "not on your shelf" also says which groups are incomplete.
- **Who gets an account.** One person at first, plus a public demo that resets itself. Items belong to a library, and people are members of it, so a household or open sign-ups can follow without a rebuild.
- **What it's built around.** Matching: knowing that the CD in your hand is the album you own on vinyl.

## Build order

Matching is written by hand, against tests. The rest is built with AI and reviewed.

### 1. Foundations
- [ ] Get a real MusicBrainz response. It has been overloaded on every attempt so far. Discogs is the likely backup.
- [ ] Add libraries and members. Every item belongs to a library.
- [ ] Require a medium, such as Paperback, CD or Vinyl. Ask with one tap when the catalog doesn't say.
- [ ] Save the catalog's ID for the work (Open Library) or release group (MusicBrainz), which links editions of the same thing.

### 2. Matching (by hand)
- [ ] `EditionMatcher`: pick the right edition from the candidates. The tests are in `test/models/edition_matcher_test.rb`.
- [ ] Ownership check: "this exact one", "you own it on CD", or "not on your shelf". Tests still to be written.
- [ ] Handle items with no work ID, such as ones added by hand.

### 3. Go live
- [ ] Login for the owner.
- [ ] A demo library that anyone can try and that resets itself.
- [ ] A "Want your own shelf?" email box, to gauge interest before opening sign-ups.
- [ ] Production database settings and backups.
- [ ] Host it at librarify.us. Render is the current pick.

This comes before the camera because phone browsers only allow camera access on secure sites.

### 4. Camera
- [ ] Rapid scanning: the camera stays open and each beep saves an item.
- [ ] Set the medium once for a whole batch.
- [ ] The "needs a look" pile.

### 5. Shop mode
- [ ] An answer within a couple of seconds, including with no signal.
- [ ] Mark a group as finished.

### 6. Movies
- [ ] Find a source that turns a movie's barcode into a title. TMDB can't be searched by barcode.

### 7. Shelf photos
- [ ] Read the spines in a photo and let the user confirm the list.
- [ ] Use a prepared photo in the demo, because each real one costs money.

## How we'll know the matching works

Scan about 100 real items, record the right answer for each, and run the matcher against that list. Publish the score and the misses.

## Later

- Invite people in small batches if there's interest. Decide how to pay for it before opening up widely. Free scanning with paid shelf photos is the starting idea, since photos are the main cost that grows with use.
- Household sharing: a second member in the same library.
