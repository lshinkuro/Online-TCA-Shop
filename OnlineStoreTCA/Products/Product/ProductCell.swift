//
//  ProductCell.swift
//  OnlineStoreTCA
//
//  Created by Pedro Rojas on 20/08/22.
//

import SwiftUI
import ComposableArchitecture

struct ProductCell: View {
    let store: StoreOf<ProductDomain>

    var body: some View {
        VStack {
            AsyncImage(
                url: URL(string: store.product.imageString)
            ) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 300)
            } placeholder: {
                ProgressView()
                    .frame(height: 300)
            }

            VStack(alignment: .leading) {
                Text(store.product.title)
                HStack {
                    Text("$\(store.product.price.description)")
                        .font(.custom("AmericanTypewriter", size: 25))
                        .fontWeight(.bold)
                    Spacer()
                    AddToCartButton(
                        store: store.scope(
                            state: \.addToCartState,
                            action: ProductDomain.Action.addToCart
                        )
                    )
                }
            }
            .font(.custom("AmericanTypewriter", size: 20))
        }
        .padding(20)
    }
}
