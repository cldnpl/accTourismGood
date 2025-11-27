import SwiftUI
import MapKit

// MARK: - Modello Ristorante
struct Ristorante: Identifiable {
    let id = UUID()
    let nome: String
    let coordinate: CLLocationCoordinate2D
    let piatto: String
    let giudizio: String
}

// MARK: - Modello Recensione
struct Recensione: Identifiable {
    let id = UUID()
    let autore: String
    let stelle: Int
    let testo: String
    let data: String
}

// MARK: - ContentView con TabBar
struct ContentView: View {
    var body: some View {
        TabView {
            MappaView()
                .tabItem {
                    Label("Mappa", systemImage: "map")
                }
            
            ListaView()
                .tabItem {
                    Label("Lista", systemImage: "list.bullet")
                }
            
            InfoView()
                .tabItem {
                    Label("Info", systemImage: "info.circle")
                }
        }
    }
}

// MARK: - Vista Mappa
struct MappaView: View {
    
    let ristoranti = [
        Ristorante(nome: "Centimeter",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2073, longitude: 16.3577),
                  piatto: "Schnitzel coi fiocchi",
                  giudizio: "Ottimo"),
        Ristorante(nome: "Pizza Bussi Ciao",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2052, longitude: 16.3768),
                  piatto: "Pizza senza glutine",
                  giudizio: "Ottimo"),
        Ristorante(nome: "Zoom Wall",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2155, longitude: 16.3980),
                  piatto: "Sapori distanti",
                  giudizio: "Cattivo"),
        Ristorante(nome: "Blue Orange",
                  coordinate: CLLocationCoordinate2D(latitude: 48.1965, longitude: 16.3719),
                  piatto: "Bagel all'italiana",
                  giudizio: "Ottimo"),
        Ristorante(nome: "McDonald's",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2201, longitude: 16.3405),
                  piatto: "Panino",
                  giudizio: "Ottimo")
    ]
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 48.2082, longitude: 16.3738),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    @State private var selectedRistorante: Ristorante?
    @State private var showingSheet = false
    @State private var showingAccessibilityMenu = false
    
    // Opzioni accessibilità
    @State private var testoGrande = false
    @State private var altoContrasto = false
    @State private var voiceOverAttivo = false
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                Map(coordinateRegion: $region, annotationItems: ristoranti) { ristorante in
                    MapAnnotation(coordinate: ristorante.coordinate) {
                        VStack(spacing: 0) {
                            Image(systemName: "fork.knife.circle.fill")
                                .font(testoGrande ? .largeTitle : .title)
                                .foregroundColor(colorePer(giudizio: ristorante.giudizio))
                                .background(
                                    Circle()
                                        .fill(altoContrasto ? Color.black : Color.white)
                                        .frame(width: testoGrande ? 50 : 35, height: testoGrande ? 50 : 35)
                                )
                                .onTapGesture {
                                    selectedRistorante = ristorante
                                    showingSheet = true
                                    
                                    if voiceOverAttivo {
                                        UIAccessibility.post(notification: .announcement, argument: "Apertura dettagli di \(ristorante.nome). Giudizio: \(ristorante.giudizio). Piatto consigliato: \(ristorante.piatto)")
                                    }
                                }
                            
                            Text(ristorante.nome)
                                .font(testoGrande ? .body : .caption2)
                                .bold()
                                .padding(testoGrande ? 6 : 4)
                                .background((altoContrasto ? Color.black : Color.white).opacity(0.9))
                                .foregroundColor(altoContrasto ? .white : .primary)
                                .cornerRadius(5)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(ristorante.nome), ristorante")
                        .accessibilityHint("Giudizio \(ristorante.giudizio). Piatto consigliato: \(ristorante.piatto). Tocca due volte per aprire i dettagli")
                        .accessibilityAddTraits(.isButton)
                    }
                }
                .edgesIgnoringSafeArea(.top)
                
                HStack(spacing: 20) {
                    LegendaItem(colore: .green, testo: "Verified", testoGrande: testoGrande, altoContrasto: altoContrasto)
                    LegendaItem(colore: .red, testo: "Not verified", testoGrande: testoGrande, altoContrasto: altoContrasto)
                }
                .padding()
                .background((altoContrasto ? Color.black : Color.white).opacity(0.9))
                .cornerRadius(10)
                .padding()
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Legenda colori pin")
                .accessibilityValue("Verde per verificato, rosso per non verificato")
            }
            .navigationTitle("Ristoranti Vienna")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.white, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        region.center = ristoranti[0].coordinate
                        if voiceOverAttivo {
                            UIAccessibility.post(notification: .announcement, argument: "Mappa centrata su \(ristoranti[0].nome)")
                        }
                    }) {
                        Image(systemName: "location.circle")
                            .foregroundColor(.blue)
                    }
                    .accessibilityLabel("Centra mappa")
                    .accessibilityHint("Centra la mappa sul primo ristorante")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAccessibilityMenu = true
                    }) {
                        Image(systemName: "accessibility")
                            .foregroundColor(.blue)
                    }
                    .accessibilityLabel("Opzioni accessibilità")
                    .accessibilityHint("Apri menu per attivare testo grande, alto contrasto e annunci vocali")
                }
            }
            .sheet(isPresented: $showingSheet) {
                if let ristorante = selectedRistorante {
                    DettaglioRistoranteView(
                        ristorante: ristorante,
                        testoGrande: testoGrande,
                        altoContrasto: altoContrasto,
                        voiceOverAttivo: voiceOverAttivo
                    )
                }
            }
            .sheet(isPresented: $showingAccessibilityMenu) {
                AccessibilityMenuView(
                    testoGrande: $testoGrande,
                    altoContrasto: $altoContrasto,
                    voiceOverAttivo: $voiceOverAttivo
                )
            }
        }
    }
    
    func colorePer(giudizio: String) -> Color {
        switch giudizio {
        case "Ottimo":
            return .green
        case "Cattivo":
            return .red
        default:
            return .green
        }
    }
}

