////
////  SignInViewReceiver.swift
////  FinalChallenge
////
////  Created by Joshua on 22/11/24.
////
//
//import SwiftUI
//
//struct SignInViewReceiver: View {
//    @Environment(\.modelContext) private var context
//    @EnvironmentObject var router: Router
//    @StateObject private var cloudKitManager = CloudKitManager()
//    @State private var navigate: Bool = false
//    @State private var name: String = ""
//    @State private var email: String = ""
//    @State private var password: String = ""
//    @State private var confirmPassword: String = ""
//    @State private var phone: String = ""
//    @State private var cpf: String = ""
//    @State private var address: Address = Address(street: "", number: "", neighbourhood: "", complement: "", city: "", state: "", postalCode: "", country: "")
//    @State private var isSignUpDisabled: Bool = true
//    @State private var mediumRate = 0.0
//    
//    
//    var body: some View {
//        VStack {
//            Form {
//                Section(header: Text("Nome")) {
//                    TextField("", text: $name)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Email")) {
//                    TextField("", text: $email)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Senha")) {
//                    SecureField("", text: $password)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Confirmar Senha")) {
//                    SecureField("", text: $confirmPassword)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Celular")) {
//                    TextField("", text: $phone)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("CPF")) {
//                    TextField("", text: $cpf)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Rua")) {
//                    TextField("", text: $address.street)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("Número")) {
//                    TextField("", text: $address.number)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//                Section(header: Text("CEP")) {
//                    TextField("", text: $address.postalCode)
//                        .multilineTextAlignment(.leading)
//                        .disableAutocorrection(true)
//                        .textInputAutocapitalization(.never)
//                }
//            }
//            .onChange(of: name) { _ in validateForm() }
//            .onChange(of: email) { _ in validateForm() }
//            .onChange(of: password) { _ in validateForm() }
//            .onChange(of: confirmPassword) { _ in validateForm() }
//            .onChange(of: phone) { _ in validateForm() }
//            .onChange(of: cpf) { _ in validateForm() }
//        }
//        .navigationTitle("Criar conta")
//        .navigationBarItems(leading: Button(action: {
//            router.goBack()
//            navigate = true
//        }) {
//            Image(systemName: "chevron.backward")
//            Text("Pedidos")
//        }, trailing: Button(action: {
//            if !isSignUpDisabled {
//                saveUserInformation()
//                router.add(destination: AnyView(CollectionPointActivitiesView()))
//                navigate = true
//            }
//        }) {
//            Text("Pronto")
//        }
//        .disabled(isSignUpDisabled)
//        )
//        .navigationBarBackButtonHidden(true)
//    }
//    
//    func validateForm() {
//        isSignUpDisabled = name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty || phone.isEmpty || cpf.isEmpty || password != confirmPassword
//    }
//    
//    func saveUserInformation() {
//        let updatedAddress = Address(street: address.street, number: address.number, neighbourhood: address.neighbourhood, complement: address.complement, city: address.city, state: address.state, postalCode: address.postalCode, country: address.country)
//        let collectionPoint = CollectionPoint(address: updatedAddress, latitude: 0, longitude: 0, storageCapacity: 0, operatingHours: "", ratings: [], associatedReceiver: nil, collectionPointCurrentOrders: [])
//        if let savedUserID = UserDefaults.standard.string(forKey: "appleUserId") {
//            print("ID existente encontrado no iCloud: \(savedUserID)")
//            return
//        }
//        
//        let user = ReceivingUser(
//            CPF: "000.000.000-00",
//            name: name,
//            address: updatedAddress,
//            collectionPoint: collectionPoint,
//            phone: phone,
//            email: email,
//            password: password,
//            mediumRate: mediumRate,
////            latitude: 0.0,
////            longitude: 0.0,
////            identifyVerified: false,
////            availability: "",
////            abcenses: [],
////            mediumRate: 4.5,
////            comments: [],
//            storageCapacity: 0,
////            packagesTipe: [],
////            storageConditions: "Armazenamento adequado",
////            receivingUserCurrentStatus: "Ativo",
////            documents: [],
//            recievedPackagesHistory: [],
//            receivingUserCurrentOrders: []
//        )
//        
////        let userID = user.id
////
////        UserDefaults.standard.set(userID, forKey: "appleUserId")
////        print("user login \(userID)")
//        
////        cloudKitManager.saveReceivingUser(user: user, userID: userID, collectionPoint: <#CollectionPoint#>) { result in
////            switch result {
////            case .success:
////                print("Usuário salvo com sucesso.")
////                print("Nome: \(name)")
////                print("CPF: \(cpf)")
////                print("phone: \(phone)")
////                print("userid: \(savedUserID)")
////                print("email: \(email)")
////                print("senha: \(password)")
//        //         UserDefaults.standard.set(user.id, forKey: "appleUserId")
//        //         let updatedCollectionPoint = CollectionPoint(
//        //             address: updatedAddress,
//        //             latitude: 0,
//        //             longitude: 0,
//        //             capacity: 0,
//        //             operatingHours: "",
//        //             associatedReceiver: user.id,
//        //             ratings: [],
//        //             collectionPointCurrentOrders: []
//        //         )
//        //         updatedCollectionPoint.associatedReceiver = user.id
//        //         user.collectionPoint = updatedCollectionPoint
//        //         print("User atualizado: \(user)")
//        //         print("Ponto de coleta atualizado: \(updatedCollectionPoint)")
//        //         print("Receiver associado ao ponto de coleta: \(updatedCollectionPoint.associatedReceiver ?? "Nenhum")")
//        //         print("Receiver associado ao ponto de coleta2: \(user.collectionPoint.associatedReceiver ?? "Nenhum")")
//        //     case .failure(let error):
//        //         print("Erro ao salvar usuário: \(error.localizedDescription)")
//        //     }
//        // }
////        context.insert(user)
////        try? context.save()
//    }
//}
//
//#Preview {
//    SignInViewReceiver()
//}
