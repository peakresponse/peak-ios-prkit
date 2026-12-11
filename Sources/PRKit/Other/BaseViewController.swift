//
//  BaseViewController.swift
//  PRKit
//
//  Created by Francis Li on 10/4/26.
//

import Foundation
import UIKit

open class BaseViewController: UIViewController {
    open weak var headerView: UIView!
    open weak var mainView: UIView!
    open weak var contentView: UIView!
    open var contentViewRightConstraint: NSLayoutConstraint!
    open weak var footerView: UIView!
    open var footerViewConstraints: [NSLayoutConstraint] = []
    open var isKeyboardShowing = false

    public init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }
    
    required public init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    open override func viewDidLoad() {
        super.viewDidLoad()

        let headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.preservesSuperviewLayoutMargins = true
        headerView.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        view.addSubview(headerView)
        let headerViewHeightConstraint = headerView.heightAnchor.constraint(equalToConstant: 0)
        headerViewHeightConstraint.priority = .defaultLow
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leftAnchor.constraint(equalTo: view.leftAnchor),
            headerView.rightAnchor.constraint(equalTo: view.rightAnchor),
            headerViewHeightConstraint
        ])
        self.headerView = headerView

        let mainView = UIView()
        mainView.translatesAutoresizingMaskIntoConstraints = false
        mainView.preservesSuperviewLayoutMargins = true
        mainView.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        view.addSubview(mainView)
        NSLayoutConstraint.activate([
            mainView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            mainView.leftAnchor.constraint(equalTo: view.leftAnchor),
            mainView.rightAnchor.constraint(equalTo: view.rightAnchor)
        ])
        self.mainView = mainView

        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        mainView.addSubview(contentView)
        let contentViewCenterXConstraint = contentView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        contentViewCenterXConstraint.priority = .defaultHigh
        let contentViewWidthConstraint = contentView.widthAnchor.constraint(equalTo: view.layoutMarginsGuide.widthAnchor)
        contentViewWidthConstraint.priority = .defaultHigh
        let contentViewRightConstraint = contentView.rightAnchor.constraint(lessThanOrEqualTo: view.rightAnchor, constant: -140)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: mainView.topAnchor),
            contentView.leftAnchor.constraint(greaterThanOrEqualTo: view.layoutMarginsGuide.leftAnchor),
            contentView.rightAnchor.constraint(lessThanOrEqualTo: view.layoutMarginsGuide.rightAnchor),
            contentView.widthAnchor.constraint(lessThanOrEqualToConstant: 780),
            contentView.bottomAnchor.constraint(equalTo: mainView.bottomAnchor),
            contentViewCenterXConstraint,
            contentViewWidthConstraint,
            contentViewRightConstraint
        ])
        self.contentView = contentView
        self.contentViewRightConstraint = contentViewRightConstraint

        let footerView = UIView()
        footerView.translatesAutoresizingMaskIntoConstraints = false
        footerView.preservesSuperviewLayoutMargins = true
        footerView.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        view.addSubview(footerView)
        let footerViewHeightConstraint = footerView.heightAnchor.constraint(equalToConstant: 0)
        footerViewHeightConstraint.priority = .defaultLow
        NSLayoutConstraint.activate([
            footerView.rightAnchor.constraint(equalTo: view.rightAnchor),
            footerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            footerViewHeightConstraint
        ])
        self.footerView = footerView
    }

    open override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateFooter()
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let defaultCenter = NotificationCenter.default
        defaultCenter.addObserver(self,
                                  selector: #selector(keyboardWillShowInternal(_:)),
                                  name: UIResponder.keyboardWillShowNotification,
                                  object: nil)
        defaultCenter.addObserver(self,
                                  selector: #selector(keyboardDidShow(_:)),
                                  name: UIResponder.keyboardDidShowNotification,
                                  object: nil)
        defaultCenter.addObserver(self,
                                  selector: #selector(keyboardWillHide(_:)),
                                  name: UIResponder.keyboardWillHideNotification,
                                  object: nil)
        defaultCenter.addObserver(self,
                                  selector: #selector(keyboardDidHide(_:)),
                                  name: UIResponder.keyboardDidHideNotification,
                                  object: nil)
    }

    @objc open func keyboardWillShowInternal(_ notification: Notification) {
        guard let frame = notification.userInfo?["UIKeyboardFrameEndUserInfoKey"] as? CGRect, frame.height > 0 else { return }
        keyboardWillShow(notification)
    }

    @objc open func keyboardWillShow(_ notification: Notification) {
        if !isKeyboardShowing {
            isKeyboardShowing = true
            updateFooter()
        }
    }

    @objc open func keyboardDidShow(_ notification: Notification) {
        if let firstResponder = view.firstResponder, let scrollView = view.firstView(of: UIScrollView.self) as? UIScrollView {
            var rect = firstResponder.convert(firstResponder.bounds, to: scrollView)
            rect.origin.y += 16
            scrollView.scrollRectToVisible(rect, animated: true)
        }
    }

    @objc open func keyboardWillHide(_ notification: Notification) {
        isKeyboardShowing = false
        updateFooter()
    }

    @objc open func keyboardDidHide(_ notification: Notification) {

    }

    open override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        let defaultCenter = NotificationCenter.default
        defaultCenter.removeObserver(self,
                                     name: UIResponder.keyboardWillShowNotification,
                                     object: nil)
        defaultCenter.removeObserver(self,
                                     name: UIResponder.keyboardDidShowNotification,
                                     object: nil)
        defaultCenter.removeObserver(self,
                                     name: UIResponder.keyboardWillHideNotification,
                                     object: nil)
        defaultCenter.removeObserver(self,
                                     name: UIResponder.keyboardDidHideNotification,
                                     object: nil)
    }

    open func hideFooter() {
        footerView.isHidden = true
        updateFooter()
    }

    open func showFooter() {
        footerView.isHidden = false
        updateFooter()
    }

    open func updateFooter() {
        NSLayoutConstraint.deactivate(footerViewConstraints)
        footerViewConstraints.removeAll()
        updateFooterConstraints()
        NSLayoutConstraint.activate(footerViewConstraints)
    }

    open func updateFooterConstraints() {
        let bounds = view.screen?.bounds ?? view.bounds
        if bounds.size.width > bounds.size.height && traitCollection.horizontalSizeClass == .regular {
            contentViewRightConstraint.isActive = true
            if isKeyboardShowing {
                footerViewConstraints.append(mainView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor))
            } else {
                footerViewConstraints.append(mainView.bottomAnchor.constraint(equalTo: view.bottomAnchor))
            }
            footerViewConstraints.append(footerView.leftAnchor.constraint(equalTo: contentView.rightAnchor))
        } else {
            contentViewRightConstraint.isActive = false
            if isKeyboardShowing {
                footerViewConstraints.append(mainView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor))
            } else if footerView.isHidden {
                footerViewConstraints.append(mainView.bottomAnchor.constraint(equalTo: view.bottomAnchor))
            } else {
                footerViewConstraints.append(mainView.bottomAnchor.constraint(equalTo: footerView.topAnchor))
            }
            footerViewConstraints.append(footerView.leftAnchor.constraint(equalTo: view.leftAnchor))
        }
    }
}
