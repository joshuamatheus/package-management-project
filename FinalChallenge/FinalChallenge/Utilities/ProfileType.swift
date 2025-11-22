import Foundation


class ProfileType: ObservableObject {
    
    @Published var selectedProfileType: ProfileTypeOptions?
    
    
}

enum ProfileTypeOptions {
    
    case comprador
    case pontoColeta
    
    var title: String {
        
        switch self {
        case .comprador:
            return "Comprador"
        case .pontoColeta:
            return "Ponto de Coleta"
        }
    }
    
    var image: String {
        switch self {
        case .comprador:
            return "person.fill"
        case .pontoColeta:
            return "house.and.flag.fill"
        }
    }

    
    
}
