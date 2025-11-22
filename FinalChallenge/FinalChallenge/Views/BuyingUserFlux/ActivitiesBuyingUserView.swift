import SwiftUI
import CloudKit
import AuthenticationServices
import SwiftData

struct ActivitiesBuyingUserView:View {
    @EnvironmentObject var router: Router
    @Environment(\.modelContext) private var context
    @State private var selectedSegment: Int = 0
    @State private var navigate = false
    let segments = ["Em andamento","Finalizados"]
    @State private var searchText: String = ""
    @State private var selectedOrder: Order?
    @State private var showSheet: Bool = false
    @State private var showAlert: Bool = false
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var orders: [Order] = []
    
    var body: some View {
        ZStack{
            Color(.white).ignoresSafeArea()
            VStack {
                HStack {
                    TextField("      Busca", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray5))
                        .foregroundColor(.gray)
                        .cornerRadius(10)
                        .frame(height: 36)
                        .overlay(
                            HStack {
                                if searchText.isEmpty {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.gray)
                                        .padding(.leading, 10)
                                }
                                Spacer()
//                                Image(systemName: "mic.fill")
//                                    .foregroundColor(.gray)
//                                    .padding(.trailing, 10)
                                
                            }
                        )
                        .padding(.horizontal)
                }
                
                Picker("Selecione", selection: $selectedSegment) {
                    ForEach(0..<segments.count, id: \.self) { index in
                        Text(segments[index]).tag(index)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                Spacer()
                if selectedSegment == 0 {
                    if orders.isEmpty {
                        Spacer()
                        Text("Clique em + para realizar uma solicitação de entrega")
                            .font(Font.custom("SF Pro", size: 18))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.gray)
                            .frame(width: 200, alignment: .center)
                        Spacer()
                    } else {
                        List {
                            Section(header: Text("Prontos para Retirada")) {
                                let filteredOrders = orders.filter { $0.status == .fordelivery }
                                
                                ForEach(filteredOrders.filter { $0.status == .fordelivery }, id: \.id) { order in
                                    OrderBuyingUserCardView(
                                        iconName: iconForStatus(order.status),
                                        iconColor: colorForStatus(order.status),
                                        title: order.objectName,
                                        status: order.status.rawValue,
                                        date: formattedDate(order.orderDate),
                                        time: formattedTime(order.orderDate)
                                    )
                                    .listRowSeparator(.hidden)
                                    .onTapGesture {
                                        selectedOrder = order
                                        showSheet = true
                                    }
                                }
                            }
                            
                            Section(header: Text("Aguardando Confirmação")) {
                                let filteredOrders = orders.filter { $0.status == .pending }
                                
                                ForEach(filteredOrders.filter { $0.status == .pending }, id: \.id) { order in
                                    OrderBuyingUserCardView(
                                        iconName: iconForStatus(order.status),
                                        iconColor: colorForStatus(order.status),
                                        title: order.objectName,
                                        status: order.status.rawValue,
                                        date: formattedDate(order.orderDate),
                                        time: formattedTime(order.orderDate)
                                    )
                                    .listRowSeparator(.hidden)
                                    .onTapGesture {
                                        selectedOrder = order
                                        showSheet = true
                                    }
                                }
                            }
                            
                            Section(header: Text("Em Progresso")) {
                                let filteredOrders = orders.filter { $0.status == .processing }
                                
                                ForEach(filteredOrders.filter { $0.status == .processing }, id: \.id) { order in
                                    OrderBuyingUserCardView(
                                        iconName: iconForStatus(order.status),
                                        iconColor: colorForStatus(order.status),
                                        title: order.objectName,
                                        status: order.status.rawValue,
                                        date: formattedDate(order.orderDate),
                                        time: formattedTime(order.orderDate)
                                    )
                                    .listRowSeparator(.hidden)
                                    .onTapGesture {
                                        selectedOrder = order
                                        showSheet = true
                                    }
                                }
                            }
                        }
    //                    .listSectionSeparator(.hidden)
                        .listStyle(PlainListStyle())
                    }
                } else {
                    List{
                        Section(header: Text("Finalizados")) {
                            let filteredOrders = orders.filter { $0.status == .delivered }
                                    
                            if filteredOrders.isEmpty {
                                Text("Nenhum pedido finalizado.")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding()
                                    .listRowSeparator(.hidden)
                            } else {
                                ForEach(filteredOrders.filter { $0.status == .delivered }, id: \.id) { order in
                                    OrderBuyingUserCardView(
                                        iconName: iconForStatus(order.status),
                                        iconColor: colorForStatus(order.status),
                                        title: order.objectName,
                                        status: order.status.rawValue,
                                        date: formattedDate(order.orderDate),
                                        time: formattedTime(order.orderDate)
                                    )
                                    .listRowSeparator(.hidden)
                                    .onTapGesture {
                                        selectedOrder = order
                                        showSheet = true
                                    }
                                }
                            }
                            
                        }
                        
                        Section(header: Text("Recusados")) {
                            let filteredOrders = orders.filter { $0.status == .canceled }
                                    
                            if filteredOrders.isEmpty {
                                Text("Nenhum pedido recusado.")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding()
                                    .listRowSeparator(.hidden)
                            } else {
                                ForEach(filteredOrders.filter { $0.status == .canceled }, id: \.id) { order in
                                    OrderBuyingUserCardView(
                                        iconName: iconForStatus(order.status),
                                        iconColor: colorForStatus(order.status),
                                        title: order.objectName,
                                        status: order.status.rawValue,
                                        date: formattedDate(order.orderDate),
                                        time: formattedTime(order.orderDate)
                                    )
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .onTapGesture {
                                        selectedOrder = order
                                        showSheet = true
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
                
            }
            .sheet(isPresented: $showSheet) {
                if let order = selectedOrder {
                    OrderModalView(order: order)
                        .background(Color(.systemGray6))
                }
            }
            .onAppear {
                fetchOrders()
            }
            .navigationTitle("Pedidos")
            .navigationBarTitleDisplayMode(.inline)
            .transition(.move(edge: .leading))
            .navigationBarItems(leading: Button(action: {

                checkIfUserIsLoggedIn(view: AnyView(SettingsViewBuyingUser()), context: context)
                navigate = true

            }) {
                Image(systemName: "gear")
            }, trailing: Button(action: {
                print("entrou no plus")
                
                checkIfUserIsLoggedIn(view: AnyView(NewSolicitationView()), context: context)
                navigate = true

                }) {
                Image(systemName: "plus")
            })
            
        }
        
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
        .navigationBarBackButtonHidden(true)
    }
    
//    var filteredOrders: [Order] {
//        orders.filter { order in
//            let isCompleted = selectedSegment == 1
//            return isCompleted ? order.status == .pending : order.status != .delivered
//        }
//    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func fetchOrders() {
        guard let userId = fetchCurrentUserID() else {
            print("Usuário nãn encontrado")
            return
        }
        
        
        cloudKitManager.fetchOrders(byUserID: userId) { result in
            switch result {
            case .success(let fetchedOrders):
                orders = fetchedOrders.filter { $0.buyer.id == userId }
                
            case .failure(let error):
                print("Erro ao buscar pedidos: \(error.localizedDescription)")
            }
        }
        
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
    
    func checkIfUserIsLoggedIn(view: AnyView, context: ModelContext) {
        do {
            let users = try context.fetch(FetchDescriptor<BuyingUser>())
            
            if let user = users.first {
                print("Usuário já está logado com o ID: \(user.id)")
                router.add(destination: view)
            } else {
                router.add(destination: AnyView(LoginView()))
            }
        } catch {
            print("Erro ao buscar usuários: \(error.localizedDescription)")
            router.add(destination: AnyView(LoginView()))
        }
    }
    
    
    private func fetchCurrentUserID() -> String? {
        do {
            let users = try context.fetch(FetchDescriptor<BuyingUser>())
            return users.first?.id
        } catch {
            print("Erro ao buscar usuário atual: \(error.localizedDescription)")
            return nil
        }
    }
    
}
