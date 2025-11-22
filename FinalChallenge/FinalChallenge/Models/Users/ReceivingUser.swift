import SwiftData
import CoreLocation
import CloudKit

@Model
class ReceivingUser: Identifiable {
   
    var id = String()
    var CPF: String
    var name: String
    var address: Address
    var collectionPoint: CollectionPoint?
    var phone: String
    var email: String
    var password: String
    var mediumRate: Double
//    var comments: [String]
    var recievedPackagesHistory: [String]
    var storageCapacity: Int
    

    @Relationship(deleteRule: .cascade) var receivingUserCurrentOrders = [Order]()
    @Relationship(deleteRule: .cascade) var reviewsReceived = [Review]()
    
    
//    var documents: [String]
//    var receivingUserCurrentStatus: String
    
    init(CPF: String, name: String, address: Address, collectionPoint: CollectionPoint?, phone: String, email: String, password: String, mediumRate: Double, storageCapacity: Int, recievedPackagesHistory: [String], receivingUserCurrentOrders: [Order], reviewsReceived: [Review]) {
        
        self.CPF = CPF
        self.name = name
        self.address = address
        self.collectionPoint = collectionPoint
        self.phone = phone
        self.email = email
        self.password = password
        self.mediumRate = mediumRate
        self.storageCapacity = storageCapacity
        self.recievedPackagesHistory = recievedPackagesHistory
        self.receivingUserCurrentOrders = receivingUserCurrentOrders
        self.reviewsReceived = reviewsReceived
    }
    
    init?(record: CKRecord) {
        guard let id = record["id"] as? String,
              let CPF = record["CPF"] as? String,
              let name = record["name"] as? String,
              let phone = record["phone"] as? String,
              let email = record["email"] as? String,
              let password = record["password"] as? String,
              let mediumRate = record["password"] as? Double,

//              let identifyVerifiedNumber = record["identifyVerified"] as? NSNumber,
//              let availability = record["availability"] as? String,
                let collectionPoint = record["collectionPoint"] as? CollectionPoint else {
            return nil
        }

        self.id = id
        self.CPF = CPF
        self.name = name
        self.phone = phone
        self.email = email
        self.mediumRate = mediumRate
        self.password = password
        self.collectionPoint = collectionPoint

        self.address = record["address"] as? Address ?? Address(street: "", number: "", neighbourhood: "", complement: "", city: "", state: "", postalCode: "", country: "")
//        self.latitude = record["latitude"] as? Double ?? 0.0
//        self.longitude = record["longitude"] as? Double ?? 0.0
//        self.abcenses = record["abcenses"] as? [String] ?? []
//        self.comments = record["comments"] as? [String] ?? []
        self.storageCapacity = record["storageCapacity"] as? Int ?? 0
        self.recievedPackagesHistory = record["recievedPackagesHistory"] as? [String] ?? []
        self.reviewsReceived = []
        self.receivingUserCurrentOrders = record["receivingUserCurrentOrders"] as? [Order] ?? []
    }
}


extension ReceivingUser {
    
    func deleteUser(_ user: ReceivingUser, context: ModelContext) {
        if receivingUserCurrentOrders.count > 0 {
            for order in user.receivingUserCurrentOrders {
                context.delete(order)
            }
        }
        context.delete(user)
        
        try? context.save()
    }
    
    func saveUser(context: ModelContext) throws {
        context.insert(self)
        try context.save()
    }
    
    static func updateUser(_ user: ReceivingUser, updates: (ReceivingUser) -> Void, context: ModelContext) throws {
        updates(user)
        try context.save()
    }
            
}




