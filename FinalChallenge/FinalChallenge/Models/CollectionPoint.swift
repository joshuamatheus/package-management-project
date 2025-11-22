import Foundation
import CoreLocation
import SwiftData
import CloudKit


@Model
class CollectionPoint: Identifiable {
    
    var pointID = UUID().uuidString
    var address: Address
    var latitude: Double
    var longitude: Double
    var storageCapacity: Int
    var operatingHours: String
    var ratings: [Double]
    var associatedReceiver: String?
//    @Relationship(inverse: \ReceivingUser.collectionPoint) var associatedReceiver: ReceivingUser?
    
    var collectionPointCurrentOrders: [Order]
    var currentStatus: Bool
    var averageRating: Double {
            return ratings.isEmpty ? 0.0 : ratings.reduce(0, +) / Double(ratings.count)
    }
    
    init(address: Address, latitude: Double ,longitude: Double, storageCapacity: Int, operatingHours: String, /*associatedReceiver: ReceivingUser?,*/ ratings: [Double], associatedReceiver: String?, collectionPointCurrentOrders: [Order]) {
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.storageCapacity = storageCapacity
        self.operatingHours = operatingHours
        self.ratings = []
        self.associatedReceiver = associatedReceiver
        self.collectionPointCurrentOrders = []
        self.currentStatus = false
       }

    init?(record: CKRecord) {
        guard let addressRecord = record["address"] as? CKRecord,
              let address = Address(record: addressRecord),
              let latitude = record["latitude"] as? Double,
              let longitude = record["longitude"] as? Double,
              let storageCapacity = record["capacity"] as? Int,
              let operatingHours = record["operatingHours"] as? String,
              let ratingsArray = record["ratings"] as? [Double] else {
            return nil
        }
        
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.storageCapacity = storageCapacity
        self.operatingHours = operatingHours
        self.ratings = ratingsArray
        
        self.associatedReceiver = record["associatedReceiver"] as? String
        
        self.collectionPointCurrentOrders = []
        self.currentStatus = record["currentStatus"] as? Bool ?? false
    }
}

extension CollectionPoint {
    
    func addRating(_ rating: Double) {
            ratings.append(rating)
    }
    
    func location() -> CLLocation {
        return CLLocation(latitude: latitude, longitude: longitude)
    }
}



