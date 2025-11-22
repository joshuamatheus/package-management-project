import SwiftUI
import SwiftData
import CloudKit
import Combine

class UserService: ObservableObject {
    
    @Published var cpfInput: String = ""
    @Published var phoneInput: String = ""
    @Published var emailInput: String = ""
    @Published var streetInput: String = ""
    @Published var numberInput: String = ""
    @Published var cepInput: String = ""
    @Published var complement: String = ""
    @Published var errorMessage: String? = nil
        
    private let cpfRegex = #"^\d{3}\.\d{3}\.\d{3}-\d{2}$"#
    private let phoneRegex = #"^\(\d{2}\)\d{5}-\d{4}$"#
    private let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
    private let streetRegex = #"^[A-Za-zÀ-ÿ0-9\s\-']+$"#
    private let cepRegex = #"^\d{5}-\d{3}$"#
    
    let cloudKitManager = CloudKitManager()

    
    private func formatCPF(_ digits: String) -> String {
        let maxLength = 11
        let limitedDigits = String(digits.prefix(maxLength))
        var formatted = ""
        
        for (index, char) in limitedDigits.enumerated() {
            if index == 3 || index == 6 {
                formatted.append(".")
            } else if index == 9 {
                formatted.append("-")
            }
            formatted.append(char)
        }
        
        return formatted
    }
    
    private func formatPhone(_ digits: String) -> String {
        let maxLenght = 12
        let limitedDigits = String (digits.prefix(maxLenght))
        var formatted = ""
        
        for (index, char) in limitedDigits.enumerated() {
            if index == 0 {
                formatted.append("(")
            } else if index == 2 {
                formatted.append(")")
            } else if index == 7 {
                formatted.append("-")
            }
            formatted.append(char)
        }
        return formatted
    }
    
    private func formatCEP(_ digits: String) -> String {
            let maxLength = 8
            let limitedDigits = String(digits.prefix(maxLength))
            var formatted = ""

            for (index, char) in limitedDigits.enumerated() {
                if index == 5 {
                    formatted.append("-")
                }
                formatted.append(char)
            }

            return formatted
        }
    
    func formatCEPInput(_ value: String) {
            let digitsOnly = value.filter { $0.isNumber }
            let formatted = formatCEP(digitsOnly)
            if formatted != value {
                self.cepInput = formatted
            }
        }
    
    func formarCPFInput(_ value: String) {
        let digitsOnly = value.filter { $0.isNumber }
        let formatted = formatCPF(digitsOnly)
        if formatted != value {
            self.cpfInput = formatted
        }
    }
    
    func formatPhoneInput(_ value: String) {
        let digitsOnly = value.filter { $0.isNumber }
        print(digitsOnly)
        let formatted = formatPhone(digitsOnly)
        print(formatted)
        if formatted != value {
            self.phoneInput = formatted
        }
    }
    
    func validateCEP() -> Bool {
            if let range = cepInput.range(of: cepRegex, options: .regularExpression), range.lowerBound == cepInput.startIndex {
                errorMessage = nil
                return true
            }
            errorMessage = "CEP inválido"
            return false
        }
    
    func validateCPF() -> Bool {
        if let range = cpfInput.range(of: cpfRegex, options: .regularExpression), range.lowerBound == cpfInput.startIndex {
            errorMessage = nil
            return true
        }
        errorMessage = "CPF inválido"
        return false
    }
    
    func validatePhone() -> Bool {
        print(phoneInput)
        print(phoneRegex)
        if let range = phoneInput.range(of: phoneRegex, options: .regularExpression), range.lowerBound == phoneInput.startIndex {
            errorMessage = nil
            return true
        }
        errorMessage = "Número de celular inválido"
        return false
    }
    
    func validadeEmailInput(_ value: String) {
        if let range = value.range(of: emailRegex, options: .regularExpression), range.lowerBound == value.startIndex {
            errorMessage = nil
        } else {
            errorMessage = "E-mail inválido"
        }
    }
    
    func validateEmail() -> Bool {
        if let range = emailInput.range(of: emailRegex, options: .regularExpression), range.lowerBound == emailInput.startIndex {
            errorMessage = nil
            return true
        }
        errorMessage = "E-mail inválido"
        return false
    }
    
    func isEmailRegistered(email: String, completion: @escaping (Bool) -> Void)  {
        
        // Obtenha o container padrão do CloudKit
        let container = CKContainer.default()
        let publicDatabase = container.publicCloudDatabase
        
        // Configure a consulta para buscar o e-mail
        let predicate = NSPredicate(format: "email == %@", email)
        let query = CKQuery(recordType: "BuyingUser", predicate: predicate)
        
        // Execute a consulta no banco de dados público
        publicDatabase.perform(query, inZoneWith: nil) { results, error in
            if let error = error {
                print("Erro ao verificar email: \(error.localizedDescription)")
                completion(false) // Retorna falso se houve erro
                return
            }
            
            // Se encontrou pelo menos um registro, o e-mail já está registrado
            if let results = results, !results.isEmpty {
                completion(true)
            } else {
                completion(false) // E-mail não encontrado
            }
        }
    }
        
    func saveBuyingUserLocally(user: BuyingUser, context: ModelContext) {
        do {
            try user.saveUser(context: context)
            print("Usuário salvo localmente no SwiftData. ID:\(user.id)")
        } catch {
            print("Erro ao salvar usuário no SwiftData: \(error.localizedDescription)")
        }
    }
    
    func saveReceivingUserLocally(user: ReceivingUser, context: ModelContext) {
        do {
            try user.saveUser(context: context)
            print("Usuário salvo localmente no SwiftData.")
        } catch {
            print("Erro ao salvar usuário no SwiftData: \(error.localizedDescription)")
        }
    }
    
    func saveBuyingUserInCloud(user: BuyingUser, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        cloudKitManager.saveBuyingUser(user: user, userID: user.id) { result in
            switch result {
            case .success(let record):
                print("User saved in CloudKit with recordID: \(record.recordID)")
                completion(.success(record))
            case .failure(let error):
                print("Error saving user in CloudKit: \(error)")
                completion(.failure(error))
            }
        }
    }
       
    
    func saveReceivingUserInCloud(user: ReceivingUser, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        cloudKitManager.saveReceivingUser(user: user) { result in
            switch result {
            case .success(let record):
                print("User saved in CloudKit with record: \(record.recordID.recordName)")
                completion(.success(record))
            case .failure(let error):
                print("Error saving user in CloudKit: \(error)")
                completion(.failure(error))
            }
        }
    }
        
    
}
