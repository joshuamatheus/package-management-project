import CloudKit

class CloudKitManager: ObservableObject {
    private let container: CKContainer
    let database: CKDatabase
    
    init() {
        let containerIdentifier = "iCloud.br.com.TheFinalChallenge.Joshua"
        self.container = CKContainer(identifier: containerIdentifier)
        self.database = container.publicCloudDatabase
    }
    
    func saveAddress(_ address: Address, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let addressRecord = CKRecord(recordType: "Address")
        
        let fields: [String: Any?] = [
            "street": address.street,
            "number": address.number,
            "city": address.city,
            "neighborhood": address.neighbourhood,
            "complement": address.complement,
            "state": address.state,
            "postalCode": address.postalCode,
            "country": address.country
        ]
        
        for (key, value) in fields {
            if let value = value {
                print("Campo \(key): \(value)")
            } else {
                print("Campo \(key): Ausente ou vazio")
            }
        }
        
        addressRecord["street"] = address.street as CKRecordValue
        addressRecord["number"] = address.number as CKRecordValue
        addressRecord["city"] = address.city as CKRecordValue
        addressRecord["neighborhood"] = address.neighbourhood as CKRecordValue
        addressRecord["complement"] = (((address.complement?.isEmpty) != nil) ? nil : address.complement) as CKRecordValue?
        addressRecord["state"] = address.state as CKRecordValue
        addressRecord["postalCode"] = address.postalCode as CKRecordValue
        addressRecord["country"] = address.country as CKRecordValue
        
        database.save(addressRecord) { record, error in
            if let error = error {
                print("Erro ao salvar endereço: \(error.localizedDescription)")
                completion(.failure(error))
            } else if let record = record {
                print("Endereço salvo com sucesso: \(record)")
                completion(.success(record))
            }
        }
    }
    
