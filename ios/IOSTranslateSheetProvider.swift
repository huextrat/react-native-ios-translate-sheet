import SwiftUI
import UIKit

extension UIView {
    func pinEdges(to view: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: view.leadingAnchor),
            trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topAnchor.constraint(equalTo: view.topAnchor),
            bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// This file does not import React so that Swift Package Manager can build it in
// its own Swift target (see Package.swift). Events are plain closures and the
// React-specific glue lives in IOSTranslateSheetView.mm / IOSTranslateSheetViewManager.mm.
// The explicit Objective-C name keeps the class name stable whatever the Swift
// module is called (IOSTranslateSheet with CocoaPods, IOSTranslateSheetSwift with
// SwiftPM), which the hand-written declaration in IOSTranslateSheetView.mm relies on.
@objc(IOSTranslateSheetProvider)
public class IOSTranslateSheetProvider: UIView {
    private var props = Props()
    private var hostingController: UIHostingController<IOSTranslateSheet>?
    
    @objc public var text: String = "" {
        didSet {
            props.text = text
        }
    }
    
    @objc public var isPresented: Bool = false {
        didSet {
            props.isPresented = isPresented
            hostingController?.view.isHidden = !isPresented
        }
    }

    @objc public var hasReplacementAction: Bool = false {
        didSet {
            props.hasReplacementAction = hasReplacementAction
        }
    }
    
    @objc public var translateAnchorPointX: NSNumber = 0 {
        didSet {
          props.translateAnchorPointX = CGFloat(translateAnchorPointX.doubleValue)
        }
    }

    @objc public var translateAnchorPointY: NSNumber = 0 {
        didSet {
          props.translateAnchorPointY = CGFloat(translateAnchorPointY.doubleValue)
        }
    }

    @objc public var onHide: (([String: Any]) -> Void)? {
        didSet {
            props.onHide = { [weak self] in
                self?.onHide?([:])
            }
        }
    }

    @objc public var onReplacementAction: (([String: Any]) -> Void)? {
        didSet {
            props.onReplacementAction = { [weak self] text in
                self?.onReplacementAction?(["text": text])
            }
        }
    }
    
    /// Called once with the SwiftUI hosting controller, so the React side can
    /// attach it to the closest parent view controller.
    @objc public var onHostingControllerCreated: ((UIViewController) -> Void)?

    public override func layoutSubviews() {
        super.layoutSubviews()
        setupView()
    }
    
    private func setupView() {
        if self.hostingController != nil {
            return
        }
        
        self.hostingController = UIHostingController(
            rootView: IOSTranslateSheet(
                props: props
            )
        )
        
        if let hostingController = self.hostingController {
            hostingController.view.isHidden = !isPresented            
            addSubview(hostingController.view)
            hostingController.view.pinEdges(to: self)
            onHostingControllerCreated?(hostingController)
        }
    }
}
