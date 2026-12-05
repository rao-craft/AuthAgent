# AuthAgent reference

Every line `auth` reads and every word and role it knows. `Schema/Auth.md` is the agent's copy of the standard;
this page is the detail behind its fields.

## Line syntax

Each line is one assignment: `key = value`. Blank lines are skipped. A key is matched in any case.

- **`look`**: `role = Swift`.
  - The value is the Swift of the app's own colour or font: `accent = Color.accent`, `title = Font.brandTitle`.
  - It may also be any SwiftUI expression: `titleColor = Color.primary.opacity(0.75)`, `field = Font.system(size: 16, design: .serif)`.
  - A colour role takes a colour, and a font role a font. Words in quotes and hex codes are refused.
- **`strings`**: `key = "words"`.
  - The words go in quotes, with `\"` and `\n` inside.
  - Words without quotes are read as they stand.
  - An empty string turns a key off where it has no default.
- **`tuning`**: `key = value`.
  - Numbers are points or seconds within each key's bounds.
  - Animations:
    - `spring <response> <damping>`;
    - `easeInOut <seconds>`, also `easeIn`, `easeOut` and `linear`;
    - `smooth`, `snappy`, `bouncy` or `none`;
    - or SwiftUI's own spelling, such as `.spring(response: 0.38, dampingFraction: 0.88)`.
  - Symbols are SF Symbol names.
  - Detents are `medium`, `large`, `fraction(0.6)` or `height(320)`, each once.
  - A shadow is `opacity radius x y` in the primary colour, or `none`.
  - `haptic` is `light`, `medium`, `heavy`, `soft`, `rigid` or `none`.
- **`launch`**: `destination = state`. The states are:
  - `signIn`;
  - `signUp`;
  - `forgot`, which is Sign In with the reset sheet up;
  - `code "name@example.com"`, the code screen for that email;
  - `code reset "name@example.com"`, its reset form;
  - `code` with no email, which opens the code screen for `pendingEmail`.
- **`mark`**: the app's view (`BrandMark()`, `Image("Logo").resizable()`) or an SF Symbol's name. When left out it is `person.crop.circle`.
- **`prefix`**: an UpperCamelCase prefix for the kit's types. It renames the kit's names only.
- **`imports`**: module names. They are imported where the app's names are: the mark's file and the look's file.

## Look roles

| Role | Kind | What it paints | When no line maps it |
| --- | --- | --- | --- |
| `background` | colour | Behind the flow, edge to edge; the reset sheet keeps the system's sheet background. | `Color(uiColor: .systemBackground)` (iOS), `Color(nsColor: .windowBackgroundColor)` (macOS) |
| `titleColor` | colour | Sign In's and Sign Up's titles, and the reset sheet's title in its bar. | `Color.primary` |
| `subtitleColor` | colour | The line under Sign In's and Sign Up's titles. | `Color.secondary` |
| `foreground` | colour | The code screen's title. | `Color.primary` |
| `secondaryForeground` | colour | The footer's question, the glyphs, where the code went and the reset sheet's instruction. | `Color.secondary` |
| `tertiaryForeground` | colour | The caption under the code field. | `Color(uiColor: .tertiaryLabel)` (iOS), `Color(nsColor: .tertiaryLabelColor)` (macOS) |
| `accent` | colour | "Forgot password?", the footer's link and the reset sheet's close button. | `Color.accentColor` |
| `danger` | colour | What went wrong, and the mismatch hint. | `Color.red.opacity(0.85)` |
| `line` | colour | The line under a field. | `Color.primary.opacity(0.2)` |
| `lineError` | colour | The line under a field that is wrong: a confirmation that does not match. | `Color.red.opacity(0.4)` |
| `control` | colour | The outlined button's label and border while it can act. | `Color.primary` |
| `controlFaint` | colour | The outlined button's label and border while it cannot act or is busy. | `Color.primary.opacity(0.3)` |
| `spinner` | colour | The spinner that stands in for the button's label while busy. | `Color.primary` |
| `codeFill` | colour | The rounded fill behind the code field. | `Color.secondary.opacity(0.08)` |
| `title` | font | Sign In's and Sign Up's titles. | `.title2` |
| `subtitle` | font | The line under Sign In's and Sign Up's titles; `.italic()` on the font slants it. | `.subheadline` |
| `field` | font | What is typed into a field, and its placeholder. | `.body` |
| `link` | font | "Forgot password?" and "Use a different email". | `.footnote.weight(.medium)` |
| `message` | font | What went wrong on Sign In, Sign Up and the code screen, and the mismatch hint. | `.footnote` |
| `button` | font | The outlined button's label. | `.headline` |
| `footer` | font | The footer's question: "Don't have an account?". | `.subheadline` |
| `footerLink` | font | The footer's link: "Create one", "Sign in". | `.subheadline.weight(.semibold)` |
| `glyph` | font | The symbol at the head of the code screen and the reset sheet. | `.system(size: 44, weight: .light)` |
| `codeTitle` | font | The code screen's title. | `.system(size: 28, weight: .semibold)` |
| `codeBody` | font | Where the code went, under the code screen's title. | `.system(size: 15, weight: .regular)` |
| `codeField` | font | The digits of the code as they are typed, and its placeholder. | `.system(size: 32, weight: .semibold, design: .monospaced)` |
| `caption` | font | The caption under the code field. | `.system(size: 12)` |
| `sheetTitle` | font | The reset sheet's title, centred in its bar. | `.headline` |
| `instruction` | font | The reset sheet's instruction. | `.body` |
| `sheetMessage` | font | What went wrong in the reset sheet. | `.footnote` |

