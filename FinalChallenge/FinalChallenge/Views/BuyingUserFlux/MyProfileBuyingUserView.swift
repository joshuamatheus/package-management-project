import SwiftUI
import CloudKit
import SwiftData

struct MyProfileBuyingUserView: View {
    
    @Environment(\.modelContext) private var context: ModelContext
    @EnvironmentObject var router: Router
    @State private var currentUsername: String = ""
    @State private var birthDate: Date = Date.now
    @State private var currentPhone: String = ""
    @State private var currentCPF: String = ""
    @State private var currentPassword: String = ""
    @State private var isExpanded: Bool = false
    @State private var currentEmail: String = ""
    @State private var navigate: Bool = false
    @StateObject private var cloudKitManager = CloudKitManager()
    @Query var buyingUser: [BuyingUser]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }
    
    var body: some View {
        ZStack{
            Form {
                Section {
                    ProfileRow(label: "Nome", value: $currentUsername)
                    ProfileRow(label: "E-mail", value: $currentEmail)
                    ProfileRow(label: "Senha", value: $currentPassword, isSecure: true)
                    ProfileRow(label: "Telefone", value: $currentPhone)
                    ProfileRow(label: "CPF", value: $currentCPF)
                }
            }
        }
        .onAppear {
            if let id = buyingUser.first?.id {
                print("ID meu perfil: \(id)")
                fetchUserProfile(by: id)
            }
        }
        .navigationTitle("Meu Perfil")
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarItems(leading: Button(action: {
            router.goBack()
            navigate = true
        }) {
            Image(systemName: "chevron.backward")
            Text("Ajustes")
        }, trailing: Button(action: {
            //inserir lógica de edição aqui
        }) {
            Text("Editar")
                .foregroundColor(.accentColor)
        })
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
    }
    
    private func fetchUserProfile(by userId: String) {
        cloudKitManager.fetchUserById(userId: userId) { result in
            switch result {
            case .success(let user):
                currentUsername = user.name
                currentEmail = user.email
                currentPhone = user.phone
                currentCPF = user.CPF
                currentPassword = user.password
                print("Usuário encontrado: \(user.name), Email: \(user.email)")
            case .failure(let error):
                print("Erro ao buscar o usuário: \(error.localizedDescription)")
            }
        }
    }
}

