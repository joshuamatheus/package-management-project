import SwiftUI
import DesignSystem_Final

struct ActionButtonsView: View {
    var phoneLabel: String
    var messageLabel: String
    var favoriteLabel: String
    
    var body: some View {
        HStack(spacing: 12) {
            actionButton(label: phoneLabel, icon: "phone.fill", action: {
                print("\(phoneLabel) pressionado")
                    // Adicione a lógica para "Ligar" aqui
            })
            
            actionButton(label: messageLabel, icon: "message.fill", action: {
                print("\(messageLabel) pressionado")
                    // Adicione a lógica para "Mensagem" aqui
            })
            
            actionButton(label: favoriteLabel, icon: "star.fill", action: {
                print("\(favoriteLabel) pressionado")
                    // Adicione a lógica para "Favoritar" aqui
            })
        }
        .padding(.horizontal)
    }
    
        // Função para criar um botão de ação reutilizável
    func actionButton(label: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon)
                .font(Font.custom("SF Pro", size: 14))
                .foregroundColor(.white)
                .padding(.vertical, 16)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity)
                .background(Color(Cores.primaryAccent.color))
                .cornerRadius(40)
        }
    }
}

#Preview {
    ActionButtonsView(
        phoneLabel: "Ligar",
        messageLabel: "Mensagem",
        favoriteLabel: "Favoritar"
    )
}
