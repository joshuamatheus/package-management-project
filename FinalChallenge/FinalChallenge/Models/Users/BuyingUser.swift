import Foundation
import CloudKit
import SwiftData


@Model
class BuyingUser: Identifiable {
    
    var id = String()
    var CPF: String
    var name: String
    var address: Address?
    var phone: String
    var email: String
    var password: String
    var latitude: Double
    var longitude: Double
    var identifyVerified: Bool
    var preferredPickupLocation: String?
    var paymentMethod: String
//    var orderHistory: [Order]?
    var notificationsEnabled: Bool
    
//    @Relationship(deleteRule: .cascade) var reviewsGiven = [Review]()
    @Relationship(deleteRule: .cascade) var buyingUserCurrentOrders = [Order]()
        
    init(CPF: String, name: String, address: Address, phone: String, email: String, password: String, latitude: Double, longitude: Double, identifyVerified: Bool, preferredPickupLocation: String? , paymentMethod: String, /*orderHistory: [Order],*/ /*reviewsGiven: [Review]?,*/ notificationsEnabled: Bool, /* favoriteReceivers: [ReceivingUser]? = nil, */buyingUsercurrentOrders: [Order]/* loyaltyPoints: Int, savedPreferences: String*/) {
        self.CPF = CPF
        self.name = name
        self.address = address
        self.phone = phone
        self.email = email
        self.password = password
        self.latitude = latitude
        self.longitude = longitude
        self.identifyVerified = false
        self.preferredPickupLocation = preferredPickupLocation
        self.paymentMethod = paymentMethod
//        self.orderHistory = orderHistory
        self.notificationsEnabled = notificationsEnabled
        self.buyingUserCurrentOrders = buyingUsercurrentOrders
    }
    
    init?(record: CKRecord) {
        guard let id = record["id"] as? String,
              let CPF = record["CPF"] as? String,
              let name = record["name"] as? String,
              let phone = record["phone"] as? String,
              let email = record["email"] as? String,
              let password = record["password"] as? String,
              let identifyVerifiedNumber = record["identifyVerified"] as? NSNumber else {
            return nil
        }

        self.id = id
        self.CPF = CPF
        self.name = name
        self.phone = phone
        self.email = email
        self.password = password
        self.identifyVerified = identifyVerifiedNumber.boolValue
        self.address = record["address"] as? Address ?? Address(street: "", number: "", neighbourhood: "barao geraldo", complement: " ", city: "", state: "", postalCode: "", country: "")
        self.latitude = record["latitude"] as? Double ?? 0.0
        self.longitude = record["longitude"] as? Double ?? 0.0
        self.preferredPickupLocation = record["preferredPickupLocation"] as? String
        self.paymentMethod = (record["paymentMethod"] as? String ?? "")
//        self.orderHistory = record["orderHistory"] as? [Order] ?? []
        self.notificationsEnabled = record["notificationsEnabled"] as? Bool ?? true
//        self.favoriteReceivers = record["favoriteReceivers"] as? [ReceivingUser]
        self.buyingUserCurrentOrders = record["buyingUserCurrentOrders"] as? [Order] ?? []
    }


}


extension BuyingUser {
    
    
    func saveUser(context: ModelContext) throws {
           context.insert(self)
           try context.save()
       }
    
    static func updateUser(_ user: BuyingUser, updates: (BuyingUser) -> Void, context: ModelContext) throws {
            updates(user)
            try context.save()
        }
    
    func deleteUser(_ user: BuyingUser, context: ModelContext) {
        
        context.delete(user)

        try? context.save()

    }
    func location() -> CLLocation {
        return CLLocation(latitude: latitude, longitude: longitude)
        
    }
    
  
}

