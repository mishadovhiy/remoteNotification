//
//  String.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import UIKit

extension String {
    func textSize(inWindth:CGFloat? = nil, attributes:[NSAttributedString.Key: Any]? = nil, fontSize:CGFloat) -> CGSize {
        let defaultWidth = inWindth ?? 300
        var textAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: fontSize)]
        attributes?.forEach({
            textAttributes.updateValue($0.value, forKey: $0.key)
        })
        let attributedText = NSAttributedString(string: self, attributes: textAttributes)
        let boundingRect = attributedText.boundingRect(with: CGSize(width: defaultWidth ?? 10, height: CGFloat.greatestFiniteMagnitude), options: .usesLineFragmentOrigin, context: nil)

        return CGSize(width: ceil(boundingRect.size.width), height: ceil(boundingRect.size.height))

    }
}
