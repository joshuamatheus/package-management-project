import SwiftData
import CloudKit

@Model
class Order: Identifiable {
    
    var id = UUID().uuidString
    var objectName: String
    var orderDate: Date
   // var deliveryDate: Date
    @Relationship(inverse: \BuyingUser.buyingUserCurrentOrders) var buyer: BuyingUser
//    @Relationship(inverse: \ReceivingUser.receivingUserCurrentOrders) var receiver: ReceivingUser?
    var receiver: String?
    var orderCollectionPoint: CollectionPoint?
    var totalAmount: Double
    var paymentMethod: String
    var status: OrderStatus
    var trackingNumber: String?
    var deliveryAddress: String
    var latitude: Double
    var longitude: Double
    var size: String
    var notes: String?
    
    init(objectName: String, orderDate: Date, buyer: BuyingUser, receiver: String?, orderCollectionPoint: CollectionPoint?, /*items: [OrderItem],*/ totalAmount: Double, paymentMethod: String, status: OrderStatus, trackingNumber: String?, deliveryAddress: String, latitude: Double, longitude: Double, size:String, notes: String?) {
        
//        self.orderID = orderID
        self.objectName = objectName
        self.orderDate = orderDate
    //    self.deliveryDate = deliveryDate
        self.buyer = buyer
        self.receiver = receiver
        self.orderCollectionPoint = orderCollectionPoint
//        self.items = items
        self.totalAmount = totalAmount
        self.paymentMethod = paymentMethod
        self.status = status
        self.trackingNumber = trackingNumber
        self.deliveryAddress = deliveryAddress
        self.latitude = latitude
        self.longitude = longitude
        self.size = size
        self.notes = notes
    }
}


extension Order {
    func deliveryLocation() -> CLLocation {
        
        return CLLocation(latitude: latitude, longitude: longitude)

    }
}