    func fetchAddress(from reference: CKRecord.Reference, completion: @escaping (Address?) -> Void) {
        database.fetch(withRecordID: reference.recordID) { record, error in
            if let error = error {
                print("Erro ao buscar endereço: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let record = record else {
                print("Registro de endereço não encontrado.")
                completion(nil)
                return
            }
            
            let expectedFields = ["street", "number", "city", "neighborhood", "complement", "state", "postalCode", "country"]
            
            //            print("Verificando campos no registro de endereço recuperado:")
            //            for field in expectedFields {
            //                if let value = record[field] {
            //                    print("Campo '\(field)': \(value)")
            //                } else {
            //                    print("Campo '\(field)': Ausente ou nulo")
            //                }
            //            }
            
            // Construir o endereço se todos os campos obrigatórios existirem
            guard let street = record["street"] as? String,
                  let number = record["number"] as? String,
                  let city = record["city"] as? String,
                  let neighbourhood = record["neighborhood"] as? String,
                  let state = record["state"] as? String,
                  let postalCode = record["postalCode"] as? String,
                  let country = record["country"] as? String else {
                print("Campos obrigatórios ausentes no registro de endereço.")
                completion(nil)
                return
            }
            
            let address = Address(
                street: street,
                number: number,
                neighbourhood: neighbourhood,
                complement: record["complement"] as? String ?? "",
                city: city,
                state: state,
                postalCode: postalCode,
                country: country
            )
            
            //            print("Endereço criado com sucesso: \(address)")
            completion(address)
        }
    }
    
    func saveCollectionPoint(_ collectionPoint: CollectionPoint, addressReference: CKRecord.Reference, associatedReceiver: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let collectionPointRecord = CKRecord(recordType: "CollectionPoint")
        collectionPointRecord["id"] = collectionPoint.pointID as CKRecordValue
        collectionPointRecord["address"] = addressReference
        collectionPointRecord["associatedReceiver"] = associatedReceiver as CKRecordValue
        collectionPointRecord["latitude"] = collectionPoint.latitude as CKRecordValue
        collectionPointRecord["longitude"] = collectionPoint.longitude as CKRecordValue
        collectionPointRecord["capacity"] = collectionPoint.storageCapacity as CKRecordValue
        collectionPointRecord["operatingHours"] = collectionPoint.operatingHours as CKRecordValue
        
        database.save(collectionPointRecord) { record, error in
            if let error = error {
                print("Erro ao salvar ponto de coleta: \(error.localizedDescription)")
                completion(.failure(error))
            } else if let record = record {
                print("Ponto de coleta salvo com sucesso.")
                completion(.success(record))
            }
        }
    }
    
    func saveBuyingUser(user: BuyingUser, userID: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        
//        let userRecordID = CKRecord.ID(recordName: user.id) // Use o ID consistente
//        let record = CKRecord(recordType: "BuyingUser", recordID: userRecordID)
        let record = CKRecord(recordType: "BuyingUser")
        
        record["id"] = record.recordID.recordName as CKRecordValue
        record["CPF"] = user.CPF as CKRecordValue
        record["name"] = user.name as CKRecordValue
        record["phone"] = user.phone as CKRecordValue
        record["email"] = user.email as CKRecordValue
        record["password"] = user.password as CKRecordValue
        record["identifyVerified"] = user.identifyVerified as CKRecordValue
        record["latitude"] = user.latitude as CKRecordValue
        record["longitude"] = user.longitude as CKRecordValue
        //        record["preferredPickupLocation"] = user.preferredPickupLocation as! any CKRecordValue as CKRecordValue
        //        record["paymentMethod"] = user.paymentMethod as! any CKRecordValue as CKRecordValue
        record["notificationsEnabled"] = user.notificationsEnabled as CKRecordValue
        //        record["orderHistory"] = user.orderHistory as! any CKRecordValue as CKRecordValue
        //        record["favoriteReceivers"] = user.favoriteReceivers as! any CKRecordValue as CKRecordValue
        //        if !user.buyingUsercurrentOrders.isEmpty {
        //                record["buyingUsercurrentOrders"] = user.buyingUsercurrentOrders as CKRecordValue
        //            }
        
        database.save(record) { savedRecord, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Erro ao salvar o registro: \(error.localizedDescription)")
                    completion(.failure(error))
                } else if let savedRecord = savedRecord {
                    print("Registro salvo com sucesso: \(savedRecord)")
                    completion(.success(savedRecord))
                }
            }
        }
    }
    
    func fetchBuyingUsers(completion: @escaping (Result<[BuyingUser], Error>) -> Void) {
        let query = CKQuery(recordType: "BuyingUser", predicate: NSPredicate(value: true))
        
        database.perform(query, inZoneWith: nil) { records, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else if let records = records {
                    let users = records.compactMap { record in
                        return BuyingUser(record: record)
                    }
                    completion(.success(users))
                }
            }
        }
    }

    func saveReceivingUser(user: ReceivingUser, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let userRecord = CKRecord(recordType: "ReceivingUser")
        
        saveAddress(user.address) { result in
            switch result {
            case .success(let addressRecord):
                let addressReference = CKRecord.Reference(record: addressRecord, action: .deleteSelf)
                
                self.saveCollectionPoint(user.collectionPoint!, addressReference: addressReference, associatedReceiver: userRecord.recordID.recordName) { result in
                    switch result {
                    case .success(let collectionPointRecord):
                        let collectionPointReference = CKRecord.Reference(record: collectionPointRecord, action: .deleteSelf)
                        
//                        let userRecordID = CKRecord.ID(recordName: userID)
//                        let userRecord = CKRecord(recordType: "ReceivingUser", recordID: userRecordID)
                        
                        userRecord["id"] = userRecord.recordID.recordName as CKRecordValue
                        userRecord["CPF"] = user.CPF as CKRecordValue
                        userRecord["name"] = user.name as CKRecordValue
                        userRecord["phone"] = user.phone as CKRecordValue
                        userRecord["email"] = user.email as CKRecordValue
                        userRecord["password"] = user.password as CKRecordValue
                        //                        userRecord["latitude"] = user.latitude as CKRecordValue
                        //                        userRecord["longitude"] = user.longitude as CKRecordValue
//                        userRecord["identifyVerified"] = user.identifyVerified as CKRecordValue
                        userRecord["address"] = addressReference
                        userRecord["collectionPoint"] = collectionPointReference
                        
                        self.database.save(userRecord) { record, error in
                            if let error = error {
                                print(user.id)
                                print("Erro ao salvar usuário: \(error.localizedDescription)")
                                completion(.failure(error))
                            } else {
//                                let userReference = CKRecord.Reference(record: savedUserRecord, action: .deleteSelf)
                                let userReference = userRecord.recordID.recordName
                                
                                collectionPointRecord["associatedReceiver"] = userReference
                                
                                self.database.save(collectionPointRecord) { updatedRecord, error in
                                    if let error = error {
                                        print("Erro ao atualizar ponto de coleta: \(error.localizedDescription)")
                                        completion(.failure(error))
                                    } else {
                                        print("Ponto de coleta atualizado com sucesso com o receiver.")
                                        completion(.success(record!))
                                    }
                                }
                            }
                        }
                        
                    case .failure(let error):
                        print("Erro ao salvar ponto de coleta: \(error.localizedDescription)")
                        completion(.failure(error))
                    }
                }
                
            case .failure(let error):
                print("Erro ao salvar endereço: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }
    
    func fetchReceivingUserById(userId: String, completion: @escaping (Result<ReceivingUser, Error>) -> Void) {
        let predicate = NSPredicate(format: "id == %@", userId)  // Certifique-se de que o predicado seja baseado no ID do usuário
        let query = CKQuery(recordType: "ReceivingUser", predicate: predicate)
        
        database.perform(query, inZoneWith: nil) { records, error in
            if let error = error {
                print("Erro ao buscar usuário: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let record = records?.first else {
                print("Nenhum usuário encontrado com o ID \(userId)")
                completion(.failure(NSError(domain: "User", code: 404, userInfo: [NSLocalizedDescriptionKey: "Usuário não encontrado."])))
                return
            }
            
            self.createReceivingUser(from: record) { result in
                switch result {
                case .success(let user):
                    completion(.success(user))
                case .failure(let error):
                    print("Erro ao criar o usuário a partir do registro: \(error.localizedDescription)")
                    completion(.failure(error))
                }
            }
        }
    }
    
    func fetchReceivingUsers(completion: @escaping (Result<[ReceivingUser], Error>) -> Void) {
        let query = CKQuery(recordType: "ReceivingUser", predicate: NSPredicate(value: true))
        print("entrou em fetchReceivingUsers()")
        
        database.perform(query, inZoneWith: nil) { records, error in
            print("antes do dispatchQueue")
            DispatchQueue.main.async {
                print("dentro do dispatchQueue")
                if let error = error {
                    completion(.failure(error))
                    print("entrou no error")
                } else if let records = records {
                    print("identificou o records")
                    
                    let dispatchGroup = DispatchGroup()
                    var users: [ReceivingUser] = []
                    var fetchErrors: [Error] = []
                    
                    for record in records {
                        dispatchGroup.enter()
                        self.createReceivingUser(from: record) { result in
                            switch result {
                            case .success(let user):
                                users.append(user)
                            case .failure(let error):
                                fetchErrors.append(error)
                            }
                            dispatchGroup.leave()
                        }
                    }
                    
                    dispatchGroup.notify(queue: .main) {
                        if fetchErrors.isEmpty {
                            completion(.success(users))
                        } else {
                            completion(.failure(fetchErrors.first!))
                        }
                    }
                }
            }
        }
    }

    
//    func fetchReceivingUsers(completion: @escaping (Result<[ReceivingUser], Error>) -> Void) {
//        let query = CKQuery(recordType: "ReceivingUser", predicate: NSPredicate(value: true))
//        print("entrou em fetchReceivingUsers()")
//        
//        
//        
//        database.perform(query, inZoneWith: nil) { records, error in
//            print("antes do dispatchQueue")
//            DispatchQueue.main.async {
//                print("dentro do dispatchQueue")
//                if let error = error {
//                    completion(.failure(error))
//                    print("entrou no error")
//                } else if let records = records {
//                    print("identificou o records")
//                    
//                    let users = records.compactMap { record in
//                        print("passou por aqui")
//                        return ReceivingUser(record: record)
//                    }
//                    completion(.success(users))
//                }
//            }
//        }
//    }

    func createReceivingUser(from record: CKRecord, completion: @escaping (Result<ReceivingUser, Error>) -> Void) {
        let id = record["id"] as? String ?? ""
        let CPF = record["CPF"] as? String ?? ""
        let name = record["name"] as? String ?? ""
        let phone = record["phone"] as? String ?? ""
        let email = record["email"] as? String ?? ""
        let password = record["password"] as? String ?? ""
        let latitude = record["latitude"] as? Double ?? 0.0
        let longitude = record["longitude"] as? Double ?? 0.0
        let identifyVerified = record["identifyVerified"] as? Bool ?? false
        
        guard let addressReference = record["address"] as? CKRecord.Reference,
              let collectionPointReference = record["collectionPoint"] as? CKRecord.Reference else {
            completion(.failure(NSError(domain: "CloudKit", code: -1, userInfo: [NSLocalizedDescriptionKey: "Referências para Address ou CollectionPoint não encontradas."])))
            return
        }
        
        let dispatchGroup = DispatchGroup()
        
        var address: Address?
        var collectionPoint: CollectionPoint?
        
        dispatchGroup.enter()
        fetchAddress(from: addressReference) { fetchedAddress in
            address = fetchedAddress
            dispatchGroup.leave()
        }
        
        dispatchGroup.enter()
        fetchCollectionPoint(from: collectionPointReference) { fetchedCollectionPoint in
            collectionPoint = fetchedCollectionPoint
            dispatchGroup.leave()
        }
        
        dispatchGroup.notify(queue: .main) {
            guard let address = address else {
                completion(.failure(NSError(domain: "CloudKit", code: -1, userInfo: [NSLocalizedDescriptionKey: "Endereço não encontrado."])))
                return
            }

            guard let collectionPoint = collectionPoint else {
                completion(.failure(NSError(domain: "CloudKit", code: -1, userInfo: [NSLocalizedDescriptionKey: "Ponto de coleta não encontrado."])))
                return
            }
            
            let receivingUser = ReceivingUser(
                CPF: CPF,
                name: name,
                address: address,
                collectionPoint: collectionPoint,
                phone: phone,
                email: email,
                password: password,
                mediumRate: 0.0,
//                latitude: latitude,
//                longitude: longitude,
//                identifyVerified: identifyVerified,
//                availability: "",  // Ajuste conforme necessário
//                abcenses: [],  // Ajuste conforme necessário
//                mediumRate: 0.0,  // Ajuste conforme necessário
//                comments: [],  // Ajuste conforme necessário
                storageCapacity: 0,  // Ajuste conforme necessário
//                packagesTipe: [],  // Ajuste conforme necessário
//                storageConditions: "",  // Ajuste conforme necessário
//                receivingUserCurrentStatus: "Ativo",  // Ajuste conforme necessário
//                documents: [],  // Ajuste conforme necessário
                recievedPackagesHistory: [],  // Ajuste conforme necessário
                receivingUserCurrentOrders: [],  // Ajuste conforme necessário
                reviewsReceived: []
            )
            receivingUser.id = id
            
            completion(.success(receivingUser))
        }
    }


    func fetchReceivingUserByRecordId(recordId: CKRecord.ID, userId: String, completion: @escaping (Result<ReceivingUser, Error>) -> Void) {
        database.fetch(withRecordID: recordId) { record, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Erro ao buscar o registro: \(error.localizedDescription)")
                    completion(.failure(error))
                    return
                }
                
                if let record = record {
                    if let userIdInRecord = record["id"] as? String {
                        if userIdInRecord == userId {
                            if let user = ReceivingUser(record: record) {
                                print("Usuário encontrado: \(user.name)")
                                print("ID do Usuário: \(user.id)")
                                completion(.success(user))
                            } else {
                                print("Erro: Não foi possível converter o registro para um usuário")
                                completion(.failure(NSError(domain: "UserConversionError", code: 500, userInfo: [NSLocalizedDescriptionKey: "Não foi possível converter o registro para o usuário."])))
                            }
                        } else {
                            print("Erro: O ID do usuário no registro não corresponde ao ID fornecido.")
                            completion(.failure(NSError(domain: "UserMismatchError", code: 404, userInfo: [NSLocalizedDescriptionKey: "O ID do usuário não corresponde ao ID fornecido."])))
                        }
                    } else {
                        print("Erro: Campo 'id' não encontrado no registro.")
                        completion(.failure(NSError(domain: "MissingFieldError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Campo 'id' não encontrado no registro."])))
                    }
                } else {
                    print("Erro: Registro não encontrado.")
                    completion(.failure(NSError(domain: "RecordNotFoundError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Registro não encontrado."])))
                }
            }
        }
    }
    
    func fetchOrdersReceivingUser(byUserID userID: String, completion: @escaping (Result<[Order], Error>) -> Void) {
        print("ID do usuário logado para busca de pedidos: \(userID)")
        
        let predicate = NSPredicate(format: "receiver == %@", userID)
        let query = CKQuery(recordType: "Order", predicate: predicate)
        
        print("Predicado usado na query: \(predicate)")
        
        database.perform(query, inZoneWith: nil) { records, error in
            if let error = error {
                print("Erro ao buscar pedidos: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            if let records = records {
                print("Quantidade de pedidos encontrados: \(records.count)")
            } else {
                print("Nenhum pedido foi encontrado.")
            }
            
            guard let records = records else {
                completion(.success([]))
                return
            }
            
            var orders: [Order] = []
            let dispatchGroup = DispatchGroup()
            
            for record in records {
                print("Processando pedido com ID: \(record.recordID.recordName)")
                
                if let receiver = record["receiver"] as? String {
                    print("Receiver do pedido: \(receiver)")
                } else {
                    print("Receiver não encontrado no pedido com ID: \(record.recordID.recordName)")
                }
                
                print("Campos do pedido: \(record)")
                
                dispatchGroup.enter()
                self.createOrderReceiver(from: record) { result in
                    switch result {
                    case .success(let order):
                        orders.append(order)
                        print("Pedido criado com sucesso: \(order)")
                        print("Pedido receiverID: \(order.receiver)")
                    case .failure(let error):
                        print("Erro ao criar o pedido: \(error.localizedDescription)")
                    }
                    dispatchGroup.leave()
                }
            }
            
            dispatchGroup.notify(queue: .main) {
                print("Pedidos processados: \(orders.count)")
                
                if orders.isEmpty {
                    print("Nenhum pedido foi criado para o usuário.")
                } else {
                    print("Pedidos encontrados: \(orders)")
                }
                
                completion(.success(orders))
            }
        }
    }
    
    func saveOrder(order: Order, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let recordID = CKRecord.ID(recordName: order.id)
        let record = CKRecord(recordType: "Order", recordID: recordID)
        
        record["id"] = order.id as CKRecordValue
        record["objectName"] = order.objectName as CKRecordValue
        record["orderDate"] = order.orderDate as CKRecordValue
        //  record["deliveryDate"] = order.deliveryDate as CKRecordValue?
        record["totalAmount"] = order.totalAmount as CKRecordValue
        record["paymentMethod"] = order.paymentMethod as CKRecordValue
        record["status"] = order.status.rawValue as CKRecordValue
        record["trackingNumber"] = order.trackingNumber as CKRecordValue?
        record["deliveryAddress"] = order.deliveryAddress as CKRecordValue
        record["latitude"] = order.latitude as CKRecordValue
        record["longitude"] = order.longitude as CKRecordValue
        record["size"] = order.size as CKRecordValue
        record["notes"] = order.notes as CKRecordValue?
        record["receiver"] = order.receiver as CKRecordValue?
        
        //        print(order.orderCollectionPoint)
        //        print(order.receiver)
        if let collectionPoint = order.orderCollectionPoint {
            let collectionPointRecordID = CKRecord.ID(recordName: collectionPoint.pointID)
            record["orderCollectionPoint"] = CKRecord.Reference(recordID: collectionPointRecordID, action: .none)
        }
        
        let buyerRecordID = CKRecord.ID(recordName: order.buyer.id)
        record["buyer"] = CKRecord.Reference(recordID: buyerRecordID, action: .none)
        
        //        if let receiver = order.receiver {
        //            let receiverRecordID = CKRecord.ID(recordName: receiver)
        //            record["receiver"] = CKRecord.Reference(recordID: receiverRecordID, action: .none)
        //        }
        
        database.save(record) { savedRecord, error in
            if let error = error {
                completion(.failure(error))
            } else if let savedRecord = savedRecord {
                completion(.success(savedRecord))
            }
        }
    }
    
    func updateOrder(_ order: Order, completion: @escaping (Result<Void, Error>) -> Void) {
        let recordID = CKRecord.ID(recordName: order.id)
        
        database.fetch(withRecordID: recordID) { record, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let record = record else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "CloudKit", code: 404, userInfo: [NSLocalizedDescriptionKey: "Pedido não encontrado."])))
                }
                return
            }
            
            record["status"] = order.status.rawValue
            record["objectName"] = order.objectName
            record["notes"] = order.notes
            record["size"] = order.size
            
            self.database.save(record) { _, saveError in
                if let saveError = saveError {
                    DispatchQueue.main.async {
                        completion(.failure(saveError))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.success(()))
                    }
                }
            }
        }
    }
    
    func fetchOrders(byUserID userID: String, completion: @escaping (Result<[Order], Error>) -> Void) {
        let predicate = NSPredicate(format: "buyer == %@", CKRecord.Reference(recordID: CKRecord.ID(recordName: userID), action: .none))
        let query = CKQuery(recordType: "Order", predicate: predicate)
        
        database.perform(query, inZoneWith: nil) { records, error in
            if let error = error {
                print("Erro ao buscar pedidos: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let records = records else {
                completion(.success([]))
                return
            }
            
            var orders: [Order] = []
            let dispatchGroup = DispatchGroup()
            
            for record in records {
                dispatchGroup.enter()
                self.createOrder(from: record) { result in
                    switch result {
                    case .success(let order):
                        orders.append(order)
                    case .failure(let error):
                        print("Erro ao criar o pedido: \(error.localizedDescription)")
                    }
                    dispatchGroup.leave()
                }
            }
            
            dispatchGroup.notify(queue: .main) {
                if orders.isEmpty {
                    print("Nenhum pedido encontrado para o usuário.")
                }
                completion(.success(orders))
            }
        }
    }
    
    private func createOrder(from record: CKRecord, completion: @escaping (Result<Order, Error>) -> Void) {
        print("Dados do registro recebido: \(record)")
        print("""
            Campos recebidos:
            - id: \(record["id"] ?? "N/A")
            - objectName: \(record["objectName"] ?? "N/A")
            - orderDate: \(record["orderDate"] ?? "N/A")
            - totalAmount: \(record["totalAmount"] ?? "N/A")
            - paymentMethod: \(record["paymentMethod"] ?? "N/A")
            - status: \(record["status"] ?? "N/A")
            - receiver: \(record["receiver"] ?? "N/A")
            - buyer: \(record["buyer"] ?? "N/A")
            - trackingNumber: \(record["trackingNumber"] ?? "N/A")
            - deliveryAddress: \(record["deliveryAddress"] ?? "N/A")
            - latitude: \(record["latitude"] ?? "N/A")
            - longitude: \(record["longitude"] ?? "N/A")
            - size: \(record["size"] ?? "N/A")
            - notes: \(record["notes"] ?? "N/A")
            - orderCollectionPoint: \(record["orderCollectionPoint"] ?? "N/A")
            """)
        
        guard let id = record["id"] as? String,
              let objectName = record["objectName"] as? String,
              let orderDate = record["orderDate"] as? Date,
              let totalAmount = record["totalAmount"] as? Double,
              let paymentMethod = record["paymentMethod"] as? String,
              let statusRawValue = record["status"] as? String,
              let status = OrderStatus(rawValue: statusRawValue),
              let receiver = record["receiver"] as? String,
              let buyerReference = record["buyer"] as? CKRecord.Reference else {
            completion(.failure(NSError(domain: "InvalidData", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "Dados inválidos ou incompletos no registro."
            ])))
            return
        }
        
        self.fetchUserById(userId: buyerReference.recordID.recordName) { result in
            switch result {
            case .success(let buyer):
                let order = Order(
                    objectName: objectName,
                    orderDate: orderDate,
                    //  deliveryDate: record["deliveryDate"] as? Date,
                    buyer: buyer,
                    receiver: receiver,
                    orderCollectionPoint: nil,
                    totalAmount: totalAmount,
                    paymentMethod: paymentMethod,
                    status: status,
                    trackingNumber: record["trackingNumber"] as? String,
                    deliveryAddress: record["deliveryAddress"] as? String ?? "",
                    latitude: record["latitude"] as? Double ?? 0.0,
                    longitude: record["longitude"] as? Double ?? 0.0,
                    size: record["size"] as? String ?? "",
                    notes: record["notes"] as? String
                )
                completion(.success(order))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func createOrderReceiver(from record: CKRecord, completion: @escaping (Result<Order, Error>) -> Void) {
        guard let id = record["id"] as? String,
              let objectName = record["objectName"] as? String,
              let orderDate = record["orderDate"] as? Date,
              let totalAmount = record["totalAmount"] as? Double,
              let paymentMethod = record["paymentMethod"] as? String,
              let statusRawValue = record["status"] as? String,
              let status = OrderStatus(rawValue: statusRawValue),
              let receiverID = record["receiver"] as? String,
              let buyerReference = record["buyer"] as? CKRecord.Reference else {
            completion(.failure(NSError(domain: "InvalidData", code: 400, userInfo: [
                NSLocalizedDescriptionKey: "Dados inválidos ou incompletos no registro."
            ])))
            return
        }
        
        //        print("Dados do pedido:")
        //        print("ID: \(id)")
        //        print("Object Name: \(objectName)")
        //        print("Order Date: \(orderDate)")
        //        print("Receiver ID: \(receiverID)")
        
        self.fetchReceivingUserById(userId: receiverID) { result in
            switch result {
            case .success(let receiverUser):
                self.fetchUserById(userId: buyerReference.recordID.recordName) { result in
                    switch result {
                    case .success(let buyerUser):
                        
                        let order = Order(
                            objectName: objectName,
                            orderDate: orderDate,
                            buyer: buyerUser,
                            receiver: receiverID,
                            orderCollectionPoint: nil,
                            totalAmount: totalAmount,
                            paymentMethod: paymentMethod,
                            status: status,
                            trackingNumber: record["trackingNumber"] as? String,
                            deliveryAddress: record["deliveryAddress"] as? String ?? "",
                            latitude: record["latitude"] as? Double ?? 0.0,
                            longitude: record["longitude"] as? Double ?? 0.0,
                            size: record["size"] as? String ?? "",
                            notes: record["notes"] as? String
                        )
                        order.id = record.recordID.recordName
                        completion(.success(order))
                        print("ID created: \(order.id)")
                    case .failure(let error):
                        print("Erro ao buscar comprador: \(error.localizedDescription)")
                        completion(.failure(error))
                    }
                }
            case .failure(let error):
                print("Erro ao buscar receiver: \(error.localizedDescription)")
                completion(.failure(error))
            }
        }
    }

    func fetchCollectionPoint(from reference: CKRecord.Reference, completion: @escaping (CollectionPoint?) -> Void) {
        database.fetch(withRecordID: reference.recordID) { record, error in
            if let error = error {
                print("Erro ao buscar ponto de coleta: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let record = record,
                  let latitude = record["latitude"] as? Double,
                  let longitude = record["longitude"] as? Double,
                  let capacity = record["capacity"] as? Int,
                  let operatingHours = record["operatingHours"] as? String else {
                completion(nil)
                return
            }
            
            let collectionPoint = CollectionPoint(
                address: Address(street: "", number: "", neighbourhood: "", complement: "", city: "", state: "", postalCode: "", country: ""),
                latitude: latitude,
                longitude: longitude,
                storageCapacity: capacity,
                operatingHours: operatingHours,
                ratings: [],
                associatedReceiver: nil,
                collectionPointCurrentOrders: []
            )
            completion(collectionPoint)
        }
    }
    
    func fetchCollectionPoints(completion: @escaping (Result<[CollectionPoint], Error>) -> Void) {
        let query = CKQuery(recordType: "CollectionPoint", predicate: NSPredicate(value: true))
        
        database.perform(query, inZoneWith: nil) { records, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            print("Registros encontrados no CloudKit: \(records?.count ?? 0)")
            
            guard let records = records else {
                DispatchQueue.main.async {
                    completion(.success([]))
                }
                return
            }
            
            var collectionPoints: [CollectionPoint] = []
            let dispatchGroup = DispatchGroup()
            
            for record in records {
                guard let addressReference = record["address"] as? CKRecord.Reference else {
                    print("Endereço não encontrado no registro.")
                    continue
                }
                
                dispatchGroup.enter()
                
                self.database.fetch(withRecordID: addressReference.recordID) { addressRecord, error in
                    if let addressRecord = addressRecord,
                       let street = addressRecord["street"] as? String,
                       let number = addressRecord["number"] as? String {
                        
                        let address = Address(
                            street: street,
                            number: number,
                            neighbourhood: "",
                            complement: "",
                            city: addressRecord["city"] as? String ?? "",
                            state: addressRecord["state"] as? String ?? "",
                            postalCode: addressRecord["postalCode"] as? String ?? "",
                            country: addressRecord["country"] as? String ?? ""
                        )
                        
                        var associatedReceiver: String? = nil
                        
                        if let receiverId = record["associatedReceiver"] as? String {
                            associatedReceiver = receiverId
                            print("ID do Receiver associado encontrado: \(receiverId)")
                        }
                        
                        let point = CollectionPoint(
                            address: address,
                            latitude: record["latitude"] as? Double ?? 0.0,
                            longitude: record["longitude"] as? Double ?? 0.0,
                            storageCapacity: record["capacity"] as? Int ?? 0,
                            operatingHours: record["operatingHours"] as? String ?? "",
                            ratings: record["ratings"] as? [Double] ?? [],
                            associatedReceiver: associatedReceiver,
                            collectionPointCurrentOrders: []
                        )
                        
                        collectionPoints.append(point)
                    } else {
                        print("Erro ao buscar o endereço ou campos necessários.")
                    }
                    dispatchGroup.leave()
                }
            }
            
            dispatchGroup.notify(queue: .main) {
                print("Finalizando processamento dos pontos de coleta. Total: \(collectionPoints.count)")
                completion(.success(collectionPoints))
            }
        }
    }
    
    func fetchBuyingUserByRecordID(userId: String, completion: @escaping (Result<BuyingUser, Error>) -> Void) {
        let recordID = CKRecord.ID(recordName: userId)
        
        database.fetch(withRecordID: recordID) { record, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Erro ao buscar registro pelo recordName: \(error.localizedDescription)")
                    completion(.failure(error))
                } else if let record = record {
                    if let user = BuyingUser(record: record) {
                        completion(.success(user))
                    } else {
                        completion(.failure(NSError(domain: "InvalidUserData", code: 400, userInfo: [
                            NSLocalizedDescriptionKey: "Dados do usuário inválidos."
                        ])))
                    }
                } else {
                    completion(.failure(NSError(domain: "UserNotFound", code: 404, userInfo: [
                        NSLocalizedDescriptionKey: "Usuário com ID '\(userId)' não encontrado."
                    ])))
                }
            }
        }
    }
    
    func fetchReceivingUserByRecordID(userId: String, completion: @escaping (Result<ReceivingUser, Error>) -> Void) {
        let recordID = CKRecord.ID(recordName: userId)
        
        database.fetch(withRecordID: recordID) { record, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Erro ao buscar registro pelo recordName: \(error.localizedDescription)")
                    completion(.failure(error))
                } else if let record = record {
                    self.createReceivingUser(from: record) { result in
                        switch result {
                        case .success(let user):
                            completion(.success(user))
                        case .failure(let error):
                            print("Erro ao criar o usuário a partir do registro: \(error.localizedDescription)")
                            completion(.failure(error))
                        }
                    }
                } else {
                    completion(.failure(NSError(domain: "UserNotFound", code: 404, userInfo: [
                        NSLocalizedDescriptionKey: "Usuário com ID '\(userId)' não encontrado."
                    ])))
                }
            }
        }
    }

    func fetchUserById(userId: String, completion: @escaping (Result<BuyingUser, Error>) -> Void) {
        let predicate = NSPredicate(format: "id == %@", userId)
        let query = CKQuery(recordType: "BuyingUser", predicate: predicate)
        let operation = CKQueryOperation(query: query)
        
        print("userID do fetchUserByID: \(userId)")
        var fetchedUser: BuyingUser?
        
        operation.recordFetchedBlock = { record in
            if let user = BuyingUser(record: record) {
                fetchedUser = user
            }
        }
        
        operation.queryCompletionBlock = { cursor, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else if let user = fetchedUser {
                    completion(.success(user))
                } else {
                    completion(.failure(NSError(domain: "UserNotFound", code: 404, userInfo: [
                        NSLocalizedDescriptionKey: "Usuário com ID '\(userId)' não encontrado."
                    ])))
                }
            }
        }
        //let database = CKContainer(identifier: "iCloud.br.com.TheFinalChallenge.Joshua").publicCloudDatabase
        database.add(operation)
    }

}



