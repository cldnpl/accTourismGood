import Foundation

func load<T: Decodable>(_ filename: String) -> T {
    let data: Data
    
    // 1. Trova il file nel bundle (la tua app)
    guard let file = Bundle.main.url(forResource: filename, withExtension: nil)
    else {
        fatalError("Non riesco a trovare \(filename) nel bundle principale.")
    }
    
    // 2. Carica il contenuto in un oggetto Data
    do {
        data = try Data(contentsOf: file)
    } catch {
        fatalError("Non riesco a caricare \(filename) dal bundle: \(error)")
    }
    
    // 3. Decodifica i dati JSON negli oggetti Swift (Locale)
    do {
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    } catch {
        fatalError("Non riesco a decodificare \(filename) come \(T.self):\n\(error)")
    }
}

// Ora puoi usarlo per caricare i tuoi dati:
let locali: [Locale] = load("ristorantiAccessibili.json")
