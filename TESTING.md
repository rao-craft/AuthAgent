# Testing AuthAgent

`auth` is tested by its own suite, by a gated build of real output, and by a check against the measure's Seer
scorecard.

## The suite

```
swift test                                        # the record, the schema, the lines, the files, a call through the roster
AUTH_BUILD=1 swift test --filter AuthBuildTests   # the output built for real (gated, minutes)
WEB_MODULES=/abs/node_modules swift test --filter WebEmitTests
                                                  # the web flow, with its TypeScript checks and a landing (seconds)
WEB_BUILD=1 WEB_MODULES=/abs/node_modules swift test --filter WebBuildTests
                                                  # a Next site with the flow in it, built and served (gated, seconds)
```

`WEB_MODULES` names a `node_modules` holding next 16.3.6, react 19.2.8, typescript 5.9.3 and their types; without it
the tests that need TypeScript or Next are skipped and say so. Node must be on the PATH. Nothing is installed.

- **`AuthAgentTests`** covers the call as a host makes it (`Docs/Reference.md` holds every line, role and word it reads):
  - the record and the schema;
  - the guide, which names every role, key and state;
  - a call through Granite's roster that writes and names every file;
  - a refused call, which says every reason at once and writes nothing;
  - the same call again, which writes the same bytes.
- **`LineTests`** reads every form a `look`, `strings`, `tuning`, `launch`, `mark`, `prefix` or `imports` line takes, and
  every way each is refused.
- **`TemplateTests`** checks the output is app Swift and nothing else:
  - every combination of the call's flags renders whole, and the toolchain parses the extremes;
  - nothing imports Granite;
  - nothing holds stored state;
  - iOS-only API stays inside `#if os(iOS)`;
  - every view has a preview;
  - the close button is labelled.
- **`AuthEmitTests`** checks what each call writes:
  - the Seer call draws each screen as the original composes it, with the subview tree in order and its values;
  - the least call draws the system's look;
  - a prefix renames only the kit's types, and imports land where the app's names are.
- **`SeerConformanceTests`** runs the scorecard's `code` items and the original's quoted strings (see below).
- **`AuthBuildTests`** is gated by `AUTH_BUILD=1`. It writes one package from four calls, beside stand-ins for the rest
  of each app:
  - Seer in Swift 6;
  - Seer in Swift 5, as the generated apps are;
  - the least call;
  - another app with a prefix and a design module.

  It then:
  - builds the package for the Mac, with no warning in any of its files;
  - runs a `Check` that opens every launch destination and draws each screen;
  - builds it for `generic/platform=iOS Simulator`.

  No simulator is booted.

- **`WebEmitTests`** checks the web flow as a call makes it:
  - the whole flow is sixteen files, and the server half a seventeenth only on `backend = supabase`;
  - each step is drawn only with its own handler, the code sends itself, errors alert and notices are polite, and a
    sending field is read-only, never disabled;
  - words are JSON strings in their own file, so no word can end its literal;
  - the server half reads the names it was given (SUPABASE_URL and SUPABASE_ANON_KEY by default), keeps the session
    httpOnly, and no other file reads the environment;
  - a face left out is never declared, so the site's own rules reach the flow, and a mapped role is set after the
    module's own rules;
  - every problem with a web call is said at once, the SwiftUI flow refuses the web's fields, and an unknown target is
    refused;
  - the prefix renames the components and their files only; the mark is a picture, words or nothing;
  - the page's imports are written from where the page goes, under `src/` when the site keeps its app there;
  - a landing that fails half way puts every file back.

  With `WEB_MODULES`: every combination of mark, sign-in check, server half and prefix parses with TypeScript; TSX
  that does not parse stops the call, named as the project knows it, and nothing lands; a call through the roster lands
  seventeen files and, made again, changes none.
- **`WebBuildTests`** is gated by `WEB_BUILD=1`. It writes a small Next site, the flow and its server half through the
  roster, and the answer's page; lays the packages in by clone; and checks that `next build` passes (it type-checks
  every file), that `next start` serves `/sign-in` with the call's words and the controls its handlers draw, and that
  no script the browser is handed names the key's variable or its value.

### Runs, 2026-12-06

| Run | Result |
|---|---|
| `swift test` | 45 tests, 0 failures; five skipped without their gates (the two builds, and three that need TypeScript) |
| `WEB_MODULES=… swift test --filter WebEmitTests` | 14 tests passed in 4.5 s |
| `WEB_BUILD=1 WEB_MODULES=… swift test --filter WebBuildTests` | passed in 5.8 s: built by Next 16.3.6, `/sign-in` served |
| The installed runner, called over the wire in a house-style Next site with `backend = supabase`, its page written from the answer | driven in headless Chrome against a stand-in Supabase Auth service: a wrong password said under the fields and the right one signed in; a new account confirmed by its emailed code; a reset by code and a new password, which then signed in; no key in any script the browser is handed; nothing overflowing at 390 or 1440 px. The first drive found muted words at 4.09:1 on a site whose body ink is already softened (fixed: they read the site's ink at its `--ink-muted`), and an import path that climbed to the root under `/private/tmp` (fixed: only `..` is resolved); the second passed every rule |

## Conformance on Seer

The Seer call (`Schema/examples/seer.json`) is the call the one-shot prompt copies. Its output is checked against
`task/seer/scorecard.json` of the measure:
- every `code` item of area `auth`: B-auth-3, 4, 5, 8, 9, 13, 14, 15, 18 and 19;
- the design and data items the flow carries: B-design-2, B-design-3, B-data-1 and B-data-4;
- every `text` item's words, and every string in quotes on the original's Sign In, Sign Up, code and reset screens.

The scorecard's patterns are copied into `SeerConformanceTests`, so the suite needs nothing outside this repository.

### Design parity

The templates mirror the original's `Components/Auth` views subview by subview: the same composition, modifiers and
values. `AuthEmitTests.tree` pins each file's parts in the original's order.

These parts differ from the original, by design:
- **The flow paints one system ground behind its screens.** The original's screens draw on the window's.
- **The flow hides its host's navigation bar** with `.toolbar(.hidden, for: .navigationBar)` on iOS. Shown in a page
  inside a NavigationStack with a title, it draws as the original does, with no bar.
- **The code screen keeps both lines of where the code went** with `.fixedSize(horizontal: false, vertical: true)`.
  A screen squeezed by the keyboard shortens its spacers, never the address.
- **The spinner uses `.tint(_:)`**, not the deprecated `CircularProgressViewStyle(tint:)`. The colour comes from the
  `spinner` role, which the Seer call sets to the original's white.
- **The button's label has `.contentShape(Rectangle())`**, so its whole face takes a tap.

The rest of the visual check is the measure's loop: the floor app is shot in light and dark and compared with the
reference shots.
