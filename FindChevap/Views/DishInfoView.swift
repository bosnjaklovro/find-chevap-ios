//
//  DishInfoView.swift
//  FindChevap
//
//  Created by Lovro Bošnjak on 07.12.2025..
//

import SwiftUI

struct DishInfoView: View {
    let dish: String

    var descriptionText: String {
        switch dish {
        case "cevapi":
            return "Ćevapi are grilled minced meat sausages, traditionally served with flatbread and onions. A staple of Bosnian cuisine."
        case "burek":
            return "Burek is a flaky pastry filled with meat, most often found in bakeries across Bosnia."
        case "sarma":
            return "Sarma consists of minced meat wrapped in fermented cabbage leaves, usually enjoyed as a traditional home-style dish."
        default:
            return ""
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {


            Text(descriptionText)
                .font(.body)

            NavigationLink {
                MapSearchView(preselectedDish: nil)
                    .onAppear {
                    }
            } label: {
                Text("Go to map")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
        .navigationTitle(dish.capitalized)
    }
}
