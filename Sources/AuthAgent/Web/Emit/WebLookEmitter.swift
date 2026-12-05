//  WHAT: `auth.module.css`: the module's own rules, then one block for each role the call mapped, so a mapped role
//        wins over the rule it replaces and a role left out keeps the site's own.

import Foundation

enum WebLookEmitter {
    static func emit(_ call: WebCall) -> String {
        let mapped = WebLookRoles.all.compactMap { role in call.look[role.name].map { (role, $0) } }
        guard !mapped.isEmpty else { return WebTemplate.authStyles }
        let blocks = mapped.map { role, value in "/* \(role.name), as the call mapped it. */\n" + role.css(value) }
        return WebTemplate.authStyles + "\n" + blocks.joined(separator: "\n\n") + "\n"
    }
}
