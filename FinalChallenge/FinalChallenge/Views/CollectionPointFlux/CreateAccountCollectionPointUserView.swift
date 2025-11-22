import SwiftUI
import DesignSystem_Final

struct CreateAccountCollectionPointUserView: View {
    @Environment(\.modelContext) var context
    @EnvironmentObject var router: Router
    @StateObject private var cloudKitManager = CloudKitManager()
    @State private var navigate = false
    @State private var fullName: String = ""
    @State private var password: String = ""
    @State private var neighbourhood: String = ""
    @State private var city: String = ""
    @State private var state: String = ""
    @State private var capacity: Int?
    @State private var termsAndConditionAgreed: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @StateObject private var userService = UserService()
    @StateObject private var viewModel = CreateAccountCollectionPointUserViewModel()
    
    private var isFormValid: Bool {
        !fullName.isEmpty && !userService.phoneInput.isEmpty && !password.isEmpty && !neighbourhood.isEmpty && !city.isEmpty && !state.isEmpty && !userService.cpfInput.isEmpty &&
        !userService.emailInput.isEmpty && termsAndConditionAgreed && !userService.streetInput.isEmpty && !userService.cepInput.isEmpty && !userService.numberInput.isEmpty
    }
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                Form {
                    Section(header: Text("Dados Pessoais")
                        .font(Tipografias.shared.headline)
                        .textCase(nil)
                        .foregroundStyle(.black)
                        .padding(.leading, -8)
                        .padding(.bottom, 0)) {}
                    
                    TextFieldSection(header: "Nome completo", text: $fullName)
                    TextFieldSection(header: "Celular", text: $userService.phoneInput, keyboardType: .numberPad) { newValue in
                        userService.formatPhoneInput(newValue)
                    }
                    TextFieldSection(header: "CPF", text: $userService.cpfInput, keyboardType: .numberPad) { newValue in
                        userService.formarCPFInput(newValue)
                    }
                    TextFieldSection(header: "E-mail", text: $userService.emailInput) { newValue in
                        userService.validadeEmailInput(newValue)
                    }
                    Section(header:
                                Text("Senha")
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)) {
                            SecureField("", text: $password)
                        }
                        .listSectionSeparator(.hidden)
                    
                    Section(header: Text("Endereço")
                        .font(Tipografias.shared.headline)
                        .textCase(nil)
                        .foregroundStyle(.black)
                        .padding(.leading, -8)
                        .padding(.bottom, 0)) {}
                    
