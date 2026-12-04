//
//  HeadersViewController.swift
//  PRKit_Example
//
//  Created by Francis Li on 10/26/21.
//  Copyright © 2021 CocoaPods. All rights reserved.
//

import UIKit
import PRKit

class HeadersViewController: BaseViewController {
    weak var welcomeHeader: WelcomeHeader!
    weak var commandFooter: CommandFooter!
    weak var commandHeader: CommandHeader!
    weak var itemCommandHeader: CommandHeader!
    weak var backCommandHeader: CommandHeader!

    override func viewDidLoad() {
        super.viewDidLoad()

        let welcomeHeader = WelcomeHeader()
        welcomeHeader.translatesAutoresizingMaskIntoConstraints = false
        welcomeHeader.labelText = "Welcome Captain John Doe. Testing really long label."
        headerView.addSubview(welcomeHeader)
        NSLayoutConstraint.activate([
            welcomeHeader.topAnchor.constraint(equalTo: headerView.topAnchor),
            welcomeHeader.leftAnchor.constraint(equalTo: headerView.leftAnchor),
            welcomeHeader.rightAnchor.constraint(equalTo: headerView.rightAnchor),
            headerView.bottomAnchor.constraint(equalTo: welcomeHeader.bottomAnchor),
            welcomeHeader.contentView.leftAnchor.constraint(equalTo: contentView.leftAnchor),
            welcomeHeader.contentView.rightAnchor.constraint(equalTo: contentView.rightAnchor)
        ])
        self.welcomeHeader = welcomeHeader

        let commandFooter = CommandFooter()
        commandFooter.translatesAutoresizingMaskIntoConstraints = false
        commandFooter.preservesSuperviewLayoutMargins = true
        footerView.addSubview(commandFooter)
        NSLayoutConstraint.activate([
            commandFooter.topAnchor.constraint(equalTo: footerView.topAnchor),
            commandFooter.leftAnchor.constraint(equalTo: footerView.leftAnchor),
            commandFooter.rightAnchor.constraint(equalTo: footerView.rightAnchor),
            footerView.bottomAnchor.constraint(equalTo: commandFooter.bottomAnchor),
        ])
        self.commandFooter = commandFooter

        var button = PRKit.Button()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.style = .primary
        button.setTitle("Primary", for: .normal)
        button.addTarget(self, action: #selector(primaryPressed), for: .touchUpInside)
        commandFooter.addSubview(button)

        button = PRKit.Button()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.style = .secondary
        button.setTitle("Secondary", for: .normal)
        commandFooter.addSubview(button)

        let commandHeader = CommandHeader()
        commandHeader.translatesAutoresizingMaskIntoConstraints = false
        commandHeader.userLabelText = "Testing"
        mainView.addSubview(commandHeader)
        NSLayoutConstraint.activate([
            commandHeader.topAnchor.constraint(equalTo: mainView.topAnchor, constant: 16),
            commandHeader.leftAnchor.constraint(equalTo: mainView.leftAnchor),
            commandHeader.rightAnchor.constraint(equalTo: mainView.rightAnchor),
            commandHeader.contentView.leftAnchor.constraint(equalTo: contentView.leftAnchor),
            commandHeader.contentView.rightAnchor.constraint(equalTo: contentView.rightAnchor)
        ])
        self.commandHeader = commandHeader

        let itemCommandHeader = CommandHeader()
        itemCommandHeader.translatesAutoresizingMaskIntoConstraints = false
        itemCommandHeader.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: nil, action: nil)
        itemCommandHeader.rightBarButtonItem = UIBarButtonItem(title: "Save & Exit", style: .done, target: nil, action: nil)
        mainView.addSubview(itemCommandHeader)
        NSLayoutConstraint.activate([
            itemCommandHeader.topAnchor.constraint(equalTo: commandHeader.bottomAnchor, constant: 16),
            itemCommandHeader.leftAnchor.constraint(equalTo: mainView.leftAnchor),
            itemCommandHeader.rightAnchor.constraint(equalTo: mainView.rightAnchor),
            itemCommandHeader.contentView.leftAnchor.constraint(equalTo: contentView.leftAnchor),
            itemCommandHeader.contentView.rightAnchor.constraint(equalTo: contentView.rightAnchor)
        ])
        self.itemCommandHeader = itemCommandHeader

        let backCommandHeader = CommandHeader()
        backCommandHeader.translatesAutoresizingMaskIntoConstraints = false
        mainView.addSubview(backCommandHeader)
        NSLayoutConstraint.activate([
            backCommandHeader.topAnchor.constraint(equalTo: itemCommandHeader.bottomAnchor, constant: 16),
            backCommandHeader.leftAnchor.constraint(equalTo: mainView.leftAnchor),
            backCommandHeader.rightAnchor.constraint(equalTo: mainView.rightAnchor),
            backCommandHeader.contentView.leftAnchor.constraint(equalTo: contentView.leftAnchor),
            backCommandHeader.contentView.rightAnchor.constraint(equalTo: contentView.rightAnchor)
        ])
        self.itemCommandHeader = itemCommandHeader

        let backItem = UIBarButtonItem(title: "Back", style: .plain, target: nil, action: nil)
        backItem.image = UIImage(named: "ChevronLeft40px", in: PRKitBundle.instance, compatibleWith: nil)
        backCommandHeader.leftBarButtonItem = backItem

        let centerBarButtonItem = UIBarButtonItem(title: "Center", style: .plain, target: nil, action: nil)
        centerBarButtonItem.tintColor = .destructiveText
        backCommandHeader.centerBarButtonItem = centerBarButtonItem

        let spinner = UIActivityIndicatorView.withMediumStyle()
        spinner.color = .base500
        spinner.startAnimating()
        let spinnerItem = UIBarButtonItem(customView: spinner)
        backCommandHeader.rightBarButtonItem = spinnerItem
    }

    @objc func primaryPressed() {
        commandFooter.isLoading = true
        Timer.scheduledTimer(withTimeInterval: 5, repeats: false) { [weak self] (_) in
            guard let self = self else { return }
            self.commandFooter.isLoading = false
        }
    }
}