## Strings

| Key | Default | Where it shows |
| --- | --- | --- |
| `email` | “Email” | The email field's placeholder, on every screen that asks for it. |
| `signIn.title` | “Welcome back” | Sign In's title, under the mark. |
| `signIn.subtitle` | “Sign in to continue” | The line under Sign In's title. |
| `signIn.password` | “Password” | Sign In's password field. |
| `signIn.forgot` | “Forgot password?” | The link under the fields that opens the reset sheet. |
| `signIn.button` | “Sign In” | Sign In's button. |
| `signIn.footer` | “Don't have an account?” | The footer's question on Sign In. |
| `signIn.footerLink` | “Create one” | The footer's link to Sign Up. |
| `signIn.refused` | (none) | Put before the reason a sign-in was refused: `Unauthorized: ` reads "Unauthorized: Invalid login credentials"; never written twice. |
| `signIn.invalid` | (none) | With words here, a malformed email or a password shorter than `password.minimum` is refused on the screen with them, after `signIn.refused`, and `signIn` is not asked. |
| `signUp.title` | “Create account” | Sign Up's title, under the mark. |
| `signUp.subtitle` | “It only takes a minute” | The line under Sign Up's title. |
| `signUp.password` | “Password” | Sign Up's password field. |
| `signUp.confirm` | “Confirm password” | Sign Up's field that repeats the password. |
| `signUp.mismatch` | “Passwords do not match” | Under the fields while the confirmation differs. |
| `signUp.button` | “Create Account” | Sign Up's button. |
| `signUp.footer` | “Already have an account?” | The footer's question on Sign Up. |
| `signUp.footerLink` | “Sign in” | The footer's link back to Sign In. |
| `code.title` | “Verify your email” | The code screen's title after Sign Up. |
| `code.resetTitle` | “Check your email” | The code screen's title after a reset was asked for. |
| `code.sent` | “We sent a code to” | Where the code went; the email follows on the next line. |
| `code.placeholder` | “Code” | The code field's placeholder. |
| `code.hint` | “Didn't receive it? Check your spam folder.” | The caption under the code field. |
| `code.button` | “Verify” | The code screen's button after Sign Up. |
| `code.resetButton` | “Verify & Reset” | The code screen's button after a reset was asked for. |
| `code.back` | “Use a different email” | The link back to the screen the code came from. |
| `code.resend` | “Resend code” | The link that sends the code again, drawn when the flow has `resend`. |
| `forgot.title` | “Reset Password” | The reset sheet's title, in its bar. |
| `forgot.instruction` | “Enter your email and we'll send you a reset code.” | The reset sheet's instruction. |
| `forgot.button` | “Send Reset Code” | The reset sheet's button. |
| `forgot.sent` | “Check your email for a reset link.” | Said in the sheet once the reset is sent, when the flow has no code screen to go to. |
| `forgot.close` | “Close” | What VoiceOver says for the sheet's close button. |

## Tuning

