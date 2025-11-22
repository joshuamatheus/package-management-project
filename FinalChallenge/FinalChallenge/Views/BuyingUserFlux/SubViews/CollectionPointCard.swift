
import SwiftUI
import DesignSystem_Final

struct CollectionPointCard: View {

//    let address: Address
    let collectionPoint: CollectionPoint
    let isSelected: Bool
    let onSelect: () -> Void
    let photoHeight = GlobalVariables.screenHeight*0.14
    @State private var isShowingDetails = false
    
    var body: some View {
        
        let address = collectionPoint.address
        HStack(alignment:.top, spacing: 16) {
            Rectangle()
                .fill(Color.gray)
                .frame(width: photoHeight, height: photoHeight )
                .cornerRadius(10)
            
            VStack(alignment: .leading) {
                Text("Endereço")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(address.street), \(address.number).")
                    .font(.callout)
                    .padding(.trailing, 8)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("\(address.neighbourhood)")
                    .font(.callout)
//                Text("Distância: ")
//                    .font(.caption2)
//                    .foregroundColor(.secondary)
                Spacer()
                HStack {
//                    Text("300 m")
//                        .font(.callout)
                    Spacer()
                    Text("Detalhes")
                        .font(.callout)
                        .foregroundColor(.accentColor)
                        .onTapGesture {
                            isShowingDetails = true
                        }
                }
            }
        }
        .onTapGesture {
            onSelect()
        }
        .sheet(isPresented: $isShowingDetails) {
            CollectionPointDetailsSheet(collectionPoint: collectionPoint, rating: 4.3)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.2), lineWidth: 1)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                )
        )
        
        
    }
}
