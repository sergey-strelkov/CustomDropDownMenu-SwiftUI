//
//  CustomDropDownOverlayView.swift
//  CustomDropDownMenu
//
//  Created by Sergey Strelkov on 4/2/26.
//

import SwiftUI

struct CustomDropDownOverlayView<Menu: View>: View {
    struct Config {
        let spacing: CGFloat = 10
        let minHeight: CGFloat = 80
    }
    
    @Binding var isWindowPresented: Bool
    
    let overlayWindow: OverlayWindow
    let anchorInGlobal: CGRect
    let menu: () -> Menu
    
    @State private var isMenuPresented = false
    @State private var menuSize: CGSize = .zero
    
    let config = Config()
    
    var body: some View {
        GeometryReader { proxy in
            let spaceAbove = anchorInGlobal.minY - proxy.safeAreaInsets.top
            let spaceBelow = proxy.size.height - (anchorInGlobal.maxY - proxy.safeAreaInsets.top)
            
            let openDown = spaceBelow > spaceAbove
            let maxHeightRaw = openDown ? spaceBelow : spaceAbove
            let maxHeight = max(config.minHeight, maxHeightRaw)
            
            let safeHorizontal = (proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing) / 2 + config.spacing
            let maxWidth = proxy.size.width - safeHorizontal
            let x = clamp(anchorInGlobal.midX, min: menuSize.width / 2, max: maxWidth - menuSize.width / 2)
            
            let openDownY = min(anchorInGlobal.maxY + menuSize.height / 2, anchorInGlobal.maxY + maxHeight / 2)
            
            let openUpY = max(anchorInGlobal.minY - menuSize.height / 2, anchorInGlobal.minY - maxHeight / 2)
            
            let y = openDown ? openDownY : openUpY
            
            ZStack {
                dismissableView
                
                ScrollView(.vertical) {
                    menu()
                        .onGeometryChange(for: CGSize.self, of: { $0.size },
                                          action: { menuSize = $0 })
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(radius: 5)
                )
                .padding(config.spacing)
                .frame(height: min(menuSize.height, maxHeight))
                .clipped()
                .position(x: x, y: y)
                .scaleEffect(isMenuPresented ? 1 : 0.95)
                .opacity(isMenuPresented ? 1 : 0)
                
            }
            .ignoresSafeArea() // coordinate space global for usage anchorInGlobal
            .onAppear {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isMenuPresented = true
                }
            }
            .onChange(of: isWindowPresented) { _, value in
                if !value {
                    dismiss()
                }
            }
        }
    }
    
    private var dismissableView: some View {
        Color.black.opacity(0.1)
            .ignoresSafeArea()
            .opacity(isMenuPresented ? 1 : 0)
            .onTapGesture {
                dismiss()
            }
    }
    
    private func dismiss() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isMenuPresented = false
        } completion: {
            isWindowPresented = false
            overlayWindow.hide()
        }
    }
    
    private func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        Swift.max(min, Swift.min(value, max))
    }
}
