import SwiftUI
import SwiftData

struct CollectionPointActivitiesView: View {
    @Environment(\.modelContext) var context
    @EnvironmentObject var router: Router
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var selectedSegment: Int = 0
    let segments = ["Em andamento", "Finalizados"]
    @State private var searchText: String = ""
    @State var iconName: String = ""
    @State private var navigate: Bool = false
    @State private var selectedOrder: Order?
    @State private var showSheet: Bool = false
    @State private var orders: [Order] = []
    @State private var receivingUsers: [ReceivingUser] = []
    @Query var receivingUser: [ReceivingUser]
    
    var body: some View {
        NavigationView {
            ZStack {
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
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.gray)
                                        .padding(.leading, 10)
                                    Spacer()
//                                    Image(systemName: "mic.fill")
//                                        .foregroundColor(.gray)
//                                        .padding(.trailing, 10)
                                }
                            )
                            .padding(.horizontal)
                    }
                    Picker("Selecione", selection: $selectedSegment) {
                        ForEach(0..<segments.count) { index in
                            Text(segments[index]).tag(index)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding()
                    
                    Spacer()
                    if selectedSegment == 0 {
                        if orders.isEmpty {
                            Spacer()
                            Text("Nenhuma entrega realizada ainda.")
                                .font(Font.custom("SF Pro", size: 18))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.gray)
                                .frame(width: 200, alignment: .center)
                            Spacer()
                        } else {
                            List {
                                Section(header: Text("Prontos para Retirada")) {
                                    let filteredOrders = orders.filter { $0.status == .fordelivery }
                                    if filteredOrders.isEmpty {
                                        Text("Nenhum pedido pronto para retirada.")
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .center)
                                            .padding()
                                            .listRowSeparator(.hidden)
                                    } else {
                                        ForEach(filteredOrders, id: \.id) { order in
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
                            
//                                    ForEach(orders.filter { $0.status == .delivered }, id: \.id) { order in
//                                        OrderBuyingUserCardView(
//                                            iconName: iconForStatus(order.status),
//                                            title: order.objectName,
//                                            status: order.status.rawValue,
//                                            date: formattedDate(order.orderDate),
//                                            time: formattedTime(order.orderDate)
//                                        )
//                                        .listRowSeparator(.hidden)
//                                        .onTapGesture {
//                                            selectedOrder = order
//                                            showSheet = true
//                                        }
//                                    }
                                }
                                
                                Section(header: Text("Aguardando Confirmação")) {
                                    let filteredOrders = orders.filter { $0.status == .pending }
                                    if filteredOrders.isEmpty {
                                        Text("Nenhum pedido aguardando confirmação.")
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .center)
                                            .padding()
                                            .listRowSeparator(.hidden)
                                    } else {
                                        ForEach(filteredOrders, id: \.id) { order in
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
                                
                                Section(header: Text("Em Progresso")) {
                                    let filteredOrders = orders.filter { $0.status == .processing }
                                            
                                    if filteredOrders.isEmpty {
                                        Text("Nenhum pedido em progresso.")
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .center)
                                            .padding()
                                            .listRowSeparator(.hidden)
                                    } else {
                                        ForEach(filteredOrders, id: \.id) { order in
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
                            }
                            .listStyle(PlainListStyle())
                            
                        }
                        Spacer()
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
                                    ForEach(orders.filter { $0.status == .delivered }, id: \.id) { order in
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
                                    ForEach(orders.filter { $0.status == .canceled }, id: \.id) { order in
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
                        }
                        .listStyle(PlainListStyle())
                    }
                    Spacer()
                }
            }
            .onAppear{
                fetchOrders()
                print("navigate:", navigate)
            }
            .sheet(isPresented: $showSheet) {
                if let order = selectedOrder {
                    if order.status == .pending {
                        SolicitacaoOrderView(order: order)
                    } else if order.status == .processing{
                        OrderDetailsCollectionPointView(order: order)
                    } else {
                        OrderDetailsCollectionPointView(order: order)
                    }
                }
            }
//            .sheet(item: $selectedOrder) { order in
//                SolicitacaoOrderView(order: order)
//            }
//            .sheet(isPresented: $showSheet) {
//                CodigoEntregaSheetView()
//            }
            .navigationTitle("Pedidos")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button(action: {
                    print("clicou no botao")
                    checkIfUserIsLoggedIn(view: AnyView(SettingsViewCollectionPoint()), context: context)
                    navigate = true
                    print("navigate:", navigate)
                }) {
                    Image(systemName: "gear")
                },
                trailing: Button(action: {
//                    checkIfUserIsLoggedIn(view: AnyView(SettingsViewCollectionPoint()), context: context)
//                    showSheet = true
                }) {
                    Image(systemName: "barcode")
                }
                    
            )
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
    }
    
//    func fetchReceivingUsers() {
//        cloudKitManager.fetchReceivingUsers { result in
//            switch result {
//            case .success(let users):
//                print("Usuários encontrados: \(users.count)")
//                users.forEach { user in
//                    print("Usuário: \(user.name), Email: \(user.email)")
//                }
//                
//                // Atualiza a lista de receivingUsers com os usuários recebidos
//                DispatchQueue.main.async {
//                    self.receivingUsers = users
//                }
//                
//            case .failure(let error):
//                print("Erro ao buscar usuários: \(error.localizedDescription)")
//            }
//        }
//    }

    
//    var filteredOrders: [Order] {
//        orders.filter { order in
//            let isCompleted = selectedSegment == 1
//            return isCompleted ? order.status == .pending : order.status != .delivered
//        }
//    }
    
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
    
    func fetchOrders() {
        guard let userID = receivingUser.first?.id else {
            print("Erro: User ID não encontrado.")
            return
        }
        
        cloudKitManager.fetchOrdersReceivingUser(byUserID: userID) { result in
            switch result {
            case .success(let orders):
                DispatchQueue.main.async {
                    self.orders = orders.filter { order in
                        print("Recebedor do pedido: \(order.receiver), User ID: \(userID)")
                        print("id fetch: \(order.id)")
                        return order.receiver == userID
                    }
                }
            case .failure(let error):
                print("Erro ao buscar pedidos: \(error.localizedDescription)")
            }
        }

    }


//    // Método auxiliar para buscar pedidos com o ID correto
//    private func fetchOrdersWithUserId(_ userId: String) {
//        print("Buscando pedidos para o User ID: \(userId)")
//        
//        cloudKitManager.fetchOrdersReceivingUser(byUserID: userId) { result in
//            switch result {
//            case .success(let fetchedOrders):
//                DispatchQueue.main.async {
//                    // Filtra os pedidos para garantir que pertencem ao usuário logado
//                    self.orders = fetchedOrders.filter { $0.receiver == userId }
//                    print("Pedidos carregados para o usuário \(userId): \(self.orders)")
//                }
//            case .failure(let error):
//                print("Erro ao buscar pedidos: \(error.localizedDescription)")
//            }
//        }
//    }


    func checkIfUserIsLoggedIn(view: AnyView, context: ModelContext) {
        do {
            let users = try context.fetch(FetchDescriptor<ReceivingUser>())
            
            if let user = users.first {
                        print("Usuário já está logado com o ID: \(user.id)")
                        router.add(destination: view)
                        print("encaminhando para a pafina desejada")
                    } else {
                        print("encaminhando para a pagina de login")
                        router.add(destination: AnyView(LoginView()))
                    }
        } catch {
            print("Erro ao buscar usuários: \(error.localizedDescription)")
            router.add(destination: AnyView(LoginView())) // Garante fallback para a tela de login
        }

    }
}

