# Librarify

Keep track of the books and music you own. Type a barcode, pick the matching edition, and it goes on your shelf.

## Run it

You need the Ruby version in `.ruby-version`.

```bash
bin/setup
```

That installs the gems, prepares the database and starts the app at http://localhost:3000. After the first time, `bin/dev` is enough.

Run the checks with `bin/ci`, or only the tests with `bin/rails test`.

## How a lookup works

1. `Barcode` checks the number and converts ISBN-10, ISBN-13, UPC and EAN to one 13-digit form.
2. `Catalog` asks Open Library about books and MusicBrainz about everything else. Each returns a list of `Catalog::Candidate`.
3. `EditionMatcher` ranks the candidates and says whether the first is safe to call the best match.
4. The chosen edition is saved as an `Item`.

`EditionMatcher` is still a placeholder. Its rules are written as tests in `test/models/edition_matcher_test.rb`, skipped until someone starts on it.

## Settings

| Variable | Purpose |
|---|---|
| `CATALOG_USER_AGENT` | How the app identifies itself to the catalogs. MusicBrainz asks for an app name and a contact, so set this before running it publicly. |

## Decisions

- **SQLite, not Postgres.** One user and a small amount of data. It's the Rails default and needs no server.
- **Always ask which edition.** One ISBN often has several records, with different years and covers. Until the matcher can tell when it's sure, the app doesn't guess.
- **Ask both Open Library endpoints.** They can return different records for the same ISBN.
- **Manual entry is always offered.** The catalogs have gaps and outages.
- **Books and music first.** TMDB, the obvious source for movies, can't be searched by barcode.
