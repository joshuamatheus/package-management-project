import SwiftUI
import DesignSystem_Final
import SwiftData

struct NewSolicitationView: View {
    
    @EnvironmentObject var router: Router
    @State var objectName: String = ""
    @State var notes: String = ""
    @State public var selectedSize: ObjectSize? = nil
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var order: Order?
    @State var navigate: Bool = false
    @Query var buyingUser: [BuyingUser]
    

    private var isFormValid: Bool {
        !objectName.isEmpty && (selectedSize != nil)
    }
    
    var body: some View {
        ZStack{
            Color(.systemGroupedBackground)
                            .edgesIgnoringSafeArea(.all)
            VStack {
                Form {
                    Section(header: Text("INFORMAÇÕES DO PEDIDO")) {
                        HStack {
                            Text("Nome do Objeto:")
                            TextField("Exemplo: eletrônicos", text: $objectName)
                        }
                        HStack{
                            Text("Observações:")
                            TextField("Exemplo: Objeto frágil", text: $notes)
                        }
                    }
                    
                }
                .frame(maxHeight: 130)
                
                HStack {
                    Text("DIMENSÕES DO PACOTE")
                        .font(Tipografias.shared.footnote)
                        .foregroundColor(Color.gray)
                        .frame(alignment: .leading)
                        .padding(.leading, 32)
                        .padding(.top, 32)
                    
                    Spacer()
                }
                
                HStack(spacing: 24) {
                    ObjectCardView(objectSize: .smallSize,
                                   isSelected: selectedSize == .smallSize,
                                   onSelect: { selectedSize = $0 }
                    )
                    ObjectCardView(objectSize: .mediumSize,
                                   isSelected: selectedSize == .mediumSize,
                                   onSelect: { selectedSize = $0 }
                    )
                    ObjectCardView(objectSize: .largeSize,
                                   isSelected: selectedSize == .largeSize,
                                   onSelect: { selectedSize = $0 }
                    )
                }
                .padding(.top, 8)
                .frame(alignment: .center)
                .background(Color.clear)
                
                Spacer()
                
            }
            .onAppear(){
                if let id = buyingUser.first?.id {
                    fetchUserProfile(by: id)
                }
            }
            .background(Color.clear)
            .navigationTitle("Nova Solicitação")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button(action: {
                router.goBack()
                navigate = true
            }) {
                Image(systemName: "chevron.backward")
                Text("Pedidos")
            }, trailing: Button(action: {
                if let selectedSize = selectedSize {
                    print("selectedSize:", selectedSize)
                    let userID = buyingUser.first?.id
                    print(userID)
                    cloudKitManager.fetchBuyingUserByRecordID(userId: userID ?? "") { result in
                        switch result {
                        case .success(let buyer):
                            let newOrder = Order(
                                objectName: objectName,
                                orderDate: Date(),
                                buyer: buyer,
                                receiver: nil,
                                orderCollectionPoint: nil,
                                totalAmount: 0.0,
                                paymentMethod: "",
                                status: .pending,
                                trackingNumber: nil,
                                deliveryAddress: "",
                                latitude: 0.0,
                                longitude: 0.0,
                                size: selectedSize.sizeDescription,
                                notes: notes
                            )
                            print("sucesso")
                            DispatchQueue.main.async {
                                router.add(destination: AnyView(CollectionPointOptionsView(order: newOrder)))
                                navigate = true
                            }
                        case .failure(let error):
                            print("Erro ao buscar o comprador: \(error.localizedDescription)")
                        }
                    }
                }
                
            }) {
                Text("Próximo")
                    .foregroundColor(isFormValid ? .accentColor : .gray)
            }
            .disabled(!isFormValid))
            .navigationDestination(for: RouterData.self) { data in
                data.view
            }
            .navigationBarBackButtonHidden(true)
            
        }
    }
    
    private func fetchUserProfile(by userId: String) {
        cloudKitManager.fetchUserById(userId: userId) { result in
            switch result {
            case .success(let buyer):
                let newOrder = Order(
                    objectName: objectName,
                    orderDate: Date(),
                    buyer: buyer,
                    receiver: nil,
                    orderCollectionPoint: nil,
                    totalAmount: 0.0,
                    paymentMethod: "",
                    status: .pending,
                    trackingNumber: nil,
                    deliveryAddress: "",
                    latitude: 0.0,
                    longitude: 0.0,
                    size: selectedSize?.sizeDescription ?? " ",
                    notes: notes
                )
                print("sucesso")
            case .failure(let error):
                print("Erro ao buscar o comprador: \(error.localizedDescription)")
            }
        }
    }
}

struct ObjectCardView: View {
    
    var objectSize: ObjectSize
    var isSelected: Bool
    var onSelect: (ObjectSize) -> Void
    
    var body: some View {
        VStack{
            
            VStack {
                Image(systemName: objectSize.image)
                    .foregroundColor(.black)
                    .font(.system(size: objectSize.imageSize))
            }
            .frame(width: 0.25 * GlobalVariables.screenWidth, height: 0.25 * GlobalVariables.screenWidth)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(GlobalVariables.defaultprimarybackgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? Color.accentColor : GlobalVariables.defaultsecondarybackgroundColor , lineWidth: 2)
                    )
            )
            .onTapGesture {
                onSelect(objectSize)
                
            }
            
            Text(objectSize.title)
                .font(.headline)
                .foregroundColor(.black)
            
            Text(objectSize.sizeDescription)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}




enum ObjectSize {
    case smallSize
    case mediumSize
    case largeSize
    
    var title: String {
        switch self {
        case .smallSize:
            return "Pequeno"
        case .mediumSize:
            return "Médio"
        case .largeSize:
            return "Grande"
        }
    }
    
    var sizeDescription: String {
        switch self {
        case .smallSize:
            return "até 50 cm"
        case .mediumSize:
            return "até 100 cm"
        case .largeSize:
            return "até 150 cm"
        }
    }
    
    var image: String {
        return "shippingbox.fill"
    }
    
    var imageSize: CGFloat {
        switch self {
        case .smallSize:
            return 24
        case .mediumSize:
            return 40
        case .largeSize:
            return 60
        }
    }
    
}