//    func fetchReceivingUser(byEmail email: String, password: String, completion: @escaping (Result<ReceivingUser, Error>) -> Void) {
//        let predicate = NSPredicate(format: "email == %@ AND password == %@", email, password)
//        let query = CKQuery(recordType: "ReceivingUser", predicate: predicate)
//
//        database.perform(query, inZoneWith: nil) { records, error in
//            if let error = error {
//                print("Erro ao buscar usuário: \(error.localizedDescription)")
//                completion(.failure(error))
//                return
//            }
//
//            guard let records = records, let record = records.first else {
//                completion(.failure(NSError(domain: "Login", code: 404, userInfo: [NSLocalizedDescriptionKey: "Usuário não encontrado."])))
//                return
//            }
//
//            let cloudUserID = record["id"] as? String ?? UUID().uuidString // ID do registro no iCloud
//            let localUserID = UserDefaults.standard.string(forKey: "appleUserId") // ID salvo localmente
//
//            // Sincroniza o ID caso haja divergência
//            if cloudUserID != localUserID {
//                print("Atualizando userID local para: \(cloudUserID)")
//                UserDefaults.standard.set(cloudUserID, forKey: "appleUserId")
//            }
//
//            let dispatchGroup = DispatchGroup()
//            var receivingUser: ReceivingUser?
//            var fetchError: Error?
//            //receivingUser?.id = cloudUserID
//
//            dispatchGroup.enter()
//            self.createReceivingUser(from: record) { result in
//                switch result {
//                case .success(let user):
//                    receivingUser = user
//                    receivingUser?.id = cloudUserID
//                case .failure(let error):
//                    fetchError = error
//                }
//                dispatchGroup.leave()
//            }
//
//            dispatchGroup.notify(queue: .main) {
//                if let error = fetchError {
//                    completion(.failure(error))
//                } else if let user = receivingUser {
//                    completion(.success(user))
//                } else {
//                    completion(.failure(NSError(domain: "Login", code: -1, userInfo: [NSLocalizedDescriptionKey: "Erro desconhecido ao criar o usuário."])))
//                }
//            }
//        }
//    }


