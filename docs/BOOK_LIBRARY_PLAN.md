# Plan: add and save books to the library, add and edit the book in progress

Goal: the core feature of the app on iOS, matching the Android app
([YroslavNykolyshyn/Liasse-App](https://github.com/YroslavNykolyshyn/Liasse-App)), built from native iOS components
(see "Native components first" in [CODE_STYLE.md](../CODE_STYLE.md)).

Scope:

1. **Library**: list books, search, add a book, view and edit a book, favorite, delete.
2. **Book in progress**: add one, edit it, show it on Home with its page progress.

Out of scope (separate plans): ISBN scanning, finishing a book, reading sessions, stats, cloud sync, the game.

## 1. How Android does it

### Data

`BookData` (`data:model`), stored as `BookEntity` (`data:database`, table `book`):

| Field | Type | Notes |
|---|---|---|
| `id` | String | UUID, created on the client |
| `title`, `author` | String | required |
| `genre` | `BookGenre?` | `id`, `name`, `isCustom`. 10 built-in genres plus user-defined ones |
| `status` | `ReadingStatus` | `to_read`, `reading`, `already_read`, `none` |
| `rating` | Float? | 0–5 |
| `startedDate`, `finishedDate` | Long? | epoch milliseconds |
| `summary`, `note` | String? | |
| `coverPath` | String? | device file path of the saved cover |
| `isFavorite` | Boolean | |
| `totalPages`, `currentPage` | Long? | |
| `updatedAt`, `deletedAt`, `dirty` | | change tracking for sync (deletes are tombstones) |

Repository (`IBookRepository`): `observeBooks(status)`, `observeBooksCount(status)`, `getBookById`, `saveBook(book, coverUri)`
(insert or update, copies the picked cover into app storage, deletes the old one), `deleteBookById`, `toggleFavorite`,
`genres`, `addCustomGenre`, `deleteGenreById`, `seedPredefinedGenres`.

### Validation (`BookValidator`)

| Field | Rule |
|---|---|
| Title | required, 2–120 characters (trimmed minimum, raw maximum) |
| Author | required, 2–100 characters |
| Total pages | whole number, 1–100 000 |

Errors show under the field. A field is re-validated on every change after the first failed save.

### Add a book to the library (`ui:library/add`)

- Fields: cover, title, author, genre, status (default *already read*), rating, started date, finished date, total pages,
  summary, note.
- Genre: bottom sheet with built-in and custom genres. The user can add a custom genre (it becomes the selection)
  and delete a custom genre (clears it from the form if selected).
- Shows "Your read shelf has N books. Make it N+1." under the save button.
- Save: ignored while already saving. If validation fails, shows errors and stays. On success, goes back.

### View and edit a library book (`ui:library/edit`)

- Opens in view mode; an edit button switches to edit mode (same fields, plus the favorite flag is kept).
- Save with no changes just goes back. Otherwise validates and saves under the same `id`.
- Library list (`ui:library/list`): search over title, author, summary and note; favorite toggle; delete; tap opens the book.

### Book in progress (`ui:home/book_in_progress`)

- One screen for add and edit (`bookId == null` means add).
- Fields: cover, title, author, current page, total pages, genre. No status or dates are edited.
- Add: creates a book with status *reading*, `startedDate = now`, `currentPage` as typed (default 0).
- Edit: loads the book and copies only the edited fields over it, so rating, notes and favorite are kept.
  `currentPage` is clamped to `totalPages`.
- Home shows **one** book in progress. The "add" card appears only when there is none. The in-progress card has a page
  stepper (current page / total pages) and an edit button.

### Android quirks not to copy

- Edit library book compares `totalPages` (a string) with the original's `Long?`, so "has changes" is almost always true,
  and it parses `totalPages.toLong()` without a null check, which crashes on blank input.
- The in-progress action named `OnPageChanged` actually updates the **total** pages.
- Two DAOs can delete genres.

## 2. iOS design

| Android | iOS |
|---|---|
| Room | **SwiftData** (`@Model`, iOS 17+). Keep `updatedAt`, `deletedAt`, `dirty` now so sync can be added without a migration |
| Hilt | No DI library. The app builds the repositories once and passes them through the SwiftUI environment (`@Environment`) |
| `ViewModel` + `StateFlow` | `@MainActor @Observable` view model per screen (MVVM, as in CODE_STYLE.md) |
| `INavigation` back stack | `NavigationStack` per tab with typed routes (`.navigationDestination(for:)`) |
| `BookCoverStorage` (`filesDir/covers`) | JPEG files in Application Support `covers/`, path stored relative to that folder so it survives app updates |
| Coil image loading | `UIImage(contentsOfFile:)` loaded off the main thread, or `AsyncImage` for remote covers later |
| Epoch milliseconds | `Date` in the model, converted to milliseconds only at the sync boundary |

### Module layout

| Module | Adds |
|---|---|
| `Database` | SwiftData models `BookEntity`, `BookGenreEntity`; `ModelContainer` factory; mappers to domain types stay in `Model` |
| `Model` | `BookData`, `BookGenre`, `BookGenres`, `ReadingStatus`; `BookRepository` protocol and its SwiftData implementation; `BookCoverStorage`; `BookValidator` |
| `UICore` | Shared form pieces built on native controls, `CoverImage`, the repository environment key |
| `UILibrary` | `LibraryView` + `LibraryViewModel`, `AddBookView`, `BookDetailView` (view and edit), shared `BookForm` |
| `UIHome` | `HomeView` + `HomeViewModel`, `BookInProgressCard`, `BookInProgressFormView` (add and edit) |
| App | Builds the `ModelContainer` and repositories, injects them, owns the tab routes |

Dependencies stay as in `CLAUDE.md`: feature modules depend on `UICore`, `Model`, `SharedApp` and never on each other. Both
`UILibrary` and `UIHome` need the genre picker and the cover picker, so those live in `UICore`.

### Native components

| Need | Component |
|---|---|
| Add and edit forms | `Form` with `Section`s |
| Title, author, summary, note | `TextField`, `TextField(axis: .vertical)` / `TextEditor` |
| Total pages, current page | `TextField` with `.keyboardType(.numberPad)`; current page also `Stepper` |
| Status | `Picker` (`.menu`) |
| Dates | `DatePicker` |
| Genre | `Picker` of genres, plus "Add custom genre…" through an `.alert` with a `TextField`; delete custom genre with `.swipeActions` in the list or a `Menu` |
| Cover | `PhotosPicker` (no photo-library permission needed) |
| Library list | `List`, `.searchable`, `.swipeActions` (delete, favorite) |
| Delete confirmation | `.confirmationDialog` |
| Save / cancel | `.toolbar` buttons |
| Save in progress | `ProgressView` |

**Needs your decision:** SwiftUI has no native star rating. Options: (a) a small custom `RatingView` of five SF Symbol stars,
(b) a `Picker` of 0–5. Per the rule, a custom component needs your approval, so the plan uses (b) until you choose.

## 3. Work breakdown

Each step is its own `feature/*` branch from `develop` and its own PR, in this order. Every step ends with a short manual
check on a Mac, since this environment can't compile Swift.

### Step 1: Domain and storage
- `ReadingStatus`, `BookGenre`, `BookGenres` (same ids and order as Android), `BookData`.
- SwiftData `BookEntity` and `BookGenreEntity` with the change-tracking fields.
- `BookRepository` protocol and SwiftData implementation: `observeBooks`, `book(id:)`, `save`, `delete` (tombstone),
  `toggleFavorite`, `genres`, `addCustomGenre`, `deleteGenre`, `seedPredefinedGenres`.
- `BookCoverStorage`: save picked image data as JPEG, delete, only inside the covers folder.
- Seed the built-in genres on first launch.
- Unit tests (Swift Testing) for the repository on an in-memory container and for cover storage path safety.

### Step 2: Validation and shared form pieces
- `BookValidator` with the same rules and error cases as Android, plus the unit tests ported from its rules.
- `UICore`: `CoverImage` view, `GenrePickerSection` (picker, add custom, delete custom), `CoverPickerRow` (`PhotosPicker`),
  environment key for the repository.
- Localized validation messages (English first; strings in a String Catalog).

### Step 3: Library list
- `LibraryViewModel` and `LibraryView`: list of books with cover, title, author, genre, rating and favorite mark.
- `.searchable` filtering title, author, summary, note (case-insensitive), as Android does.
- Swipe to delete with confirmation, swipe or button to toggle favorite.
- Empty state with `ContentUnavailableView`.
- Replaces the placeholder `LibraryView` from the tab bar.

### Step 4: Add a book to the library
- `AddBookView` and `AddBookViewModel`: all fields from section 1, status default *already read*.
- Inline validation errors, save disabled while saving, dismiss on success.
- "Your read shelf has N books. Make it N+1." footer.
- Opened from a `+` toolbar button on the library.

### Step 5: View and edit a library book
- `BookDetailView`: read-only layout first; an Edit button turns the same form editable.
- Save with no changes dismisses without writing (a correct comparison, unlike Android).
- Keeps `id`, favorite flag and status; replaces the cover file and deletes the old one only after the save succeeds.
- Delete from the detail screen.

### Step 6: Book in progress, add and edit
- `BookInProgressFormView` and view model, one screen for add and edit.
- Add creates status *reading*, `startedDate = now`. Edit copies only the edited fields and clamps `currentPage` to `totalPages`.
- `HomeView` shows the in-progress card (cover, title, author, progress bar, page stepper, edit button) or the "add" card when
  there is none. The page stepper writes `currentPage` clamped to `0...totalPages`.
- Replaces the placeholder `HomeView`.

### Step 7: Polish
- Accessibility labels, Dynamic Type check, dark mode check with `AppColors`.
- Log with `AppLogger`: flow start and end, ids and counts only, never titles or authors.
- Update `CLAUDE.md` and the module table.

## 4. Decisions needed

1. **SwiftData** for storage (recommended; native, iOS 17 matches our minimum). Alternative: Core Data.
2. **Rating control**: native `Picker` (0–5) or a custom star view.
3. **Single book in progress**: keep Android's rule (one at a time, the "add" card hides when there is one)?
4. **Genres**: keep Android's 10 built-in genres and their order?
5. **Change tracking fields** (`updatedAt`, `deletedAt`, `dirty`) in the first schema so sync needs no migration later: yes?

## 5. Risks

- Nothing here can be compiled in this environment, so each PR is checked on a Mac before merge.
- SwiftData schema changes after release need migrations; the first schema should be settled in Step 1.
- Tab bar and `RootView` are in [PR #5](https://github.com/YroslavNykolyshyn/Liasse-App-IOS/pull/5), the native-components rule is in
  [PR #6](https://github.com/YroslavNykolyshyn/Liasse-App-IOS/pull/6). Steps 3 and 6 replace the placeholder screens from PR #5, so
  merge it first.
