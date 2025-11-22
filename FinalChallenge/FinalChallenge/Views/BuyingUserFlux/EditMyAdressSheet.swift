import SwiftUI
import CoreLocation
import DesignSystem_Final

struct EditMyAdressSheet: View {
    
    @Environment(\.dismiss) var dismiss
    @Binding var manualAddress: String?
    @State private var street: String = ""
    @State private var number: String = ""
    @State private var complement: String = ""
    @State private var neighbourhood: String = ""
    @State private var city: String = ""
    @State private var state: String = ""
    var onSave: (String) -> Void
    var onUseCurrentLocation: () -> Void
    
    var isFormValid: Bool {
        // Validação: todos os campos devem estar preenchidos.
        !street.isEmpty && !number.isEmpty && !neighbourhood.isEmpty && !city.isEmpty && !state.isEmpty
    }
    
    var body: some View {
        
        ZStack {
            Form {
                Button(action: {
                    onUseCurrentLocation()
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.accentColor)
                        Text("Usar minha localização")
                            .font(Tipografias.shared.callout)
                            .foregroundColor(.accentColor)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Section {
                    TextField("Nome da rua", text: $street)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Número do lugar", text: $number)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)
                    
                    TextField("Complemento (opcional)", text: $complement)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Bairro", text: $neighbourhood)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Cidade", text: $city)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Estado", text: $state)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
        .navigationTitle("Editar Localização")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarItems(trailing: Button(action: {
            let fullAddress = "\(street), \(number), \(neighbourhood), \(city), \(state)"
                        onSave(fullAddress)
                        dismiss()
        }) {
            Text("Confirmar")
                .lineLimit(1)
                .frame(maxWidth: 100)
        }
        .disabled(!isFormValid))
        
        
    }
    
}
