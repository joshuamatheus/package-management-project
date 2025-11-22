import SwiftUI
import _AuthenticationServices_SwiftUI
import SwiftData
import CloudKit
import DesignSystem_Final

struct LoginView: View {
    
  //  @Query var users: [BuyingUser]
    @Environment(\.modelContext) private var context
    @EnvironmentObject var router: Router
    @EnvironmentObject var profileType: ProfileType
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var navigate = false
    @State private var fullName: PersonNameComponents?
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @Query var buyingUser: [BuyingUser]
   // let savedUserId = UserDefaults.standard.string(forKey: "appleUserId")
    var formHeiht = GlobalVariables.screenHeight * 0.25
    
    var body: some View {
        ZStack {
           Color(.systemGroupedBackground)
               .edgesIgnoringSafeArea(.all)
           VStack(alignment: .leading, spacing: 8){
               Form {
                   
                   SignInRow(label: "E-mail", value: $email)
                   
                   SignInRow(label: "Senha", value: $password, isSecure: true)
                   
               }
               .frame(maxHeight: formHeiht)
               .scrollDisabled(true)
               
               Button(action: {

                   if let selectedProfile = profileType.selectedProfileType {
                       switch profileType.selectedProfileType! {
                       case .comprador:
                           cloudKitManager.fetchBuyingUsers { result in
                               switch result {
                               case .success(let users):
                                   if let matchingUser = users.first(where: { $0.email == email && $0.password == password }) {
                                       print("Login bem-sucedido para o usuário: \(matchingUser.name)")
                                       print("ID do usuario: \(matchingUser.id)")
                                       
                                       let localUser = BuyingUser(
                                        CPF: matchingUser.CPF,
                                        name: matchingUser.name,
                                        address: matchingUser.address ?? Address(street: "", number: "", neighbourhood: "", complement: " ", city: "", state: "", postalCode: "", country: ""),
                                        phone: matchingUser.phone,
                                        email: matchingUser.email,
                                        password: matchingUser.password,
                                        latitude: matchingUser.latitude,
                                        longitude: matchingUser.longitude,
                                        identifyVerified: matchingUser.identifyVerified,
                                        preferredPickupLocation: matchingUser.preferredPickupLocation,
                                        paymentMethod: matchingUser.paymentMethod,
                                        notificationsEnabled: matchingUser.notificationsEnabled,
                                        buyingUsercurrentOrders: matchingUser.buyingUserCurrentOrders
                                       )
                                       
                                       do {
                                           localUser.id = matchingUser.id
                                           context.insert(localUser)
                                           try context.save()
                                           print("Usuário salvo localmente com sucesso no SwiftData.")
                                       } catch {
                                           print("Erro ao salvar usuário localmente: \(error.localizedDescription)")
                                       }

                                       router.goBack()
                                       navigate = true
                                   } else {
                                    
                                       users.forEach { user in
                                           print("iCloud email: \(user.email), iCloud password: \(user.password)")
                                       }
                                       
                                       alertMessage = "Email ou senha incorretos."
                                       showAlert = true
                                   }
                               case .failure(let error):
                                   print("Erro ao buscar usuários no iCloud: \(error.localizedDescription)")
                               }
                           }
                           
                       case .pontoColeta:
                           cloudKitManager.fetchReceivingUsers { result in
                               switch result {
                               case .success(let users):
                                   print("ele identificou que é um caso de ponto de coleta")
                                   print("email identificado", email)
                                   print("senha identificada", password)
                                   
                                   
                                   if let matchingUser = users.first(where: { $0.email == email && $0.password == password }) {
                                       print("Login bem-sucedido para o usuário: \(matchingUser.name)")
                                       
                                       let localUser = ReceivingUser(
                                        CPF: matchingUser.CPF,
                                        name: matchingUser.name,
                                        address: matchingUser.address,
                                        collectionPoint: matchingUser.collectionPoint,
                                        phone: matchingUser.phone,
                                        email: matchingUser.email,
                                        password: matchingUser.password,
                                        mediumRate: matchingUser.mediumRate,
//                                        mediumRate: matchingUser.mediumRate,
                                        storageCapacity: matchingUser.storageCapacity,
                                        recievedPackagesHistory: matchingUser.recievedPackagesHistory,
                                        receivingUserCurrentOrders: matchingUser.receivingUserCurrentOrders,
                                        reviewsReceived: matchingUser.reviewsReceived
                                       )
                                       
                                       do {
                                           localUser.id = matchingUser.id
                                           context.insert(localUser)
                                           try context.save()
                                           
                                           print("Usuário salvo localmente com sucesso no SwiftData.")
                                       } catch {
                                           print("Erro ao salvar usuário localmente: \(error.localizedDescription)")
                                       }
                                       
                                       router.goBack()
                                       navigate = true
                                   } else {
                                    
                                       users.forEach { user in
                                           print("iCloud email: \(user.email), iCloud password: \(user.password)")
                                       }
                                       
                                       alertMessage = "Email ou senha incorretos."
                                       showAlert = true
                                   }
                               case .failure(let error):
                                   print("Erro ao buscar usuários no iCloud: \(error.localizedDescription)")
                               }
                           }
                       }
                   }
                   
                   


                   
               }) {
                   Text("Entrar")
                       .font(Tipografias.shared.headline)
                       .foregroundColor(.white)
                       .frame(maxWidth: .infinity, minHeight: 48)
                       .background(Color.accentColor)
                       .cornerRadius(6)
               }
               .padding(.horizontal)
               .padding(.bottom)
               
               HStack {
                   Divider()
                       .frame(width: 150, height: 1)
                       .background(Color.gray)
                   Text("ou")
                       .foregroundColor(.gray)
                       .padding(.horizontal, 8)
                   Divider()
                       .frame(width: 150, height: 1)
                       .background(Color.gray)
               }
               .padding(.horizontal, 16)
               
               HStack {
                   Spacer()
                   Button(action: {
                       
                       if let selectedProfile = profileType.selectedProfileType {
                           switch profileType.selectedProfileType! {
                           case .comprador:
                               router.add(destination: AnyView(CreateAccountBuyingUserView()))
                               navigate = true
                           case .pontoColeta:
                               router.add(destination: AnyView(CreateAccountCollectionPointUserView()))
                               navigate = true
                           }
                       }
                   
                   }) {
                       Text("Criar uma conta")
                           .foregroundColor(.accentColor)
                   }
                   .allowsHitTesting(true)
                   Spacer()
               }
            
               Spacer()
               
           }
       }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Erro de Validação"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Entendido"))
            )
        }
       .navigationTitle("Login")
       .navigationBarTitleDisplayMode(.inline)
       .navigationBarItems(leading: Button(action: {
           
           router.goBack()
           navigate = true
           print("tocou em pedidos")

       }) {
           Image(systemName: "arrow.left")
           Text("Pedidos")
       })
       .navigationBarBackButtonHidden(true)
