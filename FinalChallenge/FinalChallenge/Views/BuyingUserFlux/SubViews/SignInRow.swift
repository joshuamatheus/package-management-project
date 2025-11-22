import SwiftUI
import DesignSystem_Final

struct SignInRow: View {
    
    let label: String
    @Binding var value: String
    var isSecure: Bool = false
    
    var body: some View {
        
        Section(header:
                    Text(label)
                        .font(Tipografias.shared.callout)
                        .textCase(nil)
                        .foregroundStyle(.black)
        ) {
            if isSecure{
                SecureField(label, text: $value)
                    .multilineTextAlignment(.leading)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                  //  .foregroundColor(.gray)
            } else{
                TextField(label, text: $value)
                    .multilineTextAlignment(.leading)
                    .disableAutocorrection(true)
                    .textInputAutocapitalization(.never)
                   // .foregroundColor(.gray)

            }
        }
        .listSectionSeparator(.hidden)
        
    }
    
}
