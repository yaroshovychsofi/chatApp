import Foundation

extension String {
    func asE164() -> String {
        let digits = self.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if digits.hasPrefix("380") {
            return "+\(digits)"
        } else if digits.hasPrefix("0") {
            return "+38\(digits)"
        }
        return "+\(digits)"
    }
}
