//
//  CustomDropDownMenu.swift
//  CustomDropDownMenu
//
//  Created by Sergey Strelkov on 4/2/26.
//

import SwiftUI

struct CustomDropDownMenu<Button: View, Menu: View>: View {
    @State private var overlayWindow = OverlayWindow()
    @State private var anchor: CGRect = .zero
    
    @Binding var isPresented: Bool
    
    let button: () -> Button
    let menu: () -> Menu
    
    var body: some View {
        button()
            .contentShape(Rectangle())
            .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) },
                              action: { anchor = $0 })
            .onTapGesture {
                isPresented.toggle()
            }
            .onChange(of: isPresented) { _, newValue in
                if newValue {
                    overlayWindow.show(
                        content: CustomDropDownOverlayView(
                            isWindowPresented: $isPresented,
                            overlayWindow: overlayWindow,
                            anchorInGlobal: anchor,
                            menu: menu
                        )
                    )
                }
            }
    }
}

// MARK: - Preview

#Preview {
    @Previewable @State var isOpen = false
    
    VStack {
        Spacer()
        
        HStack {
            Spacer()
            
            CustomDropDownMenu(isPresented: $isOpen) {
                Image(systemName: "ellipsis")
                    .padding()
                    .background(Circle().fill(.blue.opacity(0.2)))
                
            } menu: {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(0..<30) { i in
                        Button("Item \(i)") {
                            isOpen = false
                        }
                    }
                }
                .padding()
            }
        }
        .padding()
        
        Spacer()
        Spacer()
    }
}
