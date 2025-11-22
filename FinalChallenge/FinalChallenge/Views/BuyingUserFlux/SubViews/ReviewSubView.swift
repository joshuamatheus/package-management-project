import SwiftUI

struct ReviewSubView: View {
    let rating: Double
    let numberOfReviews: Int
    let array: [Int]
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
           
            LeftColumn(rating: rating, numberOfReviews: numberOfReviews)
            rightColumn(array: array)
          
        }
        .padding(10)
        .frame(width: 361, height: 138, alignment: .leading)
        .background(Color.white)
        .cornerRadius(10)
    }
}


struct LeftColumn: View {
    
    let rating: Double
    let numberOfReviews: Int
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            Text("\(rating)")
                .font(.system(size: 48, weight: .bold)) // Nota grande
                .foregroundColor(.black)
            
            HStack(spacing: 4) {
                ForEach(0..<5) { index in
                    Image(systemName: index < Int(Double(rating) ?? 0.0) ? "star.fill" : "star")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundColor(index < Int(Double(rating) ?? 0.0) ? .teal : .gray)
                }
            }
            
            Text("\(numberOfReviews)")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(width: 130)
                    Rectangle()
            .frame(width: 1)
            .foregroundColor(Color.gray.opacity(0.6))
    }
    
}


struct rightColumn: View {
    
    let array: [Int]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(array.enumerated()), id: \.offset) { index, count in
                HStack {
                    Text("\(5 - index)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    GeometryReader { geometry in
                        Rectangle()
                            .fill(index == 0 ? Color.teal : Color.gray.opacity(0.6))
                            .frame(
                                width: geometry.size.width * CGFloat(count) / CGFloat(array.max() ?? 1),
                                height: 8
                            )
                            .cornerRadius(4)
                    }
                    .frame(height: 8)
                    
                    Text("\(count)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
        }
    }
}
