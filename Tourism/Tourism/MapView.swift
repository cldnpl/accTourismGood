import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    
    // Carica i dati decodificati (array di oggetti Locale)
    let luoghi: [Locale]
    
    // Definisci la regione iniziale della mappa
    @State private var region: MKCoordinateRegion
    
    init() {
        // Prima carica i luoghi
        self.luoghi = load("ristorantiAccessibili.json")
        
        // Poi inizializza la regione usando i luoghi caricati
        let initialCenter = luoghi.first?.coordinate ?? CLLocationCoordinate2D(latitude: 48.2082, longitude: 16.3738)
        _region = State(initialValue: MKCoordinateRegion(
            center: initialCenter,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
    }
    
    var body: some View {
        Map(coordinateRegion: $region, annotationItems: luoghi) { locale in
            MapAnnotation(coordinate: locale.coordinate) {
                VStack {
                    Image(systemName: "fork.knife.circle.fill")
                        .foregroundColor(.pink)
                        .font(.title)
                    Text(locale.Nome_Locale)
                        .font(.caption)
                        .padding(4)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(4)
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    MapView()
}
