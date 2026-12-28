//
//  AwayMessageView.swift
//  Kommunicate
//
//  Created by Mukesh on 08/01/19.
//

import Foundation
import KommunicateChatUI_iOS_SDK
import UIKit

/// The notice above the chat bar for away messages, the waiting-queue position and email collection.
/// Tinted background with an accent line along its bottom edge, where it meets the chat bar.
class AwayMessageView: UIView, Localizable {
    enum LocalizedText {
        private static let filename = Kommunicate.defaultConfiguration.localizedStringFileName
        static let CollectEmailMessageOnAwayMode = localizedString(forKey: "CollectEmailMessageOnAwayMode", fileName: filename)
        static let InvalidEmailMessageOnAwayMode = localizedString(forKey: "InvalidEmailMessageOnAwayMode", fileName: filename)
        static let WaitingQueueMessage = localizedString(forKey: "waitingQueueMessage", fileName: filename)
    }
    
    enum ConstraintIdentifier: String {
        case awayMessageViewHeight
    }

    enum Padding {
        static let vertical: CGFloat = 14.0
        static let leading: CGFloat = 20.0
        static let trailing: CGFloat = 20.0
    }

    private enum Style {
        static let backgroundColor = UIColor.kmDynamicColor(light: UIColor(netHex: 0xF3F3F8), dark: UIColor(netHex: 0x2C2C2E))
        static let textColor = UIColor.kmDynamicColor(light: UIColor(netHex: 0x313131), dark: UIColor(netHex: 0xE5E5EA))
        static let accentLineColor = UIColor(netHex: 0x5553B7)
        static let accentLineHeight: CGFloat = 1.0
    }

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textAlignment = .natural
        label.textColor = Style.textColor
        label.numberOfLines = 4
        // The notice has a fixed height, so long messages shrink a little instead of being cut off.
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        label.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        label.accessibilityIdentifier = "awayMessageLabel"
        return label
    }()

    private let emailMessageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = Style.textColor
        label.numberOfLines = 1
        
        let attachment = NSTextAttachment()
        attachment.image = UIImage(named: "km_email_icon", in: Bundle.kommunicate, compatibleWith: nil)?.withRenderingMode(.alwaysTemplate)
        attachment.bounds = CGRect(x: 0, y: -5, width: 30, height: 20)
        let attachmentString = NSAttributedString(attachment: attachment)
        let completeText = NSMutableAttributedString(string: "")
        completeText.append(attachmentString)
        completeText.append(NSAttributedString(string: "  " + LocalizedText.CollectEmailMessageOnAwayMode))
        label.attributedText = completeText
        label.textColor = Style.textColor
        label.accessibilityIdentifier = "emailMessageLabel"
        return label
    }()

    private let accentLineView: UIView = {
        let view = UIView()
        view.backgroundColor = Style.accentLineColor
        view.isHidden = true
        return view
    }()

    func switchToEmailUI(emailUIEnabled: Bool) {
        messageLabel.isHidden = emailUIEnabled
        emailMessageLabel.isHidden = !emailUIEnabled
    }
    
    func showInvalidEmailError() {
        let attachment = NSTextAttachment()
        attachment.image = UIImage(named: "km_email_icon", in: Bundle.kommunicate, compatibleWith: nil)?.withRenderingMode(.alwaysTemplate)
        attachment.bounds = CGRect(x: 0, y: -5, width: 30, height: 20)
        let attachmentString = NSAttributedString(attachment: attachment)
        let completeText = NSMutableAttributedString(string: "")
        completeText.append(attachmentString)
        completeText.append(NSAttributedString(string: "  " + LocalizedText.InvalidEmailMessageOnAwayMode))
        emailMessageLabel.attributedText = completeText
        emailMessageLabel.textColor = .red
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    private func setupViews() {
        backgroundColor = Style.backgroundColor
        // The chat screen collapses this view to zero height when it's hidden.
        clipsToBounds = true
        addViewsForAutolayout(views: [messageLabel, emailMessageLabel, accentLineView])
        addConstraints()
        messageLabel.isHidden = false
        emailMessageLabel.isHidden = true
    }

    func set(message: String) {
        messageLabel.text = message
    }
    
    /// Updates the message label to display the user's position in the waiting queue.
    /// - Parameter count: The user's position number in the queue
    func setWaitingQueueMessage(count: Int) {
        messageLabel.text = String(format: LocalizedText.WaitingQueueMessage, "#" + String(count))
    }

    func showMessage(_ flag: Bool) {
        accentLineView.isHidden = !flag
    }

    private func addConstraints() {
        NSLayoutConstraint.activate([
            accentLineView.leadingAnchor.constraint(equalTo: leadingAnchor),
            accentLineView.trailingAnchor.constraint(equalTo: trailingAnchor),
            accentLineView.bottomAnchor.constraint(equalTo: bottomAnchor),
            accentLineView.heightAnchor.constraint(equalToConstant: Style.accentLineHeight)
        ])
        for label in [messageLabel, emailMessageLabel] {
            // Vertical padding gives way when the view is collapsed to zero height.
            let top = label.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: Padding.vertical)
            let bottom = label.bottomAnchor.constraint(lessThanOrEqualTo: accentLineView.topAnchor, constant: -Padding.vertical)
            top.priority = .defaultHigh
            bottom.priority = .defaultHigh
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Padding.leading),
                label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Padding.trailing),
                label.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -Style.accentLineHeight / 2),
                top,
                bottom
            ])
        }
    }
}
