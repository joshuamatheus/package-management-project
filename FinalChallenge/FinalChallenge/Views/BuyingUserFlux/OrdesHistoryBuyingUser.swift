import SwiftUI

struct OrdesHistoryBuyingUser: View {
   
    @EnvironmentObject var router: Router
    @State private var navigate = false

    
    var body: some View {
        ZStack{
            Text(" ")
        }
        .navigationTitle("Histórico")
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
            Text("Ajustes")
        })
    }
        
    
}
