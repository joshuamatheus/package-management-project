import SwiftUI
import DesignSystem_Final

struct RatingsCard: View {
    let rating: Double
    let totalRatings: Int
    let distribution: [Int]
    let frameDivision = GlobalVariables.screenWidth*0.3

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack{
                    Text(String(format: "%.1f", rating))
                        .font(.largeTitle)
                        .bold()
                        .frame(width: frameDivision)
                    
                    HStack( spacing: 0) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= Int(rating) ? "star.fill" : (rating > Double(index - 1) ? "star.leadinghalf.filled" : "star"))
                                .foregroundColor(.accentColor)
                        }
                    }
                    
                    Text("\(totalRatings) avaliações")
                        .font(.caption)
                        .foregroundColor(.black)
                        .padding(.top)
              
                }
                Divider()
                    .frame(maxHeight: .infinity)
                    .background(.gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text("\(totalRatings) avaliações")
                        .font(.caption)
                        .bold()
                        .foregroundColor(.black)
                        .padding(.bottom, 4)
                    
                    ForEach((1...5).reversed(), id: \.self) { star in
                        HStack {
                            Text("\(star)")
                                .font(.footnote)
                            ProgressView(value: Double(distribution[5 - star]) / Double(totalRatings))
                                .progressViewStyle(LinearProgressViewStyle(tint: .accentColor))
                                .background(Color.clear)
                        }
                    }
                }
                .padding(.leading, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .frame(maxWidth: .infinity)
        .listRowInsets(EdgeInsets())
    }
}
