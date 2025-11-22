import CoreLocation

class CreateAccountCollectionPointUserViewModel: ObservableObject {
    
    @Published var coordinate: CLLocationCoordinate2D?
    
    private let geocoder = CLGeocoder()
    
    func geocodeAddress(_ address: Address, completion: @escaping (CLLocationCoordinate2D?) -> Void) {
        
        let fullAddress = "\(address.street), \(address.number), \(address.neighbourhood), \(address.city), \(address.state), \(address.postalCode), \(address.country)"
        
        geocoder.geocodeAddressString(fullAddress) { placemarks, error in
            if let error = error {
                print("Erro ao geocodificar endereço: \(error.localizedDescription)")
                completion(nil)
            } else if let coordinate = placemarks?.first?.location?.coordinate {
                completion(coordinate)
            } else {
                completion(nil)
            }
        }
    }
    
    @MainActor
    func handleCoordinateResult(_ coordinate: CLLocationCoordinate2D?, showError: (String) -> Void) {
        guard let coordinate = coordinate else {
            showError("Não foi possível obter localização para o endereço fornecido.")
            return
        }
        print("Coordenada obtida: \(coordinate.latitude), \(coordinate.longitude)")
    }
    
    
}

