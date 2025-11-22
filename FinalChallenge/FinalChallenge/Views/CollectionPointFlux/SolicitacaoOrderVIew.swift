import Foundation
import SwiftUI
import DesignSystem_Final

struct SolicitacaoOrderView: View {
    @EnvironmentObject var router: Router
    @Environment(\.dismiss) var dismiss
    @StateObject private var cloudKitManager = CloudKitManager()
    @State var order: Order
    @State var navigate: Bool = false

    var body: some View {
        ZStack{
            GlobalVariables.defaultsecondarybackgroundColor
                .edgesIgnoringSafeArea(.all)
            VStack {
                HStack {
                    Button("") {
                      
                    }
                    .padding()
                    
                    Spacer()
                    
                    Text("Solicitação de entrega")
                        .font(.headline)
                        .frame(alignment: .center)
                        .padding()
                    
                    Spacer()
                    Button("OK") {
                        dismiss()
                    }
                    .foregroundColor(Color(Cores.primaryAccent.color))
                    .padding()
                }
                
                    .padding(.bottom, 20)
                
                VStack(spacing: 0) {
                    Form{
                        Button(action: {}) {
                            HStack {
                                Text("Data")
                                    .foregroundColor(.black)
                                Spacer()
                                Text(formattedDate(order.orderDate))
                                    .foregroundColor(.gray)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {}) {
                            HStack {
                                Text("Status")
                                    .foregroundColor(.black)
                                Spacer()
                                Text(order.status.rawValue)
                                    .foregroundColor(order.status == .pending ? .orange : .blue)
                                Image(systemName: iconForStatus(order.status))
                                    .foregroundColor(order.status == .pending ? .orange : .blue)
                            }
                        }
                        .background(Color.white)
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {}) {
                            HStack {
                                Text("Nome")
                                    .foregroundColor(.black)
                                Spacer()
                                Text(order.objectName)
                                    .foregroundColor(.gray)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {}) {
                            HStack {
                                Text("Dimensões")
                                    .foregroundColor(.black)
                                Spacer()
                                Text(order.size)
                                    .foregroundColor(.gray)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {}) {
                            HStack {
                                Text("Observações")
                                    .foregroundColor(.black)
                                Spacer()
                                Text(order.notes ?? "Não há observações")
                                    .foregroundColor(.gray)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .cornerRadius(10)
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Button(action: {
                        print("Aceitar solicitação")
                        updateOrderStatus(to: .processing)
                        router.add(destination: AnyView(CollectionPointActivitiesView()))
                        dismiss()            }) {
                            Text("Aceitar solicitação")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(Cores.primaryAccent.color))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                    
                    Button(action: {
                        print("Negar solicitação")
                        updateOrderStatus(to: .canceled)
                        router.add(destination: AnyView(CollectionPointActivitiesView()))
                        dismiss()
                    }) {
                        Text("Negar solicitação")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.red)
                    }
                    
                }
            }
        }
        .navigationBarHidden(true)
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
    
    func updateOrderStatus(to newStatus: OrderStatus) {
        // Atualiza o status no modelo local
        order.status = newStatus
        print("id update: \(order.id)")
        // Salva no CloudKit (ou backend)
        cloudKitManager.updateOrder(order) { result in
            switch result {
            case .success:
                print("Status do pedido atualizado com sucesso.")
            case .failure(let error):
                print("Erro ao atualizar status: \(error.localizedDescription)")
            }
        }
    }
}

//#Preview {
//    SolicitacaoOrderView()
//}
