//
//  UIImage+Normalize.swift
//  ShoulderDrop
//
//  Created by Akash Yadav on 17/12/25.
//

import UIKit

extension UIImage {

    func normalizedUpOrientation() -> UIImage {

        if imageOrientation == .up {
            return self
        }

        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(in: CGRect(origin: .zero, size: size))
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return image ?? self
    }
}
