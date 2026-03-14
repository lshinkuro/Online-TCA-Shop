//
//  CartListView.swift
//  OnlineStoreTCA
//
//  Created by Pedro Rojas on 18/08/22.
//

import SwiftUI
import ComposableArchitecture

struct CartListView: View {
    let store: StoreOf<CartListDomain>

    struct ViewState: Equatable {
        var cartItems: IdentifiedArrayOf<CartItemDomain.State>
        var totalPriceString: String
        var isPayButtonDisable: Bool
        var isRequestInProcess: Bool
        var confirmationAlert: AlertState<CartListDomain.Action>?
        var successAlert: AlertState<CartListDomain.Action>?
        var errorAlert: AlertState<CartListDomain.Action>?
        
        init(state: CartListDomain.State) {
            self.cartItems = state.cartItems
            self.totalPriceString = state.totalPriceString
            self.isPayButtonDisable = state.isPayButtonDisable
            self.isRequestInProcess = state.isRequestInProcess
            self.confirmationAlert = state.confirmationAlert
            self.successAlert = state.successAlert
            self.errorAlert = state.errorAlert
        }
    }
    
    struct PayButtonView: View {
        let title: String
        let isDisabled: Bool
        let onTap: () -> Void
        
        var body: some View {
            Button(action: onTap) {
                HStack(alignment: .center) {
                    Spacer()
                    Text(title)
                        .font(.custom("AmericanTypewriter", size: 30))
                        .foregroundColor(.white)
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(isDisabled ? Color.gray : Color.blue)
            .cornerRadius(10)
            .padding()
            .disabled(isDisabled)
        }
    }
    
    var body: some View {
        if store.cartItems.isEmpty {
            Text("Oops, your cart is empty! \n")
                .font(.custom("AmericanTypewriter", size: 25))
        } else {
            List {
                ForEachStore(
                    store.scope(
                        state: \.cartItems,
                        action: CartListDomain.Action
                            .cartItem(id:action:)
                    )
                ) {
                    CartCell(store: $0)
                }
            }
            .safeAreaInset(edge: .bottom) {
                PayButtonView(
                    title: "Pay \(store.totalPriceString)",
                    isDisabled: store.isPayButtonDisable,
                    onTap: { store.send(.didPressPayButton) }
                )
            }
            .navigationTitle("Cart")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        store.send(.didPressCloseButton)
                    } label: {
                        Text("Close")
                    }
                }
            }
            .onAppear {
                store.send(.getTotalPrice)
            }
        }
    }
}
