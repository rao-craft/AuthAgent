//  WHAT: The words only a web flow shows, beside every word the SwiftUI flow has (`StringKeys`): the new password
//        asked for after a reset code, the last screen, the reset screen's way back, and what the server half says
//        when the service refuses. A `strings` line on a web call may set any of them.
//  PIN:  WORDS A READER CAN ACT ON. Each refusal says what to do next, never a code or the service's name.

import Foundation

enum WebStringKeys {
    static let extra: [StringKey] = [
        .init("newPassword.title", "Choose a new password", "The step after a reset code: its title."),
        .init("newPassword.subtitle", "You'll use it the next time you sign in", "The line under the new password's title."),
        .init("newPassword.password", "New password", "The new password's field."),
        .init("newPassword.confirm", "Confirm new password", "The field that repeats the new password."),
        .init("newPassword.button", "Set Password", "The new password's button."),
        .init("done.title", "You're signed in", "The last step's title."),
        .init("done.who", "Signed in as", "Before the email of the reader signed in."),
        .init("done.passwordSet", "Your new password is set.", "Said on the last step after a reset."),
        .init("done.signOut", "Sign out", "The last step's button, drawn when the flow has signOut."),
        .init("forgot.back", "Back to sign in", "The reset step's way back to Sign In."),
        .init("code.resent", "We sent a new code.", "Said once a code is sent again."),
        .init("error.credentials", "That email and password did not match.", "A sign-in the service refused."),
        .init("error.taken", "An account already uses that email. Sign in instead.", "A new account for an email that has one."),
        .init("error.code", "That code is wrong or has expired. Check it, or send a new one.", "A code the service refused."),
        .init("error.weak", "Choose a longer password.", "A password the service found too weak, when it gives no reason of its own."),
        .init("error.unconfirmed", "Confirm your email first: enter the code we sent you.", "A sign-in for an account whose code was never taken."),
        .init("error.rate", "Too many tries. Wait a minute, then try again.", "The service asking the site to slow down."),
        .init("error.reach", "Sign-in isn't answering right now. Try again in a moment.", "The service out of reach, or its address and key not set."),
        .init("error.session", "Your reset has expired. Ask for a new code.", "A new password with no reset behind it."),
    ]

    /// Every key a web call may set: the SwiftUI flow's and the web's own.
    static let all: [StringKey] = StringKeys.all + extra
}
