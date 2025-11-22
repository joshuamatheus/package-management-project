import SwiftUI
import DesignSystem_Final

struct MyCollectionPointView: View {
    
    @EnvironmentObject var router: Router
    @State private var navigate = false
    @State private var collectionPointAdress: String = "R. blablabla. 395"
    @State private var storageCapacity: String = "100 m3"
    @State private var totalRevenue: String = "R$ 1.000,00"
    @State private var ordersReceived: String = "2.130"
    @State private var requestsReceived: String = "2.200"
    @State private var requestsAccepted: String = "2.130"
    @State private var requestsDenied: String = "70"
    @State private var storageUsagePercentage: Double = 0.75
    @State private var rating: Double = 4.3
    @State private var totalRatings: Int = 100
    @State private var ratingDistribution: [Int] = [60, 25, 10, 3, 2]
    
    
    var body: some View {
        
        ZStack{
            
            List {
                Section(header: Text("ARMAZENAMENTO")) {
                   
                    HStack {
                        Spacer()
                        DiskChart(percentage: storageUsagePercentage)
                        
                            .padding(.top)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section(header: Text("MEUS DADOS")) {
                        infoRow(title: "Endereço:", value: collectionPointAdress)
                        infoRow(title: "Armazenamento:", value: storageCapacity)
                }
                
                Section(header: Text("ESTATÍSTICAS")) {
                    infoRow(title: "Faturamento total:", value: totalRevenue)
                    infoRow(title: "Encomendas recebidas:", value: ordersReceived)
                }
                
                Section() {
                    infoRow(title: "Solicit. recebidas:", value: requestsReceived)
                    infoRow(title: "Solicit. aceitas:", value: requestsAccepted)
                    infoRow(title: "Solicit. negadas:", value: requestsDenied)
                }
                
                
                Section(header: Text("AVALIAÇÕES")) {
                    RatingsCard(rating: rating, totalRatings: totalRatings, distribution: ratingDistribution)
                        .frame(maxWidth: GlobalVariables.screenWidth, alignment: .center)
                        .listRowBackground(Color.clear)
                }
                
            }
            
        }
        .navigationTitle("Meu Ponto de Coleta")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
        .navigationBarItems(leading: Button(action: {
                router.goBack()
//                navigate = true
            }) {
                Image(systemName: "chevron.backward")
                Text("Ajustes")
            }, trailing: Button(action: {
                //inserir ação de edição aqui
            }) {
                Text("Editar")
            }
        )
        
    }
    
    @ViewBuilder
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.trailing)
        }
    }
    
}
    