//       .navigationDestination(isPresented: $navigate) {
//           router.currentDestination
//       }
       .navigationDestination(for: RouterData.self) { data in
           data.view
       }
    }
    
    
//     func saveUserInformation(userId: String, email: String?, fullName: PersonNameComponents?) {
//         let user = BuyingUser(
//             CPF: "000.000.000-00",
//             name: "\(fullName?.givenName ?? "") \(fullName?.familyName ?? "")",
//             adress: Address(street: "", number: "", neighbourhood: " ", complement: "", city: "", state: "", postalCode: "", country: ""),
//             phone: "(00)0000-0000",
//             email: email ?? "noemail@example.com",
//             password: "defaultPassword",
//             latitude: 0.0,
//             longitude: 0.0,
//             identifyVerified: false,
//             preferredPickupLocation: nil,
//             paymentMethod: " ",
//             /*orderHistory: [],*/
//             notificationsEnabled: true,
//             buyingUsercurrentOrders: []
// //            favoriteReceivers: nil,
// //            buyingUsercurrentOrders: []
//         )

//         UserDefaults.standard.set(userId, forKey: "appleUserId")
        
//         cloudKitManager.saveBuyingUser(user: user, userID: user.id) { result in
//             switch result {
//             case .success:
//                 print("Usuário salvo com sucesso.")
//             case .failure(let error):
//                 print("Erro ao salvar usuário: \(error.localizedDescription)")
//             }
//         }
//     }
}

#Preview {
    LoginView()
}
