//
//  ProductListView.swift
//  OnlineStoreTCA
//
//  Created by Pedro Rojas on 17/08/22.
//

import SwiftUI
import ComposableArchitecture

struct ProductListView: View {
    let store: StoreOf<ProductListDomain>

    var body: some View {
        NavigationView {
            WithPerceptionTracking {
                Group {
                    if store.isLoading {
                        ProgressView()
                            .frame(width: 100, height: 100)

                    } else if store.shouldShowError {
                        ErrorView(
                            message: "Oops, we couldn't fetch product list",
                            retryAction: { store.send(.fetchProducts) }
                        )
                        
                    } else {
                        List {
                            ForEachStore(
                                self.store.scope(
                                    state: \.productList,
                                    action: ProductListDomain.Action
                                        .product(id: action:)
                                )
                            ) {
                                ProductCell(store: $0)
                            }
                        }
                    }
                }
                .task {
                    store.send(.fetchProducts)
                }
                .navigationTitle("Products")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            store.send(.setCartView(isPresented: true))
                        } label: {
                            Text("Go to Cart")
                        }
                    }
                }
                .sheet(
                    isPresented: .init(
                        get: { store.shouldOpenCart },
                        set: { store.send(.setCartView(isPresented: $0)) }
                    )
                ) {
                    if let cartStore = store.scope(state: \.cartState, action: \.cart) {
                        CartListView(store: cartStore)
                    }
                }
                
            }
        }
    }
}

struct ProductListView_Previews: PreviewProvider {
    static var previews: some View {
        ProductListView(
            store: Store(
                initialState: ProductListDomain.State()
            ) {
                ProductListDomain(
                    fetchProducts: { Product.sample },
                    sendOrder: { _ in "OK" },
                    uuid: { UUID() }
                )
            }
        )
    }
}
