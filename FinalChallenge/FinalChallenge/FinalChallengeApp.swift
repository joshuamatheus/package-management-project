import SwiftUI
import SwiftData
import DesignSystem_Final

@main
struct FinalChallengeApp: App {
        
    
    var body: some Scene {
        WindowGroup {
            NavigationView {
                ProfileTypeSelectionView()
                
            }
            .tint(Color(Cores.primaryAccent.color))
            .preferredColorScheme(.light)
            .modelContainer(SwiftDataModelContainerProvider.shared)
            .environment(\.modelContext, SwiftDataModelContainerProvider.shared.mainContext)
            .environmentObject(Router())
            .environmentObject(ProfileType())

            
        }
    }
}

//extension FinalChallengeApp {
//    func resetLocalData() {
//        let fileManager = FileManager.default
//        
//        if let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
//            
//            print("Document Directory: \(documentsDirectory)")  // Exibe o diretório de documentos
//
//            do {
//                // Apagar todos os arquivos .sqlite e associados (jornal, wal)
//                let sqlitePaths = ["FinalChallenge.sqlite", "FinalChallenge.sqlite-shm", "FinalChallenge.sqlite-wal"]
//                
//                for sqlitePath in sqlitePaths {
//                    let sqliteFile = documentsDirectory.appendingPathComponent(sqlitePath)
//                    if fileManager.fileExists(atPath: sqliteFile.path) {
//                        try fileManager.removeItem(at: sqliteFile)
//                        print("Arquivo \(sqlitePath) removido com sucesso.")
//                    }
//                }
//            } catch {
//                print("Erro ao remover banco de dados local: \(error.localizedDescription)")
//            }
//        }
//    }
//    
//}
