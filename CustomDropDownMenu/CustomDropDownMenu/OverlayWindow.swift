//
//  OverlayWindow.swift
//  CustomDropDownMenu
//
//  Created by Sergey Strelkov on 4/2/26.
//

import SwiftUI
import UIKit

@MainActor
final class OverlayWindow {
    private var window: UIWindow?
    
    func show<Content: View>(content: Content) {
        guard let scene = UIApplication.shared
            .connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else { return }
        
        let host = UIHostingController(rootView: content)
        host.view.backgroundColor = .clear
        
        let window = UIWindow(windowScene: scene)
        window.backgroundColor = .clear
        window.windowLevel = .alert + 1
        window.rootViewController = host
        window.isHidden = false
        
        self.window = window
    }
    
    func hide() {
        self.window?.isHidden = true
        self.window = nil
    }
}
