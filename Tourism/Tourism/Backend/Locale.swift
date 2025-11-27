import Foundation
import SwiftUI
import CoreLocation // Per le coordinate, lo useremo dopo
import MapKit

// I nomi delle variabili Swift DEVONO corrispondere esattamente alle chiavi JSON.
struct Locale: Decodable, Identifiable {
    // Genera un ID univoco per SwiftUI
    var id = UUID()
    
    // I campi del tuo JSON
    let Nome_Locale: String
    let Città: String
    let Giudizio_Qualitativo: String
    let Piatto_Citato: String
    
    // Aggiungi un campo fittizio per le coordinate che ti servirà per la mappa (lo aggiusteremo dopo)
    let latitudine: Double
    let longitudine: Double
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitudine,
                               longitude: longitudine)
    }
}