// MARK: - Menu Accessibilità
struct AccessibilityMenuView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var testoGrande: Bool
    @Binding var altoContrasto: Bool
    @Binding var voiceOverAttivo: Bool
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Accessibility Options")) {
                    Toggle(isOn: $testoGrande) {
                        HStack {
                            Image(systemName: "textformat.size")
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            VStack(alignment: .leading) {
                                Text("Large Text")
                                    .font(.headline)
                                Text("Increase text and icon size")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .accessibilityLabel("Large Text")
                    .accessibilityHint("Enable or disable large text")
                    .onChange(of: testoGrande) { newValue in
                        if voiceOverAttivo {
                            UIAccessibility.post(notification: .announcement, argument: newValue ? "Large text enabled" : "Large text disabled")
                        }
                    }
                    
                    Toggle(isOn: $altoContrasto) {
                        HStack {
                            Image(systemName: "circle.lefthalf.filled")
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            VStack(alignment: .leading) {
                                Text("High Contrast")
                                    .font(.headline)
                                Text("Increase contrast between text and background")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .accessibilityLabel("High Contrast")
                    .accessibilityHint("Enable or disable high contrast")
                    .onChange(of: altoContrasto) { newValue in
                        if voiceOverAttivo {
                            UIAccessibility.post(notification: .announcement, argument: newValue ? "High contrast enabled" : "High contrast disabled")
                        }
                    }
                    
                    Toggle(isOn: $voiceOverAttivo) {
                        HStack {
                            Image(systemName: "speaker.wave.3.fill")
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            VStack(alignment: .leading) {
                                Text("Voice Announcements")
                                    .font(.headline)
                                Text("Announce actions when tapping elements")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .accessibilityLabel("Voice Announcements")
                    .accessibilityHint("Enable or disable voice announcements")
                    .onChange(of: voiceOverAttivo) { newValue in
                        UIAccessibility.post(notification: .announcement, argument: newValue ? "Voice announcements enabled" : "Voice announcements disabled")
                    }
                }
                
                Section {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack {
                            Spacer()
                            Text("Close")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .accessibilityLabel("Close accessibility menu")
                }
            }
            .navigationTitle("Accessibility")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Vista Dettaglio Ristorante
struct DettaglioRistoranteView: View {
    let ristorante: Ristorante
    let testoGrande: Bool
    let altoContrasto: Bool
    let voiceOverAttivo: Bool
    
    @Environment(\.dismiss) var dismiss
    
    var recensioni: [Recensione] {
        switch ristorante.nome {
        case "Centimeter":
            return [
                Recensione(autore: "Mario R.", stelle: 5, testo: "Fantastic schnitzel! Huge portions and fair price. Highly recommended!", data: "2 weeks ago"),
                Recensione(autore: "Laura B.", stelle: 5, testo: "Best schnitzel in Vienna. Cozy atmosphere and friendly staff.", data: "1 month ago"),
                Recensione(autore: "Giacomo P.", stelle: 4, testo: "Very good, although a bit crowded on weekends.", data: "3 weeks ago")
            ]
        case "Pizza Bussi Ciao":
            return [
                Recensione(autore: "Sofia M.", stelle: 5, testo: "Finally good gluten-free pizza! Just like in Italy 🍕", data: "1 week ago"),
                Recensione(autore: "Andrea T.", stelle: 5, testo: "Perfect for celiacs. Crispy crust and fresh ingredients.", data: "2 weeks ago"),
                Recensione(autore: "Chiara L.", stelle: 4, testo: "Great pizza, prices slightly high but worth it.", data: "3 days ago")
            ]
        case "Zoom Wall":
            return [
                Recensione(autore: "Paolo G.", stelle: 2, testo: "Flavors too different from Italian cuisine. Didn't like it.", data: "1 month ago"),
                Recensione(autore: "Elena V.", stelle: 1, testo: "Not recommended. Nothing like authentic flavors.", data: "2 weeks ago"),
                Recensione(autore: "Marco F.", stelle: 3, testo: "Not terrible but there are better places.", data: "1 week ago")
            ]
        case "Blue Orange":
            return [
                Recensione(autore: "Federica N.", stelle: 5, testo: "Delicious bagels! Perfect mix between American and Italian style.", data: "4 days ago"),
                Recensione(autore: "Luca S.", stelle: 4, testo: "Original and tasty. Great breakfast spot.", data: "1 week ago"),
                Recensione(autore: "Valentina C.", stelle: 5, testo: "Creative and delicious. Will definitely come back!", data: "2 weeks ago")
            ]
        case "McDonald's":
            return [
                Recensione(autore: "Roberto D.", stelle: 5, testo: "Always reliable. Clean and fast service.", data: "5 days ago"),
                Recensione(autore: "Alessia P.", stelle: 4, testo: "Standard McDonald's but with some interesting local options.", data: "1 week ago"),
                Recensione(autore: "Davide R.", stelle: 5, testo: "Perfect for a quick snack. Friendly staff.", data: "3 days ago")
            ]
        default:
            return []
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 15) {
                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: testoGrande ? 100 : 80))
                            .foregroundColor(colorePer(giudizio: ristorante.giudizio))
                        
                        Text(ristorante.nome)
                            .font(testoGrande ? .system(size: 40, weight: .bold) : .largeTitle)
                            .bold()
                            .foregroundColor(altoContrasto ? .white : .primary)
                        
                        HStack(spacing: 3) {
                            ForEach(0..<5) { _ in
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(testoGrande ? .body : .caption)
                            }
                            Text(String(format: "%.1f", mediaRecensioni()))
                                .font(testoGrande ? .body : .caption)
                                .foregroundColor(altoContrasto ? .white : .gray)
                                .padding(.leading, 5)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .accessibilityHidden(true)
                            Text("Giudizio: \(ristorante.giudizio)")
                                .font(testoGrande ? .title2 : .title3)
                                .foregroundColor(altoContrasto ? .white : .primary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Giudizio: \(ristorante.giudizio)")
                        .onTapGesture {
                            if voiceOverAttivo {
                                UIAccessibility.post(notification: .announcement, argument: "Giudizio: \(ristorante.giudizio)")
                            }
                        }
                        
                        HStack {
                            Image(systemName: "fork.knife")
                                .foregroundColor(.pink)
                                .accessibilityHidden(true)
                            Text("Piatto: \(ristorante.piatto)")
                                .font(testoGrande ? .title2 : .title3)
                                .foregroundColor(altoContrasto ? .white : .primary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Piatto consigliato: \(ristorante.piatto)")
                        .onTapGesture {
                            if voiceOverAttivo {
                                UIAccessibility.post(notification: .announcement, argument: "Piatto consigliato: \(ristorante.piatto)")
                            }
                        }
                        
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.blue)
                                .accessibilityHidden(true)
                            Text("Vienna, Austria")
                                .font(testoGrande ? .title2 : .title3)
                                .foregroundColor(altoContrasto ? .white : .primary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Posizione: Vienna, Austria")
                        .onTapGesture {
                            if voiceOverAttivo {
                                UIAccessibility.post(notification: .announcement, argument: "Posizione: Vienna, Austria")
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background((altoContrasto ? Color.black : Color.gray).opacity(altoContrasto ? 0.9 : 0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Verified Reviews")
                                .font(testoGrande ? .title : .title2)
                                .bold()
                                .foregroundColor(altoContrasto ? .white : .primary)
                            Spacer()
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.blue)
                                .font(testoGrande ? .title2 : .body)
                        }
                        .padding(.horizontal)
                        
                        ForEach(recensioni) { recensione in
                            RecensioneView(
                                recensione: recensione,
                                testoGrande: testoGrande,
                                altoContrasto: altoContrasto,
                                voiceOverAttivo: voiceOverAttivo
                            )
                        }
                    }
                    .padding(.top, 10)
                }
                .padding(.vertical)
            }
            .background(altoContrasto ? Color.black : Color.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Chiudi") {
                        dismiss()
                        if voiceOverAttivo {
                            UIAccessibility.post(notification: .announcement, argument: "Chiusura dettagli ristorante")
                        }
                    }
                    .foregroundColor(altoContrasto ? .white : .blue)
                }
            }
        }
    }
    
    func colorePer(giudizio: String) -> Color {
        switch giudizio {
        case "Ottimo":
            return .green
        case "Cattivo":
            return .red
        default:
            return .green
        }
    }
    
    func mediaRecensioni() -> Double {
        let somma = recensioni.reduce(0) { $0 + $1.stelle }
        return Double(somma) / Double(recensioni.count)
    }
}

// MARK: - Vista Singola Recensione
struct RecensioneView: View {
    let recensione: Recensione
    let testoGrande: Bool
    let altoContrasto: Bool
    let voiceOverAttivo: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: testoGrande ? 50 : 40, height: testoGrande ? 50 : 40)
                    .overlay(
                        Text(String(recensione.autore.prefix(1)))
                            .font(testoGrande ? .title2 : .headline)
                            .foregroundColor(.blue)
                    )
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(recensione.autore)
                        .font(testoGrande ? .title3 : .headline)
                        .foregroundColor(altoContrasto ? .white : .primary)
                    
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < recensione.stelle ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .font(testoGrande ? .body : .caption)
                        }
                    }
                }
                
                Spacer()
                
                Text(recensione.data)
                    .font(testoGrande ? .body : .caption)
                    .foregroundColor(altoContrasto ? .white : .gray)
            }
            
            Text(recensione.testo)
                .font(testoGrande ? .title3 : .body)
                .foregroundColor(altoContrasto ? .white : .primary)
                .fixedSize(horizontal: false, vertical: true)
            
            Divider()
                .background(altoContrasto ? Color.white : Color.gray)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(altoContrasto ? Color.black : Color.clear)
        .onTapGesture {
            if voiceOverAttivo {
                UIAccessibility.post(notification: .announcement, argument: "Recensione di \(recensione.autore). \(recensione.stelle) stelle. \(recensione.testo)")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Recensione di \(recensione.autore), \(recensione.stelle) stelle")
        .accessibilityValue(recensione.testo)
    }
}

// MARK: - Vista Lista
struct ListaView: View {
    let ristoranti = [
        Ristorante(nome: "Centimeter",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2073, longitude: 16.3577),
                  piatto: "Schnitzel coi fiocchi",
                  giudizio: "Ottimo"),
        Ristorante(nome: "Pizza Bussi Ciao",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2052, longitude: 16.3768),
                  piatto: "Pizza senza glutine",
                  giudizio: "Ottimo"),
        Ristorante(nome: "Zoom Wall",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2155, longitude: 16.3980),
                  piatto: "Sapori distanti",
                  giudizio: "Cattivo"),
        Ristorante(nome: "Blue Orange",
                  coordinate: CLLocationCoordinate2D(latitude: 48.1965, longitude: 16.3719),
                  piatto: "Bagel all'italiana",
                  giudizio: "Ottimo"),
        Ristorante(nome: "McDonald's",
                  coordinate: CLLocationCoordinate2D(latitude: 48.2201, longitude: 16.3405),
                  piatto: "Panino",
                  giudizio: "Ottimo")
    ]
    
    var body: some View {
        NavigationView {
            List(ristoranti) { ristorante in
                HStack {
                    Image(systemName: "fork.knife.circle.fill")
                        .foregroundColor(.pink)
                        .font(.title2)
                        .accessibilityHidden(true)
                    
                    VStack(alignment: .leading) {
                        Text(ristorante.nome)
                            .font(.headline)
                        Text(ristorante.piatto)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Text(ristorante.giudizio)
                        .font(.caption)
                        .padding(5)
                        .background(colorePer(giudizio: ristorante.giudizio).opacity(0.3))
                        .cornerRadius(5)
                }
                .padding(.vertical, 5)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(ristorante.nome)")
                .accessibilityValue("Piatto consigliato: \(ristorante.piatto). Giudizio: \(ristorante.giudizio)")
            }
            .navigationTitle("Lista Ristoranti")
            .accessibilityLabel("Lista di \(ristoranti.count) ristoranti")
        }
    }
    
    func colorePer(giudizio: String) -> Color {
        switch giudizio {
        case "Ottimo":
            return .green
        case "Cattivo":
            return .red
        default:
            return .gray
        }
    }
}

// MARK: - Vista Info
struct InfoView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "map.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.pink)
                
                Text("Ristoranti Accessibili")
                    .font(.largeTitle)
                    .bold()
                
                Text("Scopri i migliori ristoranti di Vienna con recensioni e giudizi")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 15) {
                    InfoRow(icona: "map", testo: "5 Ristoranti recensiti")
                    InfoRow(icona: "location.fill", testo: "Tutti a Vienna")
                    InfoRow(icona: "star.fill", testo: "Giudizi dettagliati")
                }
                .padding()
                
                Spacer()
                
                Text("Versione 1.0")
                    .font(.footnote)
                    .foregroundColor(.gray)
            }
            .padding()
            .navigationTitle("Info")
        }
    }
}

// MARK: - Componenti Helper
struct LegendaItem: View {
    let colore: Color
    let testo: String
    var testoGrande: Bool = false
    var altoContrasto: Bool = false
    
    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(colore)
                .frame(width: testoGrande ? 15 : 10, height: testoGrande ? 15 : 10)
            Text(testo)
                .font(testoGrande ? .body : .caption)
                .foregroundColor(altoContrasto ? .white : .primary)
        }
    }
}

struct InfoRow: View {
    let icona: String
    let testo: String
    
    var body: some View {
        HStack {
            Image(systemName: icona)
                .foregroundColor(.pink)
                .frame(width: 30)
            Text(testo)
        }
    }
}

#Preview {
    ContentView()
}
