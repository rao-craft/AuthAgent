import Foundation

extension WebTemplate {
    /// The module's own rules; the roles a call maps follow them (`WebLookEmitter`).
    static let authStyles = #"""
/* The sign-in flow's look. Every colour and face is the site's own: its tokens where it has them (--ink, --ink-muted,
   --accent, --accent-text, --leaf), the page's colour and type around the flow otherwise. Muted words read the site's
   ink itself, never a share of the colour around them, which a site may already have softened. A role the call
   mapped is set after these rules, at the end of the file. */

.page {
  display: grid;
  place-items: center;
  min-height: 72vh;
  padding: clamp(6rem, 14vh, 9rem) 1.25rem 4rem;
}

.flow {
  box-sizing: border-box;
  width: min(100%, 27rem);
  padding: clamp(1.75rem, 5vw, 2.75rem) clamp(1.25rem, 5vw, 2.5rem);
  border: 1px solid color-mix(in srgb, currentColor 14%, transparent);
  border-radius: 18px;
  background: rgb(var(--leaf));
}

.flow *,
.flow *::before,
.flow *::after {
  box-sizing: border-box;
}

.form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  margin: 0;
}

.markImage {
  display: block;
  width: 3.25rem;
  height: 3.25rem;
  margin: 0 auto 0.25rem;
  object-fit: contain;
}

.markWords {
  margin: 0 auto;
  font-size: 0.95rem;
  letter-spacing: 0.04em;
}

.title {
  margin: 0;
  font-size: clamp(1.6rem, 4vw, 2rem);
  line-height: 1.15;
  text-align: center;
  text-wrap: balance;
}

.subtitle {
  margin: -0.5rem 0 0.5rem;
  text-align: center;
  text-wrap: pretty;
  color: rgb(var(--ink) / var(--ink-muted, 0.78));
}

.email {
  font-weight: 600;
  overflow-wrap: anywhere;
}

.field {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
}

.label {
  font-size: 0.85rem;
  letter-spacing: 0.02em;
  color: rgb(var(--ink) / var(--ink-muted, 0.78));
}

.input {
  width: 100%;
  padding: 0.55rem 0.1rem;
  border: 0;
  border-bottom: 1px solid color-mix(in srgb, currentColor 30%, transparent);
  border-radius: 0;
  background: transparent;
  color: inherit;
  font: inherit;
  font-size: 1.05rem;
  outline: none;
  transition: border-color 160ms ease, box-shadow 160ms ease;
}

.input:focus-visible {
  border-bottom-color: rgb(var(--accent));
  box-shadow: 0 1px 0 0 rgb(var(--accent));
}

.input.inputWrong {
  border-bottom-color: color-mix(in srgb, #c62828 80%, currentColor);
}

.hint {
  margin: -0.4rem 0 0;
  font-size: 0.85rem;
  color: rgb(var(--ink) / var(--ink-muted, 0.78));
}

.error {
  margin: 0;
  font-size: 0.92rem;
  color: color-mix(in srgb, #c62828 82%, currentColor);
}

.notice {
  margin: 0;
  font-size: 0.92rem;
}

.button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 0.6rem;
  width: 100%;
  min-height: 3rem;
  margin-top: 0.25rem;
  padding: 0 1.25rem;
  border: 1px solid currentColor;
  border-radius: 999px;
  background: transparent;
  color: inherit;
  font: inherit;
  font-weight: 600;
  letter-spacing: 0.02em;
  cursor: pointer;
  transition: background-color 160ms ease, opacity 160ms ease;
}

.button:hover:not(:disabled) {
  background: color-mix(in srgb, currentColor 7%, transparent);
}

.button:focus-visible {
  outline: 2px solid currentColor;
  outline-offset: 3px;
}

.button:disabled {
  cursor: progress;
  opacity: 0.6;
}

.spinner {
  width: 1rem;
  height: 1rem;
  border: 2px solid currentColor;
  border-right-color: transparent;
  border-radius: 50%;
  animation: authTurn 700ms linear infinite;
}

@keyframes authTurn {
  to {
    transform: rotate(360deg);
  }
}

.link,
.footerLink {
  padding: 0;
  border: 0;
  background: none;
  color: rgb(var(--accent-text, var(--accent)));
  font: inherit;
  font-size: 0.92rem;
  text-decoration: underline;
  text-decoration-thickness: 1px;
  text-underline-offset: 0.2em;
  cursor: pointer;
}

.link {
  align-self: flex-start;
}

.link:disabled {
  cursor: progress;
  opacity: 0.6;
}

.link:focus-visible,
.footerLink:focus-visible {
  outline: 2px solid currentColor;
  outline-offset: 2px;
  border-radius: 2px;
}

.links {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 0.75rem;
}

.footer {
  margin: 0.5rem 0 0;
  text-align: center;
  font-size: 0.92rem;
  color: rgb(var(--ink) / var(--ink-muted, 0.78));
}

.footerLink {
  font-weight: 600;
}

@media (prefers-reduced-motion: reduce) {
  .spinner {
    animation-duration: 2.4s;
  }

  .input,
  .button {
    transition: none;
  }
}
"""#
}