                    TextFieldSection(header: "CEP", text: $userService.cepInput, keyboardType: .numberPad) { newValue in
                        userService.formatCEPInput(newValue)
                    }
                    TextFieldSection(header: "Rua", text: $userService.streetInput)
                    TextFieldSection(header: "Número", text: $userService.numberInput, keyboardType: .numberPad)
                    TextFieldSection(header: "Complemento", text: $userService.complement)
                    TextFieldSection(header: "Bairro", text: $neighbourhood)
                    TextFieldSection(header: "Cidade", text: $city)
                    TextFieldSection(header: "Estado", text: $state)
                   
                    
                    HStack(alignment: .center) {
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.accentColor)
                            .font(.system(size: 16))
                        Text("Enviar comprovante de endereço.")
                            .font(Tipografias.shared.callout)
                            .foregroundColor(.accentColor)
                        Spacer()
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    
                    TermsAndConditionsSection(isAgreed: $termsAndConditionAgreed)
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
        .navigationBarItems(
            leading: Button(action: {
                router.goBack()
//                navigate = true
            }) {
                Image(systemName: "chevron.backward")
                Text("Login")
            },
            trailing: Button(action: handleFormSubmission) {
                Text("Pronto")
                    .foregroundColor(isFormValid ? .accentColor : .gray)
            }
            .disabled(!isFormValid)
        )
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Erro de Validação"),
                message: Text(alertMessage),
                dismissButton: .default(Text("Entendido"))
            )
        }
    }
    
    private func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    
    private func createNewUser() {
       let address = Address(
           street: userService.streetInput,
           number: userService.numberInput,
           neighbourhood: neighbourhood,
           complement: userService.complement,
           city: city,
           state: state,
           postalCode: userService.cepInput,
           country: "Brasil"
       )
       
       viewModel.geocodeAddress(address) { coordinate in
           DispatchQueue.main.async {
               guard let coordinate = coordinate else {
                   showError("Não foi possível obter localização para o endereço fornecido.")
                   return
               }
               
               var newUser = ReceivingUser (
                   CPF: userService.cpfInput,
                   name: fullName,
                   address: address,
                   collectionPoint: nil,
                   phone: userService.phoneInput,
                   email: userService.emailInput,
                   password: password,
                   mediumRate: 0.0,
//                   mediumRate: 0.0,
                   storageCapacity: 0,
                   recievedPackagesHistory: [],
                   receivingUserCurrentOrders: [],
                   reviewsReceived: []
               )
               
               let collectionPoint = CollectionPoint(
                address: address,
                   latitude: coordinate.latitude,
                   longitude: coordinate.longitude,
                   storageCapacity: 1,
                   operatingHours: "Horário Comercial",
                   ratings: [],
                   associatedReceiver: newUser.id,
                   collectionPointCurrentOrders: []
               )
               print("id do newUser: \(newUser.id)")
               newUser.collectionPoint = collectionPoint
               
               userService.saveReceivingUserInCloud(user: newUser) { result in
                   switch result {
                   case .success(let savedRecord):
                       print("Usuário salvo no iCloud com sucesso.\(savedRecord.recordID.recordName)")
                       cloudKitManager.fetchReceivingUserByRecordID(userId: savedRecord.recordID.recordName){ result in
                           switch result {
                           case .success(let user):
                               userService.saveReceivingUserLocally(user: user, context: context)
                               print("resultado: \(user.id)")
                           case .failure(let error):
                               print("Erro ao salvar usuário no SwiftData: \(error)")
                               
                           }
                       }
                       router.goBack()
                       router.goBack()
                       navigate = true
                       navigate = true
                   case .failure(let error):
                       showError("Algo deu errado ao salvar o usuário no banco de dados.")
                       print("Erro ao salvar no iCloud: \(error.localizedDescription)")
                   }
               }
           }
       }
   }
    
    private func handleFormSubmission() {
        if !userService.validateCPF() {
            showError("O CPF informado é inválido.")
        } else if !userService.validatePhone() {
            showError("O número de celular informado é inválido.")
        } else if !userService.validateEmail() {
            showError("O e-mail informado é inválido.")
        } else if !userService.validateCEP() {
            showError("O CEP informado é inválido.")
        } else {
            userService.isEmailRegistered(email: userService.emailInput) { isRegistered in
                DispatchQueue.main.async {
                    if isRegistered {
                        alertMessage = "Este e-mail já está cadastrado."
                        showAlert = true
                    } else {
                        createNewUser()
                    }
                }
            }
        }
    }
    
    
}


struct TextFieldSection: View {
    var header: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var onChange: ((String) -> Void)? = nil
    
    var body: some View {
        Section(header: Text(header)
            .font(Tipografias.shared.callout)
            .textCase(nil)
            .foregroundStyle(.black)) {
                TextField("", text: $text)
                    .keyboardType(keyboardType)
                    .onChange(of: text) { newValue in
                        onChange?(newValue)
                    }
            }
            .listSectionSeparator(.hidden)
      
    }
    
    
}

struct TermsAndConditionsSection: View {
    @Binding var isAgreed: Bool
    
    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: isAgreed ? "checkmark.square.fill" : "square")
                .foregroundColor(.accentColor)
                .font(.system(size: 20))
                .onTapGesture {
                    isAgreed.toggle()
                }
            
            Text("Confirmo que li e aceito os termos e condições de uso.")
                .font(Tipografias.shared.callout)
                .textCase(nil)
                .foregroundStyle(.black)
        }
        .listRowBackground(Color.clear)
    }
}