| Key | Default | What it sets |
| --- | --- | --- |
| `swap` | `spring 0.38 0.88` | How one screen gives way to the next: the new one slides in from the trailing edge, Sign In from the leading edge. |
| `press` | `easeInOut 0.15` | How the button eases between enabled, disabled and busy. |
| `haptic` | `light` | The tap felt on the button and on the footer's link. |
| `mark.size` | `100` | The mark's width and height. |
| `mark.turn` | `0` | Seconds the mark takes to turn once, linear and never reversing; 0 keeps it still. |
| `mark.shadow` | `none` | The mark's shadow in the primary colour: `opacity radius x y`, like `0.3 3 1 1`. |
| `mark.padding` | `24` | Space above and below the mark, inside the head. |
| `mark.below` | `8` | More space under the mark, before the title. |
| `header.spacing` | `8` | Space between the parts of every head: the mark or glyph, the title and the line under it. |
| `header.below` | `42` | Space from Sign In's and Sign Up's head to the first field. |
| `fields.gap` | `12` | Space between fields. |
| `fields.inset` | `42` | The inset from each side of the fields, the link and the messages, and of the reset sheet's head and field. |
| `field.horizontal` | `16` | A field's padding at each side. |
| `field.vertical` | `12` | A field's padding above and below. |
| `field.line` | `1` | The thickness of the line under a field. |
| `field.lineInset` | `8` | The line's inset from each side of its field. |
| `link.above` | `8` | Space from the last field to "Forgot password?". |
| `message.above` | `12` | Space above what went wrong. |
| `hint.above` | `6` | Space from the confirmation to the mismatch hint. |
| `button.above` | `28` | Space above the button, on every screen. |
| `button.inset` | `50` | The button's inset from each side on Sign In, Sign Up and the reset sheet. |
| `button.height` | `52` | The button's height. |
| `button.radius` | `4` | The corner radius of the button's border. |
| `button.border` | `1` | The width of the button's border. |
| `button.spinner` | `0.85` | The scale of the spinner that stands in for the label while busy. |
| `footer.gap` | `4` | Space between the footer's question and its link. |
| `footer.below` | `32` | Space under the footer. |
| `password.minimum` | `6` | The fewest characters Sign Up takes for a password. |
| `code.length` | `6` | How many digits the code has; the last one sends it. |
| `code.tracking` | `12` | Space between the code's digits. |
| `code.glyph` | `envelope.badge` | The symbol at the head of the code screen. |
| `code.glyphBelow` | `12` | More space under the code screen's glyph, before its title. |
| `code.lineSpacing` | `3` | Space between the lines of where the code went. |
| `code.headerBelow` | `40` | Space from the code screen's head to the code field. |
| `code.inset` | `24` | The inset from each side of the code screen's head, field, message and button. |
| `code.fieldPadding` | `16` | The code field's padding above and below. |
| `code.fieldRadius` | `12` | The corner radius of the code field's fill. |
| `code.gap` | `16` | Space from the code field to its caption. |
| `code.backAbove` | `16` | Space above "Use a different email". |
| `forgot.glyph` | `lock.rotation` | The symbol at the head of the reset sheet. |
| `forgot.glyphBelow` | `8` | More space under the reset sheet's glyph, before its instruction. |
| `forgot.lineSpacing` | `3` | Space between the lines of the instruction. |
| `forgot.headerBelow` | `40` | Space from the reset sheet's head to its field. |
| `forgot.closeGlyph` | `xmark` | The symbol of the sheet's close button. |
| `forgot.detents` | `medium large` | The heights the reset sheet rests at. |

## The web

`"target": "web"` writes the flow for a Next site (the App Router). The lines above keep their form; what they may say
on the web is below. A field that is the SwiftUI flow's alone (`imports`, a SwiftUI tuning key, a SwiftUI look role)
is refused with what the web takes instead.

### What it writes

Into `into` (`components/auth`, or `src/components/auth` when the site keeps its app in `src/app`):

| File | Kind | What it is |
|---|---|---|
| `AuthFlow.tsx` | component | the client component a page shows; holds the step and moves between the others |
| `AuthSignIn.tsx` | component | Sign In: an email and a password |
| `AuthSignUp.tsx` | component | Sign Up: an email and a password typed twice |
| `AuthCode.tsx` | component | the emailed code, sent by itself once its last digit is in; a refused code is cleared |
| `AuthForgot.tsx` | component | a reset: the email alone |
| `AuthNewPassword.tsx` | component | after a reset code: the new password, typed twice |
| `AuthDone.tsx` | component | who is signed in, and a way out with `signOut` |
| `AuthField.tsx`, `AuthButton.tsx`, `AuthNote.tsx`, `AuthMark.tsx` | component | the labelled field, the outlined button, the line under the fields, the mark |
| `useAuthSubmit.ts` | support | one submission at a time: pending, and what went wrong |
| `authTypes.ts` | support | `AuthStep`, `CodeKind`, `AuthOutcome`, `AuthHandlers` |
| `authWords.ts` | support | every word, and the code's length and a password's minimum |
| `authLaunch.ts` | support | the step `?step=` opens |
| `auth.module.css` | support | the look: the module's own rules, then each role a call mapped |
| `authActions.ts` | action | with `backend = supabase` only: the server half |

