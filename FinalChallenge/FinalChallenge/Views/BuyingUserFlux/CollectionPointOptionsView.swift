import SwiftUI
import DesignSystem_Final

struct CollectionPointOptionsView: View {
    
    @Environment(\.modelContext) var modelContext
    @EnvironmentObject var router: Router
    
    @State private var navigate = false
    @StateObject private var viewModel = CollectionPointOptionsViewModel()
    @StateObject private var cloudKitManager = CloudKitManager()
    
    @State private var addressText: String = "Buscando por localização..."
    @State private var availableCollectionPoints: [CollectionPoint] = []
    @State private var selectedCardID: String? = nil
    @State private var showLocationSheet: Bool = false
    @State private var manualAddress: String? = nil
    @State var order: Order
    
    
    var body: some View {
        ScrollView {
            ZStack {
                GlobalVariables.defaultsecondarybackgroundColor
                    .ignoresSafeArea()
                
                VStack(alignment: .center, spacing: 8) {
                   
                    AddressHeaderView(
                        addressText: $addressText,
                        onEditAddress: { showLocationSheet = true }
                    )
                    .padding(.vertical, 16)
                    
                    CollectionPointListView(
                        collectionPoints: availableCollectionPoints,
                        selectedCardID: $selectedCardID, order: $order
                    )
                    .padding(.horizontal, 16)
                }
            }
        }
        .sheet(isPresented: $showLocationSheet) {
            EditMyAdressSheet(
                manualAddress: $manualAddress,
                onSave: { updatedAddress in
                    self.manualAddress = updatedAddress
                    self.addressText = updatedAddress
                },
                onUseCurrentLocation: {
                    manualAddress = nil
                    Task {
                        await viewModel.requestLocation()
                    }
                }
            )
        }
        .background(GlobalVariables.defaultsecondarybackgroundColor)
        .onAppear {
            fetchInitialData()
        }
        .onChange(of: viewModel.shortFormattedAdress) { newAddress in
            if manualAddress == nil {
                addressText = newAddress ?? "Erro ao obter localização"
            }
        }
        .navigationTitle("Local de entrega")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarItems(
            leading: NavigationBackButton(action: {
                router.goBack()
                navigate = true
            }),
            trailing: ConfirmButton(action: {
                cloudKitManager.saveOrder(order: order) { result in
                    switch result {
                    case .success(let savedOrder):
                        print("Pedido salvo com sucesso: \(savedOrder)")
                        DispatchQueue.main.async {
                            router.goBack()
                            router.goBack()
                            navigate = true
                        }
                    case .failure(let error):
                        print("Erro ao salvar o pedido: \(error.localizedDescription)")
                    }
                }
            })
        )
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
        .navigationBarBackButtonHidden(true)
        .layoutPriority(1)
    }
    
    
    private var addressHeaderView: some View {
        HStack(alignment: .center) {
            Text(addressText)
                .bold()
                .multilineTextAlignment(.center)
                .lineLimit(nil)
            Button(action: {
                
                showLocationSheet = true
                
            }) {
                Image(systemName: "square.and.pencil")
                    .foregroundColor(.accentColor)
            }
        }
        
    }
    
    private func fetchInitialData() {
        Task {
            await viewModel.requestLocation()
        }
        Task {
            await cloudKitManager.fetchCollectionPoints { result in
                switch result {
                case .success(let points):
                    DispatchQueue.main.async {
                        self.availableCollectionPoints = points
                    }
                case .failure(let error):
                    print("Erro ao buscar pontos de coleta: \(error.localizedDescription)")
                }
            }
        }
    }
    
}


struct CollectionPointListView: View {
    let collectionPoints: [CollectionPoint]
    @Binding var selectedCardID: String?
    @Binding var order: Order
    
    var body: some View {
        ForEach(collectionPoints, id: \.pointID) { collectionPoint in
            CollectionPointCard(
                collectionPoint: collectionPoint,
                isSelected: selectedCardID == collectionPoint.pointID,
                onSelect: {
                    selectedCardID = collectionPoint.pointID
                    order.receiver = collectionPoint.associatedReceiver
                }
            )
//            .onTapGesture {
//                selectedCardID = collectionPoint.pointID
//            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
    }
}

struct ConfirmButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("Confirmar")
                .lineLimit(1)
                .frame(maxWidth: 100)
        }
    }
}

struct NavigationBackButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16))
                Text("Nova Solicitação")
                    .lineLimit(1)
            }
            .frame(maxWidth: 100)
        }
    }
}


struct AddressHeaderView: View {
    @Binding var addressText: String
    var onEditAddress: () -> Void
    
    var body: some View {
        HStack(alignment: .center) {
            Text(addressText)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
            Button(action: onEditAddress) {
                Image(systemName: "square.and.pencil")
                    .foregroundColor(.accentColor)
            }
        }
    }
}


//struct CollectionPointOptionsView_Previews: PreviewProvider {
//    static var previews: some View {
//        CollectionPointOptionsView()
//    }
//}
//
