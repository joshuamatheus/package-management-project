import SwiftUI
import DesignSystem_Final

struct OrderModalView: View {
    @Environment(\.dismiss) private var dismiss
    @State var order: Order
    
    var body: some View {
        VStack{
            HStack {
                Spacer()
                Text("Detalhes do pedido")
                    .font(.headline)
                    .padding(.horizontal, 70)
                
                Button("OK") {
                    dismiss()
                }
                .foregroundColor(.teal)
            }
            .padding()
            
            List {
                Section {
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
            }
            .listStyle(InsetGroupedListStyle())
            Spacer()
            
        }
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
            return Color(Cores.primaryAccent.color)
        case .delivered:
            return .green
        case .canceled:
            return .red
        }
    }
    
//    private func getHistoryItems() -> [HistoryItem] {
//        return [
//            HistoryItem(date: "02/10/2024", time: "16:01", message: "Ponto de coleta aceitou a solicitação."),
//            HistoryItem(date: "02/10/2024", time: "16:05", message: "Locker disponível para retirada."),
//            HistoryItem(date: "02/10/2024", time: "16:10", message: "Entrega finalizada com sucesso.")
//        ]
//    }
}

//struct HistoryItem: Identifiable {
//    let id = UUID()
//    let date: String
//    let time: String
//    let message: String
//}


//#Preview{
//    OrderModalView()
//}
