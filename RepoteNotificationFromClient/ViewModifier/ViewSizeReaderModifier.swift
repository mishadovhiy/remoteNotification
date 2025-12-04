//
//  ViewSizeReaderModifier.swift
//  mealPlanner
//
//  Created by Mykhailo Dovhyi on 24.09.2025.
//

import SwiftUI

struct ViewSizeReaderModifier: ViewModifier {
    var viewSize: Binding<CGSize>?
    var safeArea: Binding<EdgeInsets>?
    var position: Binding<CGPoint>?

    func body(content: Content) -> some View {
        content
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .onAppear {
                            viewSize?.wrappedValue = proxy.size
                            safeArea?.wrappedValue = proxy.safeAreaInsets
                            position?.wrappedValue = proxy.frame(in: .global).origin
                        }
                        .onChange(of: proxy.size) { newValue in
                            viewSize?.wrappedValue = proxy.size
                        }
                        .onChange(of: proxy.safeAreaInsets) { newValue in
                            safeArea?.wrappedValue = proxy.safeAreaInsets
                        }
                        .onChange(of: proxy.frame(in: .global).origin) { newValue in
                            position?.wrappedValue = proxy.frame(in: .global).origin

                        }
                }
            }
    }
}

