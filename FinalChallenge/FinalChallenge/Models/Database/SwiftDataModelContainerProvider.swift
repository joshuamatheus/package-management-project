import SwiftData

struct SwiftDataModelContainerProvider {
    
    static let shared: ModelContainer = {
            let schema = Schema([ReceivingUser.self, BuyingUser.self, Order.self, CollectionPoint.self, Review.self, Address.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            
            do {
                return try ModelContainer(for: schema, configurations: [config])
            } catch {
                fatalError("Erro ao inicializar o ModelContainer: \(error.localizedDescription)")
            }
        }()

}
