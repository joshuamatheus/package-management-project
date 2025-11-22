import Foundation
import SwiftData
import CloudKit

@Model
class Address: Identifiable {
    var id = UUID().uuidString
    var street: String
    var number: String
    var neighbourhood: String
    var complement: String?
    var city: String
    var state: String
    var postalCode: String
    var country: String
    
    init(street: String, number: String, neighbourhood: String, complement: String?, city: String, state: String, postalCode: String, country: String) {
        self.street = street
        self.number = number
        self.neighbourhood = neighbourhood
        self.complement = complement
        self.city = city
        self.state = state
        self.postalCode = postalCode
        self.country = country
    }
    
    init?(record: CKRecord) {
        print("Tentando criar o endereço a partir do registro: \(record)")
        
        if let street = record["street"] as? String {
            self.street = street
        } else {
            print("Campo 'street' não encontrado ou inválido.")
            return nil
        }
        
        if let number = record["number"] as? String {
            self.number = number
        } else {
            print("Campo 'number' não encontrado ou inválido.")
            return nil
        }
        
        if let neighbourhood = record["neighbourhood"] as? String {
            self.neighbourhood = neighbourhood
        } else {
            print("Campo 'neighbourhood' não encontrado ou inválido.")
            return nil
        }
        
        self.complement = record["complement"] as? String 
        
        if let city = record["city"] as? String {
            self.city = city
        } else {
            print("Campo 'city' não encontrado ou inválido.")
            return nil
        }
        
        if let state = record["state"] as? String {
            self.state = state
        } else {
            print("Campo 'state' não encontrado ou inválido.")
            return nil
        }
        
        if let postalCode = record["postalCode"] as? String {
            self.postalCode = postalCode
        } else {
            print("Campo 'postalCode' não encontrado ou inválido.")
            return nil
        }
        
        if let country = record["country"] as? String {
            self.country = country
        } else {
            print("Campo 'country' não encontrado ou inválido.")
            return nil
        }
        
        print("Endereço criado com sucesso: \(self)")
    }
}

