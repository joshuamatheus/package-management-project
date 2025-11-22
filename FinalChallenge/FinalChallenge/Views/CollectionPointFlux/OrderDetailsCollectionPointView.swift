import SwiftUI
import DesignSystem_Final

struct OrderDetailsCollectionPointView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var cloudKitManager = CloudKitManager()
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
                .foregroundColor(Color(Cores.primaryAccent.color))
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
            Spacer()
            .listStyle(InsetGroupedListStyle())
            if order.status == .processing {
                Button(action: {
                    updateOrderStatus(to: .fordelivery)
                    dismiss()
                }) {
                   Text("Confirmar recebimento")
                       .font(Tipografias.shared.headline)
                       .foregroundColor(.white)
                       .frame(maxWidth: .infinity, minHeight: 48)
                       .background(Color(Cores.primaryAccent.color))
                       .cornerRadius(6)
               }
                .background(.white)
                .padding(.horizontal)
                .padding(.bottom)
            } else if order.status == .fordelivery {
                Button(action: {
                    updateOrderStatus(to: .delivered)
                    dismiss()
                }) {
                   Text("Confirmar entrega")
                       .font(Tipografias.shared.headline)
                       .foregroundColor(.white)
                       .frame(maxWidth: .infinity, minHeight: 48)
                       .background(Color(Cores.primaryAccent.color))
                       .cornerRadius(6)
               }
                .padding(.horizontal)
                .padding(.bottom)
            }
            Spacer()
        }
    }
    
    func updateOrderStatus(to newStatus: OrderStatus) {
        order.status = newStatus
        print("id update: \(order.id)")
        cloudKitManager.updateOrder(order) { result in
            switch result {
            case .success:
                print("Status do pedido atualizado com sucesso.")
            case .failure(let error):
                print("Erro ao atualizar status: \(error.localizedDescription)")
            }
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
            return .yellow
        case .delivered:
            return .green
        case .canceled:
            return .red
        }
    }
}
    
//enum Status: String {
//    case denied = "Negado"
//    case onTheWay = "A caminho"
//    
//    var iconName: String {
//        switch self {
//            case .denied:
//                return "xmark.circle"
//            case .onTheWay:
//                return "checkmark.circle"
//        }
//    }
//    
//    var color: Color {
//        switch self {
//            case .denied:
//                return .red
//            case .onTheWay:
//                return .blue
//        }
//    }
//}


#Preview {
//    OrderDetailsCollectionPointView()
}
