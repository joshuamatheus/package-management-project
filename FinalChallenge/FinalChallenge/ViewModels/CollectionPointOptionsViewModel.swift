import CoreLocation
import Combine

@MainActor
class CollectionPointOptionsViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    @Published var formattedAddress: String?
    @Published var shortFormattedAdress: String?
    @Published var locationPermissionStatus: String?
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
    }
    
    
    func requestLocation() async {
        
        locationManager.requestWhenInUseAuthorization()
        let status = await requestLocationPermission()
        
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            locationPermissionStatus = "Permissão concedida"
            print(locationPermissionStatus)
            await fetchAddress()
            
        case .denied, .restricted:
            locationPermissionStatus = "Permissão negada"
            print(locationPermissionStatus)

        default:
            locationPermissionStatus = "Aguardando permissão"
            print(locationPermissionStatus)

        }
    
        
    }
    
    private func requestLocationPermission() async -> CLAuthorizationStatus {
            await withCheckedContinuation { continuation in
                locationManager.delegate = self
                continuation.resume(returning: locationManager.authorizationStatus)
            }
        }
    
    private func getAuthorizationStatus() async -> CLAuthorizationStatus {
        await withCheckedContinuation { continuation in
            continuation.resume(returning: locationManager.authorizationStatus)
        }
        
    }
    
    private func fetchAddress() async {
        locationManager.startUpdatingLocation()
        
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self = self else { return }
            Task { @MainActor in
                do {
                    print("entrou no do")
                    let placemarks = try await self.geocoder.reverseGeocodeLocation(location)
                    if let placemark = placemarks.first {
                        let name = placemark.name ?? ""
                        let street = placemark.thoroughfare ?? ""
                        let number = placemark.subThoroughfare ?? ""
                        let neighbourhood = placemark.subLocality ?? ""
                        let city = placemark.locality ?? ""
                        let postalCode = placemark.postalCode ?? ""
                        let state = placemark.administrativeArea ?? ""
                        let country = placemark.country ?? ""
                        
                        if !name.isEmpty {
                            self.formattedAddress = "\(name), \(neighbourhood), \(city), \(postalCode)"
                            self.shortFormattedAdress = "\(name)"

                        } else { 
                            self.formattedAddress = "\(street), \(number), \(neighbourhood), \(city), \(postalCode)"
                            self.shortFormattedAdress = "\(street), \(number)"
                        }

                        self.locationPermissionStatus = "Localização obtida"
                    }
                } catch {
                    self.locationPermissionStatus = "Erro ao obter endereço"
                    print("Erro ao obter localização")
                    
                }
            }
        }
        
        locationManager.stopUpdatingLocation()
        
    }
            
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        self.locationPermissionStatus = "Erro: \(error.localizedDescription)"
    }
    
}
   
    


