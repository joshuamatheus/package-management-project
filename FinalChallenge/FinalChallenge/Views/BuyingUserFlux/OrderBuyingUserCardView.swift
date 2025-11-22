import SwiftUI

struct OrderBuyingUserCardView: View {
    var iconName: String
    var iconColor: Color
    var title: String
    var status: String
    var date: String
    var time: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .center, spacing: 8) {
                Image(systemName: iconName)
                    .resizable()
                    .frame(width: 18, height: 18)
                    .foregroundColor(iconColor)

                VStack(spacing: 4) {
                    Text(date)
                        .font(.caption2).bold()
                        .foregroundColor(.black)
                        .font(.system(size: 10))

                    Text(time)
                        .font(.caption2)
                        .foregroundColor(.black)
                }
            }
            .padding(.leading, -10)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(status)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
    }

}

//#Preview {
//    OrderBuyingUserCardView()
//}
