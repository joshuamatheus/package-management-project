import SwiftUI
import DesignSystem_Final
import SwiftData

struct SettingsViewBuyingUser: View {
    
    @Environment(\.modelContext) private var context: ModelContext
    @EnvironmentObject var router: Router
    @State private var notificationsEnabled: Bool = false
    @State private var navigate = false
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var currentUsername: String = ""
    @State private var currentEmail: String = ""
    @Query var buyingUser: [BuyingUser]
    let iconWidth = GlobalVariables.screenWidth * 0.08
    
    var body: some View {
       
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
                    .background(Color.white)
                    .onTapGesture {
                        router.add(destination: AnyView(MyProfileBuyingUserView()))
                        navigate = true
                    }
                
                    HStack(spacing: 16) {
                        Image(systemName: "creditcard.fill")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)
                        
                        Text("Método de pagamento")
                            .font(Tipografias.shared.body)
                        
                        Spacer()
                        
                            Image(systemName: "chevron.right")
                            .font(Tipografias.shared.subHeadlineBold)
                            .foregroundColor(Color(Cores.tertiaryLabel.color))
                    }
                    .background(Color.white)
                    .onTapGesture {
                        router.add(destination: AnyView(ApplePayView()))
                        navigate = true
                    }
                
                
                    HStack(spacing: 16) {
                        Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                            .font(.body)
                            .frame(width: iconWidth, height: iconWidth)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(7)

                        Text("Histórico de pedidos")
                            .font(Tipografias.shared.body)
                        
                        Spacer()
                        
                            Image(systemName: "chevron.right")
                            .font(Tipografias.shared.subHeadlineBold)
                            .foregroundColor(Color(Cores.tertiaryLabel.color))

                    }
                    .background(Color.white)
                    .onTapGesture {
                        router.add(destination: AnyView(OrdesHistoryBuyingUser()))
                        navigate = true
                    }
                
                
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
                .background(Color.white)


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
                    .background(Color.white)
                    .onTapGesture {
                        router.add(destination: AnyView(SupportView()))
                        navigate = true
                    }
                
            }
            
            Section {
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
        .navigationTitle("Ajustes")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
        .toolbar {
                // Botão de voltar personalizado
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        router.goBack()
//                        navigate = true
                    }) {
                        HStack {
                            Image(systemName: "chevron.backward")
                            Text("Pedidos")
                        }
                    }
                }
            }
            .transition(.move(edge: .leading)) 
//        .navigationBarItems(leading: Button(action: {
//            router.goBack()
//            navigate = true
//
//        }) {
//            Image(systemName: "chevron.backward")
//            Text("Pedidos")
//        })
    }
    
    func logOut() {
        if let currentUser = buyingUser.first {

            context.delete(currentUser)
            try? context.save()
            
            print("Usuário deslogado com sucesso!")
            router.goToRoot()
        }
    }
}