//    func fetchLoggedInUserRecordID(completion: @escaping (Result<String, Error>) -> Void) {
//        CKContainer.default().fetchUserRecordID { recordID, error in
//            if let error = error {
//                completion(.failure(error))
//                return
//            }
//
//            if let recordID = recordID {
//                completion(.success(recordID.recordName))
//            } else {
//                completion(.failure(NSError(domain: "CloudKitError", code: -1, userInfo: [
//                    NSLocalizedDescriptionKey: "RecordID do usuário não encontrado."
//                ])))
//            }
//        }
//    }

//    func fetchReceivingUsers(completion: @escaping (Result<[ReceivingUser], Error>) -> Void) {
//        let query = CKQuery(recordType: "ReceivingUser", predicate: NSPredicate(value: true))
//        database.perform(query, inZoneWith: nil) { records, error in
//            DispatchQueue.main.async {
//                if let error = error {
//                    print("Erro ao buscar registros: \(error.localizedDescription)")
//                    completion(.failure(error))
//                } else if let records = records {
//                    if records.isEmpty {
//                        print("Nenhum registro encontrado.")
//                    } else {
//                        print("Registros encontrados: \(records)")
//                    }
//                    let users = records.compactMap { record in
//                        return ReceivingUser(record: record)
//                    }
//                    completion(.success(users))
//                }
//            }
//        }
//    }


