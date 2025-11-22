import Foundation
import SwiftData

enum ReviewRating: Int, Codable {
    case oneStar = 1
    case twoStars
    case threeStars
    case fourStars
    case fiveStars
    
    var description: String {
        switch self {
        case .oneStar: return "⭐"
        case .twoStars: return "⭐⭐"
        case .threeStars: return "⭐⭐⭐"
        case .fourStars: return "⭐⭐⭐⭐"
        case .fiveStars: return "⭐⭐⭐⭐⭐"
        }
    }
    
    var value: Double {
        switch self {
        case .oneStar: return 1.0
        case .twoStars: return 2.0
        case .threeStars: return 3.0
        case .fourStars: return 4.0
        case .fiveStars: return 5.0
        }
    }
    
}

@Model
class Review: Identifiable {
    var reviewID: String
    
    //    @Relationship(inverse: \BuyingUser.reviewsGiven) var reviewer: BuyingUser // Usuário que escreveu a avaliação
    
    //    @Relationship(inverse: \ReceivingUser.reviewsReceived) var receiver: ReceivingUser // Usuário recebedor avaliado
    var rating: ReviewRating
    var comment: String?
    var date: Date
    //    var order: Order
    
    init(reviewID: String, reviewer: BuyingUser, receiver: ReceivingUser, rating: ReviewRating, comment: String?, date: Date/*, order: Order*/) {
        self.reviewID = reviewID
        //        self.reviewer = reviewer
        //        self.receiver = receiver
        self.rating = rating
        self.comment = comment
        self.date = date
        //        self.order = order
    }
    
}

extension Review {
    
    
    //    func addReview(from buyingUser: BuyingUser, to receivingUser: ReceivingUser, context: ModelContext, comment: String?, order: Order) {
    //
    //
    //        let newReview = Review(reviewID: UUID().uuidString, reviewer: buyingUser, receiver: receivingUser, rating: .oneStar, comment: comment, date: Date(), order: order)
    //
    //
    //        receivingUser.reviewsReceived.append(newReview)
    //
    //        context.insert(newReview)
    //
    //        do {
    //                try context.save()
    //                print("Review added and saved successfully.")
    //            } catch {
    //                print("Failed to save review: \(error.localizedDescription)")
    //            }
    //    }
}