`AuthFlow` takes `who`, `pendingEmail`, `start` and the handlers `signIn(email, password)`, `signUp(email, password)`,
`verify(email, code, kind)`, `resend(email, kind)`, `reset(email)`, `setPassword(password)` and `signOut()`. Each answers
`{error?, notice?, step?, who?}` and never throws; one left out hides the control that would call it.

### The server half

`backend = supabase` writes `authActions.ts` (`'use server'`): `signIn`, `signUp`, `verify`, `resend`, `reset`,
`setPassword`, `signOut` and `currentUser`, calling Supabase Auth's REST routes (`token?grant_type=password`, `signup`,
`verify`, `resend`, `recover`, `user`, `logout`) with the key as each call's `apikey` header. The session is kept in two
httpOnly cookies, secure behind https. What the service refuses is said in the flow's own words (the `error.*` keys).

`env` lines name the two variables it reads, never their values:

| Key | Default | What it names |
|---|---|---|
| `url` | `SUPABASE_URL` | the service's address |
| `key` | `SUPABASE_ANON_KEY` | the key each call sends |

### Look roles on the web

A web `look` line is `role = CSS value`. A value is one CSS value: no `;`, braces, angle brackets, backslashes,
comments or line breaks. A role left out keeps what the site already says.

| Role | What it paints | Left out |
|---|---|---|
| `paper` | behind the flow's card | the site's `--leaf`, else the page itself |
| `ink` | the flow's text: titles, fields and buttons | the page's own colour |
| `muted` | subtitles, field labels, the code's caption, the footer's question | the site's `--ink` at its `--ink-muted` (0.78), else the page's own colour |
| `accent` | the links and a focused field's line | the site's `--accent-text` or `--accent`, else the ink |
| `danger` | what went wrong, and a wrong field's line | a red mixed with the ink |
| `line` | a field's line and the card's edge | the ink at 30% and 14% |
| `control` | the button's label and outline | the ink |
| `titleFace` | the titles' face | the site's own heading face |
| `bodyFace` | everything else's face | the page's own |

### Words only the web shows

Beside every key above:

| Key | Default |
|---|---|
| `newPassword.title` | Choose a new password |
| `newPassword.subtitle` | You'll use it the next time you sign in |
| `newPassword.password` | New password |
| `newPassword.confirm` | Confirm new password |
| `newPassword.button` | Set Password |
| `done.title` | You're signed in |
| `done.who` | Signed in as |
| `done.passwordSet` | Your new password is set. |
| `done.signOut` | Sign out |
| `forgot.back` | Back to sign in |
| `code.resent` | We sent a new code. |
| `error.credentials` | That email and password did not match. |
| `error.taken` | An account already uses that email. Sign in instead. |
| `error.code` | That code is wrong or has expired. Check it, or send a new one. |
| `error.weak` | Choose a longer password. |
| `error.unconfirmed` | Confirm your email first: enter the code we sent you. |
| `error.rate` | Too many tries. Wait a minute, then try again. |
| `error.reach` | Sign-in isn't answering right now. Try again in a moment. |
| `error.session` | Your reset has expired. Ask for a new code. |

### Tuning, mark and launch on the web

- **`tuning`** reads `code.length` (4–10, 6) and `password.minimum` (1–128, 6).
- **`mark`** is a picture's address from the site's root (`/mark.svg`), or a few words; none when left out.
- **`launch`** lines name a `?step=` the flow opens for: `join = signUp` opens Sign Up for `/sign-in?step=join`, beside
  the steps' own names (signIn, signUp, forgot).

### Checked, then landed as one

Every TypeScript file is parsed by the project's own TypeScript (in `node_modules` at the site or a folder above it,
else beside the `tsc` on the PATH) before anything lands. TSX that does not parse is refused as `parse`, naming each
file as the project knows it. With no Node or no TypeScript the refusal is `device`, with the line that installs it.