//    func fetchAllReceivingUsers(completion: @escaping (Result<[ReceivingUser], Error>) -> Void) {
//
//        // Cria a operação para buscar registros
//        let fetchOperation = CKFetchRecordsOperation(recordIDs: []) // Deixa em branco para buscar todos os registros
//
//        fetchOperation.perRecordCompletionBlock = { record, recordID, error in
//            if let error = error {
//                print("Erro ao buscar registro: \(error.localizedDescription)")
//            } else if let record = record {
//                // Aqui você pode criar o objeto ReceivingUser com o record
//                let receivingUser = ReceivingUser(record: record)
//                print("Recebido usuário: \(receivingUser)")
//            }
//        }
//
//        fetchOperation.fetchRecordsCompletionBlock = { records, error in
//            if let error = error {
//                completion(.failure(error))
//            } else if let records = records {
//                // Cria uma lista de ReceivingUsers a partir dos records
//                let users = records.compactMap { (_, record) in
//                    return ReceivingUser(record: record)
//                }
//                completion(.success(users))
//            }
//        }
//
//        // Executa a operação
//        database.add(fetchOperation)
//    }


//    func fetchOrdersByReceiver(byUserID userID: String, completion: @escaping (Result<[Order], Error>) -> Void) {
//        // Cria a referência do receiver
//        let receiverReference = CKRecord.Reference(recordID: CKRecord.ID(recordName: userID), action: .none)
//
//        // Definir o predicado para filtrar apenas pedidos com esse receiver
//        let predicate = NSPredicate(format: "receiver == %@", receiverReference)
//
//        // Criar a query
//        let query = CKQuery(recordType: "Order", predicate: predicate)
//
//        // Executa a consulta
//        database.perform(query, inZoneWith: nil) { records, error in
//            if let error = error {
//                print("Erro ao buscar os pedidos: \(error.localizedDescription)")
//                completion(.failure(error))
//                return
//            }
//
//            guard let records = records, !records.isEmpty else {
//                print("Nenhum pedido encontrado.")
//                completion(.success([])) // Retorna um array vazio se não encontrar nenhum pedido
//                return
//            }
//
//            var orders: [Order] = []
//            let dispatchGroup = DispatchGroup()
//
//            for record in records {
//                dispatchGroup.enter()
//
//                // Extração dos dados principais do pedido
//                guard let objectName = record["objectName"] as? String,
//                      let orderDate = record["orderDate"] as? Date,
//                      let totalAmount = record["totalAmount"] as? Double,
//                      let paymentMethod = record["paymentMethod"] as? String,
//                      let statusRawValue = record["status"] as? String,
//                      let deliveryAddress = record["deliveryAddress"] as? String,
//                      let latitude = record["latitude"] as? Double,
//                      let longitude = record["longitude"] as? Double,
//                      let size = record["size"] as? String,
//                      let status = OrderStatus(rawValue: statusRawValue),
//                      let buyerReference = record["buyer"] as? CKRecord.Reference else {
//                    print("Erro: Campos obrigatórios ausentes no pedido.")
//                    dispatchGroup.leave()
//                    continue
//                }
//
//                // Variáveis locais para o comprador e receptor
//                var buyer: BuyingUser?
//                var receiver: ReceivingUser?
//
//                // Busca o comprador
//                dispatchGroup.enter()
//                self.fetchUserById(userId: buyerReference.recordID.recordName) { result in
//                    switch result {
//                    case .success(let foundBuyer):
//                        buyer = foundBuyer
//                    case .failure(let error):
//                        print("Erro ao buscar comprador: \(error.localizedDescription)")
//                    }
//                    dispatchGroup.leave()
//                }
//
//                // Busca o receptor
//                dispatchGroup.enter()
//                self.fetchReceivingUserById(userId: userID) { result in
//                    switch result {
//                    case .success(let foundReceiver):
//                        receiver = foundReceiver
//                    case .failure(let error):
//                        print("Erro ao buscar receptor: \(error.localizedDescription)")
//                    }
//                    dispatchGroup.leave()
//                }
//
//                // Aguarda as buscas antes de criar o pedido
//                dispatchGroup.notify(queue: .main) {
//                    guard let validBuyer = buyer, let validReceiver = receiver else {
//                        print("Erro: Comprador ou receptor inválidos.")
//                        dispatchGroup.leave()
//                        return
//                    }
//
//                    // Inicializa o pedido
//                    let order = Order(
//                        objectName: objectName,
//                        orderDate: orderDate,
//                        buyer: validBuyer,
//                        receiver: validReceiver,
//                        orderCollectionPoint: nil,
//                        totalAmount: totalAmount,
//                        paymentMethod: paymentMethod,
//                        status: status,
//                        trackingNumber: record["trackingNumber"] as? String,
//                        deliveryAddress: deliveryAddress,
//                        latitude: latitude,
//                        longitude: longitude,
//                        size: size,
//                        notes: record["notes"] as? String
//                    )
//
//                    // Busca ponto de coleta se existir
//                    if let collectionPointReference = record["orderCollectionPoint"] as? CKRecord.Reference {
//                        dispatchGroup.enter()
//                        self.fetchCollectionPoints { result in
//                            switch result {
//                            case .success(let points):
//                                if let point = points.first(where: { $0.pointID == collectionPointReference.recordID.recordName }) {
//                                    order.orderCollectionPoint = point
//                                }
//                            case .failure(let error):
//                                print("Erro ao buscar ponto de coleta: \(error.localizedDescription)")
//                            }
//                            dispatchGroup.leave()
//                        }
//                    }
//
//                    // Adiciona o pedido à lista
//                    orders.append(order)
//                    dispatchGroup.leave()
//                }
//            }
//
//            // Finaliza quando todas as operações forem concluídas
//            dispatchGroup.notify(queue: .main) {
//                completion(.success(orders))
//            }
//        }
//    }
//Original
//    func fetchAddress(from reference: CKRecord.Reference, completion: @escaping (Address?) -> Void) {
//        database.fetch(withRecordID: reference.recordID) { record, error in
//            if let error = error {
//                print("Erro ao buscar endereço: \(error.localizedDescription)")
//                completion(nil)
//                return
//            }
//
//            // Log para inspecionar o registro retornado
//            if let record = record {
//                print("Registro do endereço recuperado: \(record)")
//            } else {
//                print("Nenhum registro de endereço foi encontrado.")
//            }
//
//            guard let record = record,
//                  let street = record["street"] as? String,
//                  let number = record["number"] as? String,
//                  let complement = record["complement"] as? String,
//                  let city = record["city"] as? String,
//                  let neighbourhood = record["neighbourhood"] as? String,
//                  let state = record["state"] as? String,
//                  let postalCode = record["postalCode"] as? String,
//                  let country = record["country"] as? String else {
//                print("Campos obrigatórios ausentes no registro de endereço.")
//                completion(nil)
//                return
//            }
//
//            let address = Address(street: street, number: number, neighbourhood: neighbourhood, complement: complement, city: city, state: state, postalCode: postalCode, country: country)
//            print("Endereço criado: \(address)")
//            completion(address)
//        }
//    }

