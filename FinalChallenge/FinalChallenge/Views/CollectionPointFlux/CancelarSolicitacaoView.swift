import Foundation
import SwiftUI

public struct CancelarSolicitacaoView: View {
    @State private var isPresented = false
    
    public var body: some View {
        Button("Show alert") {
        // Some action that causes isPresented to change
            isPresented = true
        }
        .alert("Você deseja cancelar o pedido?", isPresented: $isPresented) {
        Button("Negar solicitação", role: .destructive) {
        // action here
           
        }
        Button("Cancelar ", role: .cancel) {
        // action here
        }
        } message: {
        Text("Após negar esse pedido, a solicitação será cancelada e não poderá ser desfeita")
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        CancelarSolicitacaoView()
    }
}
