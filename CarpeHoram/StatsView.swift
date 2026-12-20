//
//  StatsView.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI

struct StatsView: View {
    var body: some View {
        
        ZStack {
            Color.lightVellum.edgesIgnoringSafeArea(.all)
            
            VStack {
                
                Text("Analitycs")
                    .font(.custom("Palatino", size: 55))
                    .bold()
                    .foregroundColor(.ink)
                
                Text("REVIEW YOUR EFFORT HERE")
                    .font(.custom("SF Pro", size: 20))
                    .fontWeight(.ultraLight)
                
            }
        }
    }
}

#Preview {
    StatsView()
}
