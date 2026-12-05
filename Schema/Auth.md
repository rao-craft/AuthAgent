# craft-agent/1 · auth

Writes an app's sign-in flow as plain SwiftUI (Sign In, Sign Up, a one-time code sent by email, a reset-password sheet) in the app's own look and words, moving between its screens itself and calling the app's account service through closures; with target web, the same flow as React for a Next site, and with backend supabase its server half.

auth's copy of Craft's agent standard (`craft-agent/1`, Craft's `Schema/Agent.md`), written by
`craft agents schema auth` from its record. Everything above **Changes** is written again each time; Changes is
auth's own log.

| File | What it holds |
| --- | --- |
| [`auth.input.schema.json`](auth.input.schema.json) | What it takes, as JSON Schema |
| [`auth.answer.schema.json`](auth.answer.schema.json) | What it answers: `granite-answer/1` with its own kinds |

## What it takes

| Field | Required | What it is |
| --- | --- | --- |
| `into` | no | the folder for the flow, relative to the project; Components/Auth when left out |
| `mark` | no | the app's mark at the head of Sign In and Sign Up: the Swift that makes a view the app has (`BrandMark()`), or an SF Symbol's name (`seal.fill`); person.crop.circle when left out |
| `look` | no | one line a look role, `role = Swift` naming the app's own colour or font: `accent = Color.accent`, `title = Font.brandTitle`; a role left out reads the system's |
| `strings` | no | one line a word on the screens, `key = "words"`: `signIn.title = "Welcome back"`; a key left out says its English default |
| `tuning` | no | one line a timing, size or symbol, `key = value`: `swap = spring 0.38 0.88`, `mark.turn = 42`, `forgot.detents = medium large`; a key left out keeps its default |
| `launch` | no | one line a `-destination` the flow opens for, `name = state`: signIn, signUp, forgot (Sign In with the reset sheet up), or code with an email (`auth.code = code "name@example.com"`) |
| `prefix` | no | a prefix for the kit's types when the app already has names that clash: `Kit` writes KitAuthFlow |
| `imports` | no | modules the mark and the look's names live in, when the app's own target does not declare them |
| `target` | no | what the flow is written for: swiftui (left out) or web, React components for a Next site; on the web, into defaults to components/auth, mark is a picture's address or a few words, a look line maps a role to a CSS value, and tuning reads code.length and password.minimum |
| `backend` | no | for the web: supabase also writes the server half, server actions that call Supabase Auth from the site's own server and keep the session in an httpOnly cookie |
| `env` | no | for the web's server half: one line a name it reads from the server's environment, `url = AUTH_URL`, `key = AUTH_ANON_KEY`; SUPABASE_URL and SUPABASE_ANON_KEY when left out; never a value |

`directory` is filled by Craft with the project folder. The person's request and the host's model are offered
beside the call, never in it.

## Where it is available

Craft's model may call it on its own choice in: `craft`, `test` (`phases`). The person's `$auth`
runs it in a question whatever it lists. Each call is handed the phase it was made in (`host.phase`), and does
what matters there.

## What it makes

| Kind | What | Into | Never |
| --- | --- | --- | --- |
| `view` | the sign-in flow as reusable SwiftUI views: AuthFlow, the root a page shows with AuthFlow(signIn:signUp:verify:reset:), and the screens and parts it is built from (Sign In, Sign Up, the one-time code, the reset sheet, the underline field, the outlined button, the mark) | `Components/Auth/*` | a page, the app's navigation, a session or an account service |
| `support` | what the views read: AuthLook (each colour and font, the app's or the system's), AuthLaunch (the screen a -destination opens) and AuthStep; on the web, the words, the types, the `?step=` table, the submit hook and the CSS module | `Components/Auth/*`, `components/auth/*` | the app's design names themselves |
| `component` | on the web (target web): the sign-in flow as React components for a Next site: AuthFlow, the client component a page shows, and the steps and parts it is built from (Sign In, Sign Up, the emailed code, a reset, a new password, who is signed in) | `components/auth/*`, `src/components/auth/*` | a page, the site's navigation, or a key in any file a browser is handed |
| `action` | on the web with backend supabase: the server half, server actions that call Supabase Auth's REST routes with the address and key read from the server's environment by name | `components/auth/authActions.ts`, `src/components/auth/authActions.ts` | the value of the address or the key |

## What it answers

A `granite-answer/1` answer (Granite's `Schema/GraniteAgent.md` §4.2): `paths`, `made` against `expected` by kind and
name, `problems` for what it could only do in part, `payloads` for files that keep a standard of their own,
`interactions` for what it asks a client to do with its files (`preview`: Canvas, in Craft), and its own keys beside
them. Craft measures each call by what it made of what it expected.

## How it refuses

With an `AgentRefusal`: a kind and reasons, each with its fix. `input` and `call` are the call's to correct; `build`,
`device`, `reach`, `model` and `host` what stood in the way; `answer` and `parse` its own bug.

## Changes

Each change that makes this agent more precise, dated, with what measured it (`TESTING.md`). Newest first.

### 2026-12-06 · the web: a Next site's sign-in flow, its server half, and files that land as one

`"target": "web"` writes the flow as React components for a Next site, with a step the SwiftUI flow has no need of: a
new password, asked for after a reset code. `"backend": "supabase"` also writes its server half, reading the service's
address and key by the names `env` gives. Every TypeScript file is parsed by the project's own TypeScript before
anything lands, and a call's files land as one for both targets: a move that fails puts back every file already moved.
It says it is available in `craft` and `test`. The reference of every line, role and word moved to `Docs/Reference.md`.

Measured: 14 web tests with `WEB_MODULES`, among them every combination parsed by TypeScript 5.9.3; `WEB_BUILD=1`
built a site with the flow by Next 16.3.6 and served `/sign-in` (5.8 s); `AUTH_BUILD=1` unchanged (21 s).

### 2026-11-15 · the flow hides its host's bar; the code screen's two lines never truncate

The r6a floor showed AuthFlow as the body of a gate page inside a NavigationStack titled "Sign In". A large "Sign In"
title was drawn above the flow:
- on Sign In and Sign Up, everything from the mark to the button sat 53 pt lower;
- on the code screen, the block sat 64 pt lower, and the squeeze cut "We sent a 6-digit code to\nada@seer.social" to
  one truncated line.

The fixes:
- AuthFlow now hides its host's navigation bar (`.toolbar(.hidden, for: .navigationBar)` on iOS), so it draws as it
  does with no host. The original has no bar.
- The code screen's two lines are fixed to their height, so they never truncate.

Measured: the suite and the gated build. The next floor reading is the first visual measure.

### 2026-11-15 · first version: Seer's sign-in flow at design parity

The templates mirror the original's `Components/Auth` views subview by subview: the same composition, modifiers and
values.
- The headers are VStack(spacing: 8).
- The mark is sized, padded, shadowed, then turned.
- Fields are underlined, inset 42.
- The outlined button is inset 50, 52 tall with radius 4. Its label and border go faint at primary 0.3.
- The code screen and the reset sheet have their own heads.
- The sheet has a drag indicator, a serif principal title and a bronze xmark.

Every value the original draws is a look role or a tuning key. Its defaults are the original's, except:
- the type and the accent, which are system text styles and the app's accent;
- the mark's motion and shadow, which are off.

The Seer call sets the rest.

Measured:
- the suite;
- the gated build, for the Mac in Swift 6 and Swift 5 and for `generic/platform=iOS Simulator`;
- every `code` item of area `auth` in the measure's scorecard, plus B-design-2/3 and B-data-1/4;
- every quoted string of the four screens.

The visual loop has not been run yet.
