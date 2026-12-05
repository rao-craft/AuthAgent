//  WHAT: The web flow's files as written by hand, one template a file: each is a whole TypeScript or TSX file, its
//        blocks kept or dropped by the call's flags and its `{{w:…}}` values filled (`TemplateRender`, the same
//        renderer the SwiftUI templates use). The words, the look and the launch table are not templates: they are
//        written from the call (`WebWordsEmitter`, `WebLookEmitter`, `WebLaunchEmitter`).
//  PIN:  NO `{{` IN A TEMPLATE BUT A VALUE. JSX's double braces are never written here (a style is a class of the
//        module), so the renderer can never take a template's code for a value.

import Foundation

enum WebTemplate {}