//    func saveReceivingUser(user: ReceivingUser, userID: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
//
//        // Salvar o registro de endereço
//        let addressRecord = CKRecord(recordType: "Address")
//        addressRecord["street"] = user.adress.street as CKRecordValue
//        addressRecord["number"] = user.adress.number as CKRecordValue
//        addressRecord["city"] = user.adress.city as CKRecordValue
//        addressRecord["neighborhood"] = user.adress.neighbourhood as CKRecordValue
//        addressRecord["complement"] = user.adress.complement as CKRecordValue? ?? "" as CKRecordValue
//        addressRecord["state"] = user.adress.state as CKRecordValue
//        addressRecord["postalCode"] = user.adress.postalCode as CKRecordValue
//        addressRecord["country"] = user.adress.country as CKRecordValue
//
//        database.save(addressRecord) { savedAddressRecord, error in
//            if let error = error {
//                print("Erro ao salvar o endereço: \(error.localizedDescription)")
//                completion(.failure(error))
//                return
//            }
//
//            // Criar referência do endereço
//            let addressReference = CKRecord.Reference(record: savedAddressRecord!, action: .deleteSelf)
//
//            // Salvar o registro de CollectionPoint
//            let collectionPointRecord = CKRecord(recordType: "CollectionPoint")
//            collectionPointRecord["address"] = addressReference
//            collectionPointRecord["latitude"] = user.collectionPoint.latitude as CKRecordValue
//            collectionPointRecord["longitude"] = user.collectionPoint.longitude as CKRecordValue
//            collectionPointRecord["capacity"] = user.collectionPoint.capacity as CKRecordValue
//            collectionPointRecord["operatingHours"] = user.collectionPoint.operatingHours as CKRecordValue
//            collectionPointRecord["ratings"] = user.collectionPoint.ratings as CKRecordValue
//
//            self.database.save(collectionPointRecord) { savedCollectionPointRecord, error in
//                if let error = error {
//                    print("Erro ao salvar o ponto de coleta: \(error.localizedDescription)")
//                    completion(.failure(error))
//                    return
//                }
//
//                // Criar referência do ponto de coleta
//                let collectionPointReference = CKRecord.Reference(record: savedCollectionPointRecord!, action: .deleteSelf)
//
//                // Salvar o registro de ReceivingUser
//                let userRecord = CKRecord(recordType: "ReceivingUser")
//                userRecord["id"] = user.id as CKRecordValue
//                userRecord["CPF"] = user.CPF as CKRecordValue
//                userRecord["name"] = user.name as CKRecordValue
//                userRecord["phone"] = user.phone as CKRecordValue
//                userRecord["email"] = user.email as CKRecordValue
//                userRecord["password"] = user.password as CKRecordValue
//                userRecord["latitude"] = user.latitude as CKRecordValue
//                userRecord["longitude"] = user.longitude as CKRecordValue
//                userRecord["identifyVerified"] = user.identifyVerified as CKRecordValue
//                userRecord["collectionPoint"] = collectionPointReference
//
//                // Salvar o usuário no CloudKit
//                self.database.save(userRecord) { savedUserRecord, error in
//                    if let error = error {
//                        print("Erro ao salvar o usuário: \(error.localizedDescription)")
//                        completion(.failure(error))
//                        return
//                    }
//
//                    print("Usuário salvo com sucesso.")
//                    completion(.success(savedUserRecord!))
//                }
//            }
//        }
//    }

