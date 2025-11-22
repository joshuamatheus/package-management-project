import SwiftUI
import DesignSystem_Final


struct DiskChart: View {
    
    let frameWidth = GlobalVariables.screenWidth*0.45
    let percentage: Double
    
    var body: some View {
        ZStack(alignment: .center){
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: 20)
            
            Circle()
                .trim(from: 0, to: percentage)
                .stroke(Color.accentColor, lineWidth: 20)
                .rotationEffect(.degrees(-90))
            
            Text("\(Int(percentage * 100))%")
                .font(.title)
                .bold()
                .foregroundColor(.black)
        }
        .frame(width: frameWidth, height: frameWidth )
    }
}
