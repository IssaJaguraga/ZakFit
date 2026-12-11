import Foundation

extension String {
    // Permet de taper 75,5 avec une virgule
    var number: Double? {
        Double(replacingOccurrences(of: ",", with: "."))
    }
    
    var firstCapitalized: String {
        prefix(1).uppercased() + dropFirst()
    }
}
