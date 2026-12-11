import Foundation

extension String {
    var number: Double? {
        Double(replacingOccurrences(of: ",", with: "."))
    }
}
