import SwiftUICore
import DeveloperToolsSupport
import SwiftUI
import DesignSystem_Final

struct CodigoEntregaSheetView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView{
            VStack{
               // Text("Aberti")
                EntregaRow()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Verificar Pedido")
                        .font(
                            Font.custom("SF Pro", size: 20)
                                .weight(.semibold)
                            )
                }
            }
            .background(Color.black.opacity(0.5))
        }
    }
}

struct EntregaRow: View {
    var namesDest: [String] = ["Caio", "Joao", "Joshua", "Pam"]
    @State var selectedName: String = "Caio"
    @State private var isPickerPresented = false
    
    var body: some View {
        NavigationView{
            VStack(alignment: .center){
                Button(action: {
                    isPickerPresented.toggle()
                }) {
                    HStack{
                        Image(systemName: isPickerPresented ? "chevron.up" : "chevron.down")
                            .padding(.leading, 10)
                        
                        Text(selectedName)
                            .font(.title)
                            .padding()
                        
                        Spacer()
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).stroke(Color.gray, lineWidth: 1))
                }
                .padding(.horizontal)
                if isPickerPresented {
                    VStack{
                        
                    }
                        
                }
                    ForEach(namesDest, id: \.self) { name in
                                Button(action: {
                                    selectedName = name
                                    isPickerPresented = false // Fechar o Picker após seleção
                                }) {
                                    HStack{
                                        Text(name)
                                            .foregroundColor(.primary)
                                            .padding()
                                        Spacer()
                                    }
                                    .background(RoundedRectangle(cornerRadius: 10).stroke(Color.gray, lineWidth: 1))
                                }
                                .padding(.horizontal)
                            }
                        }
                        .transition(.move(edge: .top)) // Transição suave
            }
        .animation(.easeInOut, value: isPickerPresented) // Animar a transição
        }
}

struct ValidarEntrega_Preview: PreviewProvider {
    static var previews: some View {
        CodigoEntregaSheetView()
    }
}

/*
 @State private var selectedOption = "Opção 1"
     @State private var isPickerPresented = false
     
     let options = ["Opção 1", "Opção 2", "Opção 3", "Opção 4"]
     
     var body: some View {
         VStack {
     --        if isPickerPresented {
      --           VStack {
        --             ForEach(options, id: \.self) { option in
             --            Button(action: {
               --              selectedOption = option
                 --            isPickerPresented = false // Fechar o Picker após seleção
                  --       }) {
                    --         HStack {
                      --           Text(option)
                      --               .foregroundColor(.primary)
                        --             .padding()
                         --[        Spacer()
                          --   }
                       --      .background(RoundedRectangle(cornerRadius: 10).stroke(Color.gray, lineWidth: 1))
                       --  }
                       --  .padding(.horizontal)
                   --  }
               --  }
                -- .transition(.move(edge: .top)) // Transição suave
            -- }
         }
         .animation(.easeInOut, value: isPickerPresented) // Animar a transição
     }
 
 */
