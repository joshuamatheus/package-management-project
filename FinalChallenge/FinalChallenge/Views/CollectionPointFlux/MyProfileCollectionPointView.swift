import SwiftUI
import CloudKit
import SwiftData

struct MyProfileCollectionPointView: View {
    
    @Environment(\.modelContext) private var context: ModelContext
    
    @EnvironmentObject var router: Router
    @State private var userFullName: String = ""
    @State private var currentUsername: String = ""
    @State private var birthDate: Date = Date.now
    @State private var currentPhone: String = ""
    @State private var currentCPF: String = ""
    @State private var currentPassword: String = ""
    @State private var isExpanded: Bool = false
    @State private var currentEmail: String = ""
    @State private var navigate: Bool = false
    @StateObject private var cloudKitManager = CloudKitManager()
    @Query var receivingUser: [ReceivingUser]
    
    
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
                    ProfileRow(label: "CPF", value:  $currentCPF)
                   
                }
//                Section() {
//                    
//                    ProfileRow(label: "Usuário", value: $currentEmail)
//                    ProfileRow(label: "Senha", value: $currentPassword, isSecure: true)
//                }
                
               
                
            }
        }
        .onAppear {
            if let id = receivingUser.first?.id {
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
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }

    }
    
    private func fetchUserProfile(by userId: String) {
        cloudKitManager.fetchReceivingUserByRecordID(userId: userId) { result in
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
