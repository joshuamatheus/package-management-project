import SwiftUI
import PassKit

struct PaymentButton: UIViewRepresentable {
    var action: () -> Void

    func makeUIView(context: Context) -> PKPaymentButton {
        let button = PKPaymentButton(paymentButtonType: .buy, paymentButtonStyle: .black)
        button.addTarget(context.coordinator, action: #selector(Coordinator.buttonTapped), for: .touchUpInside)
        return button
    }

    func updateUIView(_ uiView: PKPaymentButton, context: Context) {
        // Atualizar a view se necessário
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    class Coordinator: NSObject {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        @objc func buttonTapped() {
            action()
        }
    }
        
}

struct ApplePayView: View {
    @State private var paymentCompleted: Bool = false
    private let paymentHandler = PaymentHandler()
    @EnvironmentObject var router: Router
    @State private var navigate = false

    var body: some View {
        
        ZStack {
            
            PaymentButton{
                startPayment()
            }
            .frame(width: 200, height: 44)
            .cornerRadius(8)
        }
        .navigationTitle("Pagamento")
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
    
    func startPayment(){
        paymentHandler.startPayment { success in
            paymentCompleted = success
        }
    }
}

#Preview {
    ApplePayView()
}
