import Foundation

extension String {
    var number: Double? {
        Double(replacingOccurrences(of: ",", with: "."))
    }
    
    var firstCapitalized: String {
        prefix(1).uppercased() + dropFirst()
    }
}
