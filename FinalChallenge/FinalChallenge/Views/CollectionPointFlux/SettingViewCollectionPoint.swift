import SwiftUI
import DesignSystem_Final
import SwiftData


struct SettingsViewCollectionPoint: View {
    
    @Environment(\.modelContext) private var context: ModelContext
    
    @EnvironmentObject var router: Router
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var notificationsEnabled: Bool = false
    @State private var automaticConfitmation: Bool = false
    @State private var currentUsername: String = ""
    @State private var currentEmail: String = ""
    @State private var navigate = false
    @Query var receivingUser: [ReceivingUser]

    
    let iconWidth = GlobalVariables.screenWidth * 0.08

    var body: some View {
        
        ZStack {
            
            List{
                Section(){
                    HStack(spacing: 16) {
                        Image(systemName: "person.fill")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Text("Meu perfil")
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(Tipografias.shared.subHeadlineBold)
                            .foregroundColor(Color(Cores.tertiaryLabel.color))
                        
                    }
                    .onTapGesture {
                        router.add(destination: AnyView(MyProfileCollectionPointView()))
                        navigate = true
                    }
                    
                    HStack(spacing: 16) {
                        Image(systemName: "house.and.flag")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Text("Meu Ponto de Coleta")
                            .font(Tipografias.shared.body)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(Tipografias.shared.subHeadlineBold)
                            .foregroundColor(Color(Cores.tertiaryLabel.color))
                    }
                    .onTapGesture {
                        router.add(destination: AnyView(MyCollectionPointView()))
                        navigate = true
                    }
                    
                    HStack(spacing: 16) {
                        Image(systemName: "questionmark.circle")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Text("Suporte")
                            .font(Tipografias.shared.body)
                        
                        Spacer()
                        
                            Image(systemName: "chevron.right")
                            .font(Tipografias.shared.subHeadlineBold)
                            .foregroundColor(Color(Cores.tertiaryLabel.color))
                    }
                    .onTapGesture {
                        router.add(destination: AnyView(SupportView()))
                        navigate = true
                    }
                    
                }
                    
                Section() {
                    
                    HStack(spacing: 16) {
                        Image(systemName: "bell.fill")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Toggle("Receber Notificações" , isOn: $notificationsEnabled)
                            .font(Tipografias.shared.body)
                            .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                        
                    }

                    HStack(spacing: 16) {
                        Image(systemName: "repeat")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Toggle("Confirmação Automática*" , isOn: $automaticConfitmation)
                            .font(Tipografias.shared.body)
                            .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                        
                    }
                }
                
                Section() {
                    HStack {
                        Text("*Configure seu ponto de coleta para aceitar as solicitações de entrega automaticamente.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .padding(.leading, 8)
                    }
                }
                .listRowBackground(Color.clear)
              //  .listRowInsets(EdgeInsets(top: -36, leading: 0, bottom: 0, trailing: 0))

                Section() {
                    
                    HStack {
                        Button(action: {
                            logOut()
                            navigate = true
                        }) {
                            Text("Sair da Minha Conta")
                                .multilineTextAlignment(/*@START_MENU_TOKEN@*/.leading/*@END_MENU_TOKEN@*/)
                                .foregroundColor(.red)
                        }
                    }
                }
                

            }
        }
//        .onAppear{
//            if let userId = UserDefaults.standard.string(forKey: "appleUserId") {
//                fetchUserProfile(by: userId)
//            } else {
//                print("UserId não encontrado no UserDefaults.")
//            }
//        }
        .navigationTitle("Ajustes")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
        .navigationBarItems(leading: Button(action: {
            router.goBack()
//            navigate = true
            
        }) {
            Image(systemName: "chevron.backward")
            Text("Pedidos")
        })
    }
    
//    private func fetchUserProfile(by userId: String) {
//        cloudKitManager.fetchUserById(userId: userId) { result in
//            switch result {
//            case .success(let user):
//                currentUsername = user.name
//                currentEmail = user.email
//                print("Usuário encontrado: \(user.name), Email: \(user.email)")
//            case .failure(let error):
//                print("Erro ao buscar o usuário: \(error.localizedDescription)")
//            }
//        }
//    }
    
    func logOut() {
        if let currentUser = receivingUser.first {

            context.delete(currentUser)
            try? context.save()
            
            print("Usuário deslogado com sucesso!")
            router.goToRoot()
        }
    }

    
}
