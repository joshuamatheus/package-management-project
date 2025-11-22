import SwiftUI

struct ProfileRow: View {
    let label: String
    @Binding var value: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
            Spacer()
            if isSecure {
                SecureField(label, text: $value)
                    .multilineTextAlignment(.trailing)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .foregroundColor(.gray)
            } else {
                TextField(label, text: $value)
                    .multilineTextAlignment(.trailing)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .foregroundColor(.gray)

            }
        }
    }
}