//    func saveAddress(_ address: Address, completion: @escaping (Result<CKRecord, Error>) -> Void) {
//        let addressRecord = CKRecord(recordType: "Address")
//        addressRecord["street"] = address.street as CKRecordValue
//        addressRecord["number"] = address.number as CKRecordValue
//        addressRecord["city"] = address.city as CKRecordValue
//        addressRecord["neighborhood"] = address.neighbourhood as CKRecordValue
//        addressRecord["complement"] = address.complement as CKRecordValue? ?? "" as CKRecordValue
//        addressRecord["state"] = address.state as CKRecordValue
//        addressRecord["postalCode"] = address.postalCode as CKRecordValue
//        addressRecord["country"] = address.country as CKRecordValue
//
//        database.save(addressRecord) { record, error in
//            if let error = error {
//                print("Erro ao salvar endereço: \(error.localizedDescription)")
//                completion(.failure(error))
//            } else {
//                completion(.success(record!))
//            }
//        }
//    }

//    func updateCollectionPointWithReceiver(_ collectionPointRecord: CKRecord, receiverReference: CKRecord.Reference, completion: @escaping (Result<CKRecord, Error>) -> Void) {
//        collectionPointRecord["associatedReceiver"] = receiverReference
//        print("Receiver Reference ID:", receiverReference.recordID.recordName)
//
//        database.save(collectionPointRecord) { updatedRecord, error in
//            if let error = error {
//                print("Erro ao atualizar ponto de coleta: \(error.localizedDescription)")
//                completion(.failure(error))
//            } else if let updatedRecord = updatedRecord {
//                print("Ponto de coleta atualizado com sucesso.")
//                completion(.success(updatedRecord))
//            }
//        }
//    }

