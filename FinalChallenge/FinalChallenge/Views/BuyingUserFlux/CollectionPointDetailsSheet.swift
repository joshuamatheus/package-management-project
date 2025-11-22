import SwiftUI
import DesignSystem_Final
import CloudKit

struct CollectionPointDetailsSheet: View {
    
    @Environment(\.dismiss) var dismiss
    @StateObject var cloudKitManager = CloudKitManager()
    let collectionPoint: CollectionPoint
    let imageName: String = "casa-rosada"
    let phoneLabel: String = "Ligar"
    let messageLabel: String = "Mensagem"
    let favoriteLabel: String = "Favoritar"
    var allReceivingUsers: [ReceivingUser] = []
    @State var alertMessage: String = ""
    @State var address: Address?
    @State var addressToShow: String = """
    Falha ao buscar endereço
    """
    @State var rating: Double
    @State var showAlert: Bool = false
    @State var numberOfReviews: Int?
    @State var reviewsArray: [Review]?
    @State var mediumRate: Double?
    
    var body: some View {
        
        ZStack {
            GlobalVariables.defaultsecondarybackgroundColor
            VStack {
                
                HeaderDetails()
                
                Divider()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Imagem
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 200)
                            .padding(.horizontal, 16)
                            .clipped()
                        
                        // Adiciona os botões com a nova View
                        ActionButtonsView(
                            phoneLabel: phoneLabel,
                            messageLabel: messageLabel,
                            favoriteLabel: favoriteLabel
                        )
                        
                        // Detalhes
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Detalhes")
                                .font(.title2).bold()
                            
                            detailSection(title: "Horários", content: collectionPoint.operatingHours ?? "Horário não disponível")
                            detailSection(title: "Endereço", content: addressToShow)
                        }
                        .padding(.horizontal)
                        
                        ReviewSubView(rating: mediumRate ?? 0.0,
                                      numberOfReviews: numberOfReviews ?? 0,
                                      array: [])
                        
                                               
                    }
                    .padding(.vertical)
                }
                .navigationTitle("Detalhes")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear{
                    Task {
                       await address = collectionPoint.address
                       await findReceivingUser()
                    }
                }
            }
        }
    }
    
    // Seção de detalhes reutilizável
    func detailSection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundColor(.gray)
            Text(content)
                .font(.body)
                .foregroundColor(.black)
        }
        .padding(8)
        .background(GlobalVariables.defaultprimarybackgroundColor)
    }
    
    func findReceivingUser() {
        
        cloudKitManager.fetchReceivingUsers { result in
            switch result {
            case .success(let users):
                
                
                if let matchingUser = users.first(where: { $0.id == collectionPoint.associatedReceiver}) {
                    print("Usuário recebedor identificado: \(matchingUser.name)")
                    
                    let localUser = ReceivingUser(
                        CPF: matchingUser.CPF,
                        name: matchingUser.name,
                        address: matchingUser.address,
                        collectionPoint: matchingUser.collectionPoint,
                        phone: matchingUser.phone,
                        email: matchingUser.email,
                        password: matchingUser.password,
                        mediumRate: matchingUser.mediumRate,
                        storageCapacity: matchingUser.storageCapacity,
                        recievedPackagesHistory: matchingUser.recievedPackagesHistory,
                        receivingUserCurrentOrders: matchingUser.receivingUserCurrentOrders,
                        reviewsReceived: matchingUser.reviewsReceived
                    )
                    
                    do {
                        addressToShow = """
                                        \(address?.street)
                                        \(address?.number)
                                        \(address?.neighbourhood)
                                        \(address?.city)
                                        """
                        numberOfReviews = matchingUser.reviewsReceived.count
                        reviewsArray = matchingUser.reviewsReceived
                        mediumRate = matchingUser.mediumRate
                        
                        print("Dados do usuário carregados com sucesso.")
                    } catch {
                        print("Erro ao buscar endereço do usuário")
                    }
                    
                } else {
                    
                    users.forEach { user in
                        print("iCloud email: \(user.email), iCloud password: \(user.password)")
                    }
                    
                    alertMessage = "Usuário correspondente não identificado."
                    showAlert = true
                }
                
                
            case .failure(_):
                print("falha no cloudKitManager.fetchReceivingUsers")
            }
            
        }
        
    }
}

struct HeaderDetails: View {
    
   // var action: Void
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            // Barra de Cabeçalho
            HStack {
                Text(" ")
                Spacer()
                Text("Detalhes")
                    .font(.headline)
                Spacer()
                Button (action: {
                    //inserir dismiss aqui
                }){
                  Text("Ok")
                }
                .foregroundColor(Color(Cores.primaryAccent.color))
            }
            .padding()
            .background(Color.white)
        }
    }
}


//
//    func getRatingForReceiver(from collectionPoint: CollectionPoint) -> Double {
//
//        guard let receiverID = collectionPoint.associatedReceiver,
//              let receiver = findReceivingUser else {
//            return 0.0
//        }
//        return receiver.mediumRate
//    }
//
//    func getTotalReviewsForReceiver(from collectionPoint: CollectionPoint) -> Int {
//        guard let receiverID = collectionPoint.associatedReceiver,
//              let receiver = findReceivingUser(by: receiverID, from: allReceivingUsers) else {
//            return 0
//        }
//        return receiver.reviewsReceived.count
//    }
//
//    func getReviewCountsForReceiver(from collectionPoint: CollectionPoint) -> Int {
//        guard let receiverID = collectionPoint.associatedReceiver,
//              let receiver = findReceivingUser(by: receiverID, from: allReceivingUsers) else {
//            return 0
//        }
//        return receiver.receivingUserCurrentOrders.count
//    }
