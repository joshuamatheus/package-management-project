import SwiftUI

struct OrderDetailsSubView: View {
    @Environment(\.dismiss) private var dismiss
    @State var order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List {
                Section{
                    HStack {
                        Text("Data")
                        Spacer()
                        Text(formattedDate(order.orderDate))
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Text("Status")
                        Spacer()
                        HStack {
                            Text(order.status.rawValue)
                                .foregroundColor(colorForStatus(order.status))
                            Image(systemName: iconForStatus(order.status))
                                .foregroundColor(colorForStatus(order.status))
                        }
                    }
                    
                    HStack {
                        Text("Dimensões")
                        Spacer()
                        Text(order.size)
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Observações")
                        Spacer()
                        Text(order.notes ?? "Não há observação")
                            .foregroundColor(.gray)
                    }
                }
                .listRowSeparator(.hidden)
            }
            .scrollDisabled(true)
            .listStyle(PlainListStyle())
            .frame(height: 280)
        }
        .background(Color.white)
        
        .fixedSize(horizontal: false, vertical: false)
        
        
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func iconForStatus(_ status: OrderStatus) -> String {
        switch status {
        case .pending:
            return "clock"
        case .processing:
            return "truck.box"
        case .fordelivery:
            return "shippingbox"
        case .delivered:
            return "checkmark.circle"
        case .canceled:
            return "xmark.circle"
        }
    }
    
    private func colorForStatus(_ status: OrderStatus) -> Color{
        switch status {
        case .pending:
            return .orange
        case .processing:
            return .blue
        case .fordelivery:
            return .yellow
        case .delivered:
            return .green
        case .canceled:
            return .red
        }
    }
}
  
//#Preview{
//    OrderDetailsSubView()
//}
