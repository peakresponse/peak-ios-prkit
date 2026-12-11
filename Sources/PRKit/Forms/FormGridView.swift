//
//  FormGridView.swift
//  PRKit
//
//  Created by Francis Li on 11/12/26.
//

import ObjectiveC
import UIKit

public extension UIView {
    private static var formGridSpanKey: UInt8 = 0
    private static var formGridOffsetKey: UInt8 = 0
    private static var fromGridBreakKey: UInt8 = 0

    var formGridSpan: Int {
        get {
            return (objc_getAssociatedObject(self, &Self.formGridSpanKey) as? Int) ?? 1
        }
        set {
            objc_setAssociatedObject(
                self,
                &Self.formGridSpanKey,
                newValue,
                .OBJC_ASSOCIATION_COPY_NONATOMIC
            )
        }
    }

    var formGridOffset: Int {
        get {
            return (objc_getAssociatedObject(self, &Self.formGridOffsetKey) as? Int) ?? 0
        }
        set {
            objc_setAssociatedObject(
                self,
                &Self.formGridOffsetKey,
                newValue,
                .OBJC_ASSOCIATION_COPY_NONATOMIC
            )
        }
    }

    var formGridBreak: Bool {
        get {
            return (objc_getAssociatedObject(self, &Self.fromGridBreakKey) as? Bool) ?? false
        }
        set {
            objc_setAssociatedObject(
                self,
                &Self.fromGridBreakKey,
                newValue,
                .OBJC_ASSOCIATION_COPY_NONATOMIC
            )
        }
    }
}

open class FormGridRowView: UIView {
    open weak var stackView: UIStackView!
    open var observations: [NSKeyValueObservation] = []

    public init() {
        super.init(frame: .zero)

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .top
        stackView.distribution = .fillEqually
        stackView.spacing = 16
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leftAnchor.constraint(equalTo: leftAnchor),
            stackView.rightAnchor.constraint(equalTo: rightAnchor),
            bottomAnchor.constraint(equalTo: stackView.bottomAnchor)
        ])
        self.stackView = stackView
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func addArrangedSubview(_ view: UIView) {
        let wrapperView = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        wrapperView.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: wrapperView.topAnchor),
            view.leftAnchor.constraint(equalTo: wrapperView.leftAnchor),
            view.rightAnchor.constraint(equalTo: wrapperView.rightAnchor),
            wrapperView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        observations.append(view.observe(\.isHidden, options: [.new]) { [weak self] _, _ in
            self?.updateVisibility()
        })
        stackView.addArrangedSubview(wrapperView)
        updateVisibility()
    }

    open func updateVisibility() {
        var isHidden = true
        for wrapperView in stackView.arrangedSubviews {
            if let view = wrapperView.subviews.first {
                isHidden = isHidden && view.isHidden
            }
        }
        self.isHidden = isHidden
    }
}

open class FormGridView: UIView {
    open weak var stackView: UIStackView!
    open var arrangedSubviews: [UIView] = []
    open var rows: [FormGridRowView] = []

    public init() {
        super.init(frame: .zero)

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leftAnchor.constraint(equalTo: leftAnchor),
            stackView.rightAnchor.constraint(equalTo: rightAnchor),
            bottomAnchor.constraint(equalTo: stackView.bottomAnchor)
        ])
        self.stackView = stackView
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    open func addArrangedSubview(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        arrangedSubviews.append(view)
    }

    open override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        if traitCollection.horizontalSizeClass != previousTraitCollection?.horizontalSizeClass {
            updateLayout()
        }
    }

    open func updateLayout() {
        for row in rows {
            row.removeFromSuperview()
        }
        rows.removeAll()
        var row: FormGridRowView!
        var rowCount = 2
        for view in arrangedSubviews {
            view.removeFromSuperview()
            if traitCollection.horizontalSizeClass == .regular {
                if view.formGridBreak && rowCount > 0 {
                    while rowCount < 2 {
                        row?.addArrangedSubview(UIView())
                        rowCount += 1
                    }
                    rowCount = 2
                }
                let span = view.formGridSpan
                var offset = view.formGridOffset
                while rowCount + span + offset > 2 {
                    while rowCount < 2 {
                        row?.addArrangedSubview(UIView())
                        if offset > 0 {
                            offset -= 1
                        }
                        rowCount += 1
                    }
                    rowCount = 0
                    row = FormGridRowView()
                    stackView.addArrangedSubview(row)
                    rows.append(row)
                }
                while offset > 0 {
                    row.addArrangedSubview(UIView())
                    offset -= 1
                    rowCount += 1
                }
                row?.addArrangedSubview(view)
                rowCount += span
            } else {
                stackView.addArrangedSubview(view)
            }
        }
        while rowCount < 2 {
            row?.addArrangedSubview(UIView())
            rowCount += 1
        }
    }
}