// Função para atualizar o ponto de coleta com a referência do receiver Original
//    func updateCollectionPointWithReceiver(_ collectionPointRecord: CKRecord, receiverReference: CKRecord.Reference, completion: @escaping (Result<CKRecord, Error>) -> Void) {
//        collectionPointRecord["associatedReceiver"] = receiverReference.recordID.recordName
//        print("Receiver Reference ID:", receiverReference.recordID.recordName)
//
//        self.database.save(collectionPointRecord) { updatedRecord, error in
//            if let error = error {
//                print("Erro ao atualizar ponto de coleta: \(error.localizedDescription)")
//                completion(.failure(error))
//            } else {
//                completion(.success(updatedRecord!))
//            }
//        }
//    }


//Original
//    func saveReceivingUser(user: ReceivingUser, userID: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
//
//        let addressRecord = CKRecord(recordType: "Address")
//        addressRecord["street"] = user.adress.street as CKRecordValue
//        addressRecord["number"] = user.adress.number as CKRecordValue
//        addressRecord["city"] = user.adress.city as CKRecordValue
//        addressRecord["neighborhood"] = user.adress.neighbourhood as CKRecordValue
//        addressRecord["complement"] = user.adress.complement as CKRecordValue? ?? "" as CKRecordValue
//        addressRecord["state"] = user.adress.state as CKRecordValue
//        addressRecord["postalCode"] = user.adress.postalCode as CKRecordValue
//        addressRecord["country"] = user.adress.country as CKRecordValue
//
//        database.save(addressRecord) { savedAddressRecord, error in
//            if let error = error {
//                print("Erro ao salvar o endereço: \(error.localizedDescription)")
//                completion(.failure(error))
//                return
//            }
//
//            let addressReference = CKRecord.Reference(record: savedAddressRecord!, action: .deleteSelf)
//
//            let collectionPointRecord = CKRecord(recordType: "CollectionPoint")
//            collectionPointRecord["address"] = addressReference
//            collectionPointRecord["latitude"] = user.collectionPoint.latitude as CKRecordValue
//            collectionPointRecord["longitude"] = user.collectionPoint.longitude as CKRecordValue
//            collectionPointRecord["capacity"] = user.collectionPoint.capacity as CKRecordValue
//            collectionPointRecord["operatingHours"] = user.collectionPoint.operatingHours as CKRecordValue
//            collectionPointRecord["ratings"] = user.collectionPoint.ratings as CKRecordValue
////            collectionPointRecord["collectionPointCurrentOrders"] = user.collectionPoint.collectionPointCurrentOrders as CKRecordValue
//
//            self.database.save(collectionPointRecord) { savedCollectionPointRecord, error in
//                if let error = error {
//                    print("Erro ao salvar o ponto de coleta: \(error.localizedDescription)")
//                    completion(.failure(error))
//                    return
//                }
//
//                let collectionPointReference = CKRecord.Reference(record: savedCollectionPointRecord!, action: .deleteSelf)
//
//                let userRecord = CKRecord(recordType: "ReceivingUser")
//                userRecord["id"] = user.id as CKRecordValue
//                userRecord["CPF"] = user.CPF as CKRecordValue
//                userRecord["name"] = user.name as CKRecordValue
//                userRecord["phone"] = user.phone as CKRecordValue
//                userRecord["email"] = user.email as CKRecordValue
//                userRecord["password"] = user.password as CKRecordValue
//                userRecord["latitude"] = user.latitude as CKRecordValue
//                userRecord["longitude"] = user.longitude as CKRecordValue
//                userRecord["identifyVerified"] = user.identifyVerified as CKRecordValue
////                userRecord["availability"] = user.availability as CKRecordValue
////                userRecord["mediumRate"] = user.mediumRate as CKRecordValue
////                userRecord["comments"] = user.comments as CKRecordValue
////                userRecord["storageCapacity"] = user.storageCapacity as CKRecordValue
////                userRecord["packagesTipe"] = user.packagesTipe as CKRecordValue
////                userRecord["storageConditions"] = user.storageConditions as CKRecordValue
////                userRecord["receivingUserCurrentStatus"] = user.receivingUserCurrentStatus as CKRecordValue
////                userRecord["documents"] = user.documents as CKRecordValue
////                userRecord["recievedPackagesHistory"] = user.recievedPackagesHistory as CKRecordValue
////                userRecord["receivingUserCurrentOrders"] = user.receivingUserCurrentOrders as CKRecordValue
//                userRecord["address"] = addressReference
//                userRecord["collectionPoint"] = collectionPointReference
//
//                self.database.save(userRecord) { savedUserRecord, error in
//                    if let error = error {
//                        print("Erro ao salvar o usuário: \(error.localizedDescription)")
//                        completion(.failure(error))
//                        return
//                    }
//
//                    print("Usuário salvo com sucesso.")
//                    completion(.success(savedUserRecord!))
//                }
//            }
//        }
//    }


