import SwiftUI
import SwiftData
import _AuthenticationServices_SwiftUI
import DesignSystem_Final

struct CreateAccountBuyingUserView: View {
    
    @Environment(\.modelContext) var context
    @EnvironmentObject var router: Router
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var navigate = false
    @State private var fullName: String = ""
    @State private var password: String = ""
    @State private var termsAndConditionAgreed: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @StateObject private var userService = UserService()
    
    private var isFormValid: Bool {
        !fullName.isEmpty && !userService.phoneInput.isEmpty && !userService.cpfInput.isEmpty && !userService.emailInput.isEmpty && termsAndConditionAgreed
    }
    
    var body: some View {
        ZStack{
            VStack(alignment: .leading) {
                
                Form {
                    
                    Section(header: Text("Dados Pessoais")
                        .font(Tipografias.shared.headline)
                        .textCase(nil)
                        .foregroundStyle(.black))
                    {}
                    
                    Section(header:
                                Text("Nome completo")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            TextField("", text: $fullName)
                        }
                        .listSectionSeparator(.hidden)
                       

                    Section(header:
                                Text("Celular")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            TextField("", text: $userService.phoneInput)
                                .keyboardType(.numberPad)
                                .onChange(of: userService.phoneInput) {newValue in
                                    userService.formatPhoneInput(newValue)
                                }
                        }
                        .listSectionSeparator(.hidden)
                    
                    
                    Section(header:
                                Text("CPF")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            TextField("", text: $userService.cpfInput)
                                .keyboardType(.numberPad)
                                .onChange(of: userService.cpfInput) {newValue in userService.formarCPFInput(newValue)
                                }
                            
                        }
                        .listSectionSeparator(.hidden)
                    

                    Section(header:
                                Text("E-mail")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            TextField("", text: $userService.emailInput)
                                .autocapitalization(.none)
                                .onChange(of: userService.emailInput) { newValue in
                                    userService.validadeEmailInput(newValue)
                                }
                        }
                        .listSectionSeparator(.hidden)
                    
                    
                    Section(header:
                                Text("Senha")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            SecureField("", text: $password)
                        }
                        .listSectionSeparator(.hidden)
                    
                    
                    HStack(alignment: .top) {
                        Image(systemName: termsAndConditionAgreed ? "checkmark.square.fill" : "square")
                            .foregroundColor(.accentColor)
                            .font(.system(size: 20))
                            .onTapGesture {
                                termsAndConditionAgreed.toggle()
                            }

                        
                        Text("Confirmo que li e aceito os termos e condições de uso.")
                            .font(Tipografias.shared.callout)
                            .textCase(nil)
                            .foregroundStyle(.black)

                    }
                    .listRowBackground(Color.clear)
                    
                }
                
                
            }
        }
        .navigationTitle("Criar Conta")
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
            Text("Login")
        },trailing: Button(action: {
            
            if !userService.validateCPF() {
                alertMessage = "O CPF informado é inválido."
                showAlert = true
                
            } else if !userService.validatePhone() {
                alertMessage = "O número de celular informado é inválido."
                showAlert = true
                
            } else if !userService.validateEmail() {
                alertMessage = "O e-mail informado é inválido."
                showAlert = true
                
            } else {
                userService.isEmailRegistered(email: userService.emailInput) { isRegistered in
                    DispatchQueue.main.async {
                        if isRegistered {
                            alertMessage = "Este e-mail já está cadastrado."
                            showAlert = true
                        } else {
                            let address = Address(
                                street: "Rua",
                                number: "123",
                                neighbourhood: "Bairro",
                                complement: "Sem complemento",
                                city: "Cidade",
                                state: "Estado",
                                postalCode: "00000",
                            country: "Brasil"
                            )
                            
                            let newUser = BuyingUser (
                                CPF: userService.cpfInput,
                                name: fullName,
                                address: address,
                                phone: userService.phoneInput,
                                email: userService.emailInput,
                                password: password,
                                latitude: 0.0,
                                longitude: 0.0,
                                identifyVerified: false,
                                preferredPickupLocation: nil,
                                paymentMethod: "Cartão",
                                notificationsEnabled: true,
                                buyingUsercurrentOrders: []
                            )
                            
                            userService.saveBuyingUserInCloud(user: newUser) { result in
                                switch result {
                                case .success(let savedRecord):
                                    cloudKitManager.fetchBuyingUserByRecordID(userId: savedRecord.recordID.recordName){ result in
                                        switch result {
                                        case .success(let user):
                                            userService.saveBuyingUserLocally(user: user, context: context)
                                            print("resultado: \(user.id)")
                                        case .failure(let error):
                                            print("Erro ao salvar usuário no iCloud: \(error)")
                                            
                                        }
                                    }
                                    
                                    print("Usuário BuyingUser salvo no iCloud com sucesso.")
                                    router.goBack()
                                    router.goBack()
                                    navigate = true
                                case .failure(let error):
                                    alertMessage = "Algo deu errado ao salvar o usuário no banco de dados."
                                    print("Erro ao salvar no iCloud: \(error.localizedDescription)")
                                    showAlert = true
                                }
                            }
                        }
                    }
                }
            }
        } ){
            Text("Pronto")
                .foregroundColor(isFormValid ? .accentColor : .gray)
        }
            .disabled(!isFormValid))
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Erro de Validação"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Entendido"))
            )
        }
    }
}
